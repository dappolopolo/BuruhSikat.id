import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../../../utils/constants.dart';
import '../../../services/hive_service.dart';
import '../../../services/notification_service.dart';
import '../../../models/order_history_model.dart';
import 'package:intl/intl.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  List<OrderHistory> orders = [];

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  void _loadOrders() {
    setState(() {
      orders = HiveService.orderHistoryBox.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    });
  }

  Future<void> _cancelOrder(OrderHistory order) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Batalkan Pesanan'),
        content: Text(
          'Apakah Anda yakin ingin membatalkan pesanan #${order.id.substring(order.id.length - 6)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Tidak'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        // Update status di Hive box
        final key = HiveService.orderHistoryBox.keys.firstWhere(
          (k) => HiveService.orderHistoryBox.get(k)?.id == order.id,
        );
        final updatedOrder = HiveService.orderHistoryBox.get(key);
        if (updatedOrder != null) {
          updatedOrder.status = 'cancelled';
          await HiveService.orderHistoryBox.put(key, updatedOrder);

          // Kirim notifikasi
          await NotificationService.showOrderCancelledNotification(order.id);

          _loadOrders();
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pesanan berhasil dibatalkan'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal membatalkan pesanan: $e'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  Future<void> _completeOrder(OrderHistory order) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tandai Selesai'),
        content: Text(
          'Apakah Anda yakin pesanan #${order.id.substring(order.id.length - 6)} sudah selesai?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Tidak'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.success),
            child: const Text('Ya, Selesai'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        // Update status di Hive box
        final key = HiveService.orderHistoryBox.keys.firstWhere(
          (k) => HiveService.orderHistoryBox.get(k)?.id == order.id,
        );
        final updatedOrder = HiveService.orderHistoryBox.get(key);
        if (updatedOrder != null) {
          updatedOrder.status = 'completed';
          await HiveService.orderHistoryBox.put(key, updatedOrder);

          // Kirim notifikasi
          await NotificationService.showOrderMarkedCompletedNotification(
            order.id,
          );

          _loadOrders();
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pesanan ditandai selesai'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal menandai selesai: $e'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  Future<void> _deleteOrder(OrderHistory order) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Pesanan'),
        content: Text(
          'Apakah Anda yakin ingin menghapus pesanan #${order.id.substring(order.id.length - 6)}? Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Tidak'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Ya, Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        // Hapus dari Hive box
        final key = HiveService.orderHistoryBox.keys.firstWhere(
          (k) => HiveService.orderHistoryBox.get(k)?.id == order.id,
        );
        await HiveService.orderHistoryBox.delete(key);

        // Kirim notifikasi
        await NotificationService.showOrderDeletedNotification(order.id);

        _loadOrders();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pesanan berhasil dihapus'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal menghapus pesanan: $e'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Pesanan Saya',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.secondary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: orders.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_bag_outlined,
                    size: 80,
                    color: AppColors.textLight.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Belum ada pesanan',
                    style: TextStyle(fontSize: 18, color: AppColors.textLight),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: () async {
                _loadOrders();
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];
                  final canCancel =
                      order.status.toLowerCase() != 'cancelled' &&
                      order.status.toLowerCase() != 'completed';
                  final isDropOutlet = order.orderType == 'drop-outlet';
                  final canComplete =
                      isDropOutlet &&
                      order.status.toLowerCase() != 'completed' &&
                      order.status.toLowerCase() != 'cancelled';

                  return Slidable(
                    key: ValueKey(order.id),
                    endActionPane: ActionPane(
                      motion: const DrawerMotion(),
                      children: [
                        if (canComplete)
                          SlidableAction(
                            onPressed: (context) => _completeOrder(order),
                            backgroundColor: AppColors.success,
                            foregroundColor: Colors.white,
                            icon: Icons.check_circle,
                            label: 'Selesai',
                          ),
                        if (canCancel)
                          SlidableAction(
                            onPressed: (context) => _cancelOrder(order),
                            backgroundColor: AppColors.warning,
                            foregroundColor: Colors.white,
                            icon: Icons.cancel,
                            label: 'Batalkan',
                          ),
                        SlidableAction(
                          onPressed: (context) => _deleteOrder(order),
                          backgroundColor: AppColors.error,
                          foregroundColor: Colors.white,
                          icon: Icons.delete,
                          label: 'Hapus',
                        ),
                      ],
                    ),
                    child: Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        onTap: () {
                          // Navigate to order detail
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Order #${order.id.substring(order.id.length - 6)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(order.status),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      _getStatusText(order.status),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _getOrderSummary(order.items),
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textDark,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(
                                    order.orderType == 'antar-jemput'
                                        ? Icons.delivery_dining
                                        : Icons.store,
                                    size: 14,
                                    color: AppColors.textLight,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    order.orderType == 'antar-jemput'
                                        ? 'Antar Jemput'
                                        : 'Drop ke Outlet',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textLight,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.calendar_today,
                                    size: 14,
                                    color: AppColors.textLight,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    DateFormat(
                                      'dd MMM yyyy, HH:mm',
                                      'id_ID',
                                    ).format(order.createdAt),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textLight,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${_getTotalItems(order.items)} item',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textLight,
                                    ),
                                  ),
                                  Text(
                                    order.currency == 'IDR'
                                        ? currencyFormat.format(
                                            order.totalPrice,
                                          )
                                        : '${order.currency} ${NumberFormat('#,##0.00').format(order.totalPrice)}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Menunggu';
      case 'processing':
        return 'Diproses';
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppColors.warning;
      case 'processing':
        return AppColors.primary;
      case 'completed':
        return AppColors.success;
      case 'cancelled':
        return AppColors.error;
      default:
        return AppColors.textLight;
    }
  }

  String _getOrderSummary(Map<String, dynamic> items) {
    final entries = items.entries.toList();
    if (entries.isEmpty) return 'Tidak ada item';
    if (entries.length == 1) {
      return '${entries[0].value}x ${entries[0].key}';
    }
    return '${entries[0].value}x ${entries[0].key}, +${entries.length - 1} lainnya';
  }

  int _getTotalItems(Map<String, dynamic> items) {
    int total = 0;
    for (var quantity in items.values) {
      total += (quantity as int);
    }
    return total;
  }
}
