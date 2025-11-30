import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../utils/constants.dart';
import 'checkout_screen.dart';

class CreateOrderScreen extends StatefulWidget {
  final bool showNavbar;

  const CreateOrderScreen({super.key, this.showNavbar = true});

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final Map<String, int> _selectedItems = {};
  String? _expandedCategory;

  final currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 2,
  );

  // Data layanan berdasarkan kategori
  final Map<String, List<Map<String, dynamic>>> _serviceCategories = {
    'Deep Clean Reguler (2 - 3 hari)': [
      {
        'name': 'PROMO: BUNDLING 6 SNEAKERS',
        'duration': '2 - 3 hari',
        'price': 300000.00,
        'icon': '🔥',
      },
      {
        'name': 'PROMO: BUNDLING 4 SNEAKERS',
        'duration': '2 - 3 hari',
        'price': 200000.00,
        'icon': '🔥',
      },
      {
        'name': 'Sneakers / Sports Shoes',
        'duration': '2 - 3 hari',
        'price': 65000.00,
        'icon': Icons.sports_soccer,
      },
      {
        'name': 'Boots (Ukuran diatas mata kaki)',
        'duration': '2 - 3 hari',
        'price': 85000.00,
        'icon': Icons.sports_basketball,
      },
      {
        'name': 'Sendal / Heels / Wedges / Flatshoes',
        'duration': '2 - 3 hari',
        'price': 45000.00,
        'icon': Icons.chair,
      },
      {
        'name': 'Sepatu Anak (Max Size 34)',
        'duration': '2 - 3 hari',
        'price': 45000.00,
        'icon': Icons.child_care,
      },
      {
        'name': 'Pantovel',
        'duration': '2 - 3 hari',
        'price': 85000.00,
        'icon': Icons.business,
      },
    ],
    'Deep Clean Kilat (1 hari)': [
      {
        'name': 'KILAT - Sneakers / Sports',
        'duration': '1 hari',
        'price': 90000.00,
        'icon': Icons.flash_on,
      },
      {
        'name': 'KILAT - Boots (Ukuran diatas mata kaki)',
        'duration': '1 hari',
        'price': 110000.00,
        'icon': Icons.flash_on,
      },
      {
        'name': 'KILAT - Sendal / Heels / Wedges / Flatshoes',
        'duration': '1 hari',
        'price': 70000.00,
        'icon': Icons.flash_on,
      },
      {
        'name': 'KILAT - Sepatu Anak (Max Size 34)',
        'duration': '1 hari',
        'price': 70000.00,
        'icon': Icons.flash_on,
      },
      {
        'name': 'Pantovel Kilat',
        'duration': '1 hari',
        'price': 110000.00,
        'icon': Icons.flash_on,
      },
    ],
    'Reparasi (7 hari)': [
      {
        'name': 'Unyellowing',
        'duration': '7 hari',
        'price': 110000.00,
        'icon': Icons.cleaning_services,
      },
      {
        'name': 'Whitening',
        'duration': '7 hari',
        'price': 110000.00,
        'icon': Icons.wb_sunny,
      },
      {
        'name': 'Reglue (Easy)',
        'duration': '7 hari',
        'price': 35000.00,
        'icon': Icons.build,
      },
      {
        'name': 'Reglue (Hard)',
        'duration': '7 hari',
        'price': 80000.00,
        'icon': Icons.build_circle,
      },
      {
        'name': 'Leather Filler (Easy)',
        'duration': '7 hari',
        'price': 35000.00,
        'icon': Icons.format_paint,
      },
      {
        'name': 'Leather Filler (Hard)',
        'duration': '7 hari',
        'price': 120000.00,
        'icon': Icons.format_paint,
      },
    ],
    'Repaint (14 hari)': [
      {
        'name': 'Repaint Midsole',
        'duration': '14 hari',
        'price': 125000.00,
        'icon': Icons.color_lens,
      },
      {
        'name': 'Repaint Canvas & Polyester',
        'duration': '14 hari',
        'price': 185000.00,
        'icon': Icons.palette,
      },
      {
        'name': 'Repaint Suede & Finishing Leather',
        'duration': '14 hari',
        'price': 245000.00,
        'icon': Icons.brush,
      },
    ],
    'Recolor (14 hari)': [
      {
        'name': 'Recolor Midsole',
        'duration': '14 hari',
        'price': 245000.00,
        'icon': Icons.color_lens,
      },
      {
        'name': 'Recolor Canvas & Polyester',
        'duration': '14 hari',
        'price': 285000.00,
        'icon': Icons.palette,
      },
      {
        'name': 'Recolor Suede & Finishing Leather',
        'duration': '14 hari',
        'price': 345000.00,
        'icon': Icons.brush,
      },
    ],
  };

  double get _totalPrice {
    double total = 0;
    _selectedItems.forEach((key, quantity) {
      final parts = key.split('|');
      final price = double.parse(parts[1]);
      total += price * quantity;
    });
    return total;
  }

  void _updateQuantity(String category, String name, double price, int change) {
    setState(() {
      final key = '$category|$price|$name';
      final currentQty = _selectedItems[key] ?? 0;
      final newQty = currentQty + change;

      if (newQty <= 0) {
        _selectedItems.remove(key);
      } else {
        _selectedItems[key] = newQty;
      }
    });
  }

  int _getQuantity(String category, String name, double price) {
    final key = '$category|$price|$name';
    return _selectedItems[key] ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: !widget.showNavbar
          ? AppBar(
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
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              title: const Text(
                'Buat Pesanan',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              centerTitle: true,
            )
          : null,
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: _serviceCategories.keys.map((category) {
                final isExpanded = _expandedCategory == category;
                return _buildCategoryCard(category, isExpanded);
              }).toList(),
            ),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(String category, bool isExpanded) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() {
                _expandedCategory = isExpanded ? null : category;
              });
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    category,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: AppColors.textDark,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            const Divider(height: 1),
            ..._serviceCategories[category]!.map((service) {
              return _buildServiceItem(
                category: category,
                name: service['name'],
                duration: service['duration'],
                price: service['price'],
                icon: service['icon'],
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildServiceItem({
    required String category,
    required String name,
    required String duration,
    required double price,
    required dynamic icon,
  }) {
    final quantity = _getQuantity(category, name, price);
    final isPromo = icon is String;
    final subtotal = quantity * price;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
      ),
      child: Row(
        children: [
          // Icon atau Badge Promo
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: isPromo
                  ? Colors.orange.shade50
                  : AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Center(
              child: isPromo
                  ? Text(icon, style: const TextStyle(fontSize: 20))
                  : Icon(icon as IconData, color: AppColors.primary, size: 28),
            ),
          ),
          const SizedBox(width: 12),
          // Info Layanan
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$duration | ${currencyFormat.format(price)} / item',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textLight,
                  ),
                ),
                if (quantity > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    currencyFormat.format(subtotal),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Right side - Quantity Controls
          Row(
            children: [
              // Minus Button
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: quantity > 0
                      ? AppColors.primary.withOpacity(0.1)
                      : Colors.grey.shade200,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    Icons.remove,
                    size: 16,
                    color: quantity > 0 ? AppColors.primary : Colors.grey,
                  ),
                  onPressed: quantity > 0
                      ? () => _updateQuantity(category, name, price, -1)
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              // Quantity Display
              SizedBox(
                width: 30,
                child: Center(
                  child: Text(
                    '$quantity',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: quantity > 0
                          ? AppColors.textDark
                          : AppColors.textLight,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Plus Button
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  padding: EdgeInsets.zero,
                  icon: const Icon(
                    Icons.add,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  onPressed: () => _updateQuantity(category, name, price, 1),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  Text(
                    currencyFormat.format(_totalPrice),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _totalPrice > 0
                      ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  CheckoutScreen(selectedItems: _selectedItems),
                            ),
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                    padding: EdgeInsets.zero,
                  ),
                  child: Ink(
                    decoration: BoxDecoration(
                      gradient: _totalPrice > 0
                          ? const LinearGradient(
                              colors: [AppColors.primary, AppColors.secondary],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: _totalPrice > 0 ? null : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Container(
                      alignment: Alignment.center,
                      constraints: const BoxConstraints(minHeight: 50),
                      child: Text(
                        _totalPrice > 0 ? 'Lanjutkan' : 'Pilih Layanan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _totalPrice > 0
                              ? Colors.white
                              : Colors.grey.shade500,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
