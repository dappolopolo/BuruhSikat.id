import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../utils/constants.dart';
import '../../../services/currency_service.dart';
import '../../../services/notification_service.dart';
import '../../../services/hive_service.dart';
import '../../../models/order_history_model.dart';
import '../../../models/promo_model.dart';
import '../../../widgets/map_picker.dart';

class CheckoutScreen extends StatefulWidget {
  final Map<String, int> selectedItems;

  const CheckoutScreen({super.key, required this.selectedItems});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _selectedTab = 0; // 0 = Antar-Jemput, 1 = Drop di Outlet
  String? _selectedOutlet;
  final TextEditingController _whatsappController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _couponController = TextEditingController();

  // Promo state
  UserCoupon? _appliedCoupon;
  double _discountAmount = 0;
  bool _isValidatingPromo = false;
  String? _promoError;

  // Currency state
  String _selectedCurrency = 'IDR';
  String _currencySymbol = 'Rp';
  double _exchangeRate = 1.0;
  bool _isLoadingRate = false;

  // Location state
  Position? _currentPosition;
  String? _currentAddress;
  bool _isLoadingLocation = false;

  // Pickup time state
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  String _selectedTimezone = 'WIB';
  final List<Map<String, dynamic>> _timezones = [
    {'code': 'WIB', 'name': 'WIB (UTC+7)', 'offset': 7},
    {'code': 'WITA', 'name': 'WITA (UTC+8)', 'offset': 8},
    {'code': 'WIT', 'name': 'WIT (UTC+9)', 'offset': 9},
    {'code': 'London', 'name': 'London (UTC+0)', 'offset': 0},
  ];

  NumberFormat get currencyFormat => NumberFormat.currency(
    locale: _selectedCurrency == 'IDR' ? 'id_ID' : 'en_US',
    symbol: '$_currencySymbol ',
    decimalDigits: _selectedCurrency == 'IDR' ? 0 : 2,
  );

  final List<String> _savedNumbers = ['081391843822'];

  final Map<String, String> _outlets = {
    'Buruh Sikat Sleman':
        'Sembego, Maguwoharjo, Kec. Depok, Kabupaten Sleman, Daerah Istimewa Yogyakarta',
  };

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      // Check location service
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Layanan lokasi tidak aktif');
      }

      // Check permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Izin lokasi ditolak');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Izin lokasi ditolak permanen');
      }

      // Get position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _currentPosition = position;
        _currentAddress =
            'Lat: ${position.latitude.toStringAsFixed(6)}, Lng: ${position.longitude.toStringAsFixed(6)}';
        _addressController.text = _currentAddress!;
        _isLoadingLocation = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lokasi berhasil didapatkan'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoadingLocation = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mendapatkan lokasi: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _selectPickupDateTime() async {
    // Select date first
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(hours: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      // Then select time
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.light(
                primary: AppColors.primary,
                onPrimary: Colors.white,
              ),
            ),
            child: child!,
          );
        },
      );

      if (pickedTime != null) {
        setState(() {
          _selectedDate = pickedDate;
          _selectedTime = pickedTime;
        });
      }
    }
  }

  String _getFormattedPickupTime() {
    if (_selectedDate == null || _selectedTime == null) {
      return 'Pilih waktu penjemputan';
    }

    final DateTime dateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    final DateFormat formatter = DateFormat(
      'EEEE, dd MMM yyyy - HH:mm',
      'id_ID',
    );
    return '${formatter.format(dateTime)} $_selectedTimezone';
  }

  Future<void> _validatePromoCode() async {
    if (_couponController.text.isEmpty) {
      setState(() {
        _promoError = 'Masukkan kode promo';
      });
      return;
    }

    setState(() {
      _isValidatingPromo = true;
      _promoError = null;
    });

    try {
      // Get user's claimed coupons
      final userCouponBox = HiveService.userCouponBox;
      final userCoupons = userCouponBox.values.toList();

      // Find matching coupon
      final matchingCoupon = userCoupons.firstWhere(
        (coupon) =>
            coupon.promoCode.toLowerCase() ==
                _couponController.text.toLowerCase() &&
            !coupon.isUsed,
        orElse: () =>
            throw Exception('Kode promo tidak valid atau sudah digunakan'),
      );

      // Get promo details
      final promoBox = HiveService.promoBox;
      final promo = promoBox.get(matchingCoupon.promoId);

      if (promo == null) {
        throw Exception('Promo tidak ditemukan');
      }

      // Check if promo is still valid
      if (!promo.isActive || DateTime.now().isAfter(promo.validUntil)) {
        throw Exception('Promo sudah tidak berlaku');
      }

      // Calculate discount
      double subtotal = 0;
      widget.selectedItems.forEach((key, quantity) {
        final parts = key.split('|');
        final price = double.parse(parts[1]);
        subtotal += price * quantity;
      });
      subtotal *= _exchangeRate;

      final discount = promo.calculateDiscount(subtotal);

      setState(() {
        _appliedCoupon = matchingCoupon;
        _discountAmount = discount;
        _promoError = null;
        _isValidatingPromo = false;
      });

      // Show success snackbar
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Promo berhasil diterapkan! Hemat ${currencyFormat.format(discount)}',
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _promoError = e.toString().replaceAll('Exception: ', '');
        _appliedCoupon = null;
        _discountAmount = 0;
        _isValidatingPromo = false;
      });
    }
  }

  void _removePromo() {
    setState(() {
      _appliedCoupon = null;
      _discountAmount = 0;
      _promoError = null;
      _couponController.clear();
    });
  }

  Future<void> _saveOrder() async {
    try {
      // Validate inputs
      if (_whatsappController.text.isEmpty) {
        throw Exception('Nomor WhatsApp wajib diisi');
      }

      if (_selectedTab == 0 && _addressController.text.isEmpty) {
        throw Exception('Alamat antar jemput wajib diisi');
      }

      if (_selectedTab == 0 && _selectedDate == null) {
        throw Exception('Waktu penjemputan wajib dipilih');
      }

      // Show loading
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) =>
              const Center(child: CircularProgressIndicator()),
        );
      }

      // Prepare order data
      final orderId = 'ORD-${DateTime.now().millisecondsSinceEpoch}';
      final items = _getItemsList();

      // Convert items to map
      Map<String, dynamic> itemsMap = {};
      for (var item in items) {
        itemsMap[item['name']] = item['quantity'];
      }

      // Create pickup time string
      String? pickupTimeString;
      if (_selectedDate != null && _selectedTime != null) {
        pickupTimeString = _getFormattedPickupTime();
      }

      // Create order object
      final order = OrderHistory(
        id: orderId,
        orderType: _selectedTab == 0 ? 'antar-jemput' : 'drop-outlet',
        address: _selectedTab == 0 ? _addressController.text : null,
        latitude: _currentPosition?.latitude,
        longitude: _currentPosition?.longitude,
        outletName: _selectedTab == 1 ? 'Buruh Sikat Sleman' : null,
        whatsappNumber: _whatsappController.text,
        pickupDate: _selectedDate,
        pickupTime: pickupTimeString,
        timezone: _selectedTimezone,
        items: itemsMap,
        totalPrice: _calculateTotal(),
        currency: _selectedCurrency,
        exchangeRate: _exchangeRate,
        couponCode: _couponController.text.isNotEmpty
            ? _couponController.text
            : null,
        createdAt: DateTime.now(),
        status: 'pending',
      );

      // Save to Hive
      final box = HiveService.orderHistoryBox;
      await box.put(order.id, order);

      // Mark coupon as used if applied
      if (_appliedCoupon != null) {
        final coupon = _appliedCoupon!;
        coupon.isUsed = true;
        coupon.usedAt = DateTime.now();
        coupon.orderId = orderId;
        final userCouponBox = HiveService.userCouponBox;
        await userCouponBox.put(coupon.id, coupon);
      }

      print('Order saved successfully: $orderId'); // Debug

      // Close loading
      if (mounted) {
        Navigator.of(context).pop();
      }

      // Show notification
      try {
        await NotificationService.showOrderCreatedNotification(orderId);
        await NotificationService.showNotification(
          title: 'Pesanan Berhasil Dibuat! 🎉',
          body:
              'Pesanan #$orderId telah dibuat. Total: ${currencyFormat.format(_calculateTotal())}',
          payload: orderId,
        );
        print('Notification sent'); // Debug
      } catch (e) {
        print('Notification error: $e'); // Debug
        // Continue even if notification fails
      }

      if (mounted) {
        // Show success dialog
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle,
                    color: Colors.green.shade600,
                    size: 60,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Pesanan Berhasil Dibuat!',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Pesanan Anda dengan nomor #$orderId telah berhasil dibuat.',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textLight,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Total: ${currencyFormat.format(_calculateTotal())}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 16,
                        color: Colors.amber.shade700,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Bayar saat sepatu diambil (COD)',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.amber.shade900,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // Navigate back to home and switch to orders tab
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Lihat Pesanan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    } catch (e) {
      // Close loading if open
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      print('Save order error: $e'); // Debug

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _loadExchangeRate(String toCurrency) async {
    if (toCurrency == 'IDR') {
      setState(() {
        _exchangeRate = 1.0;
        _isLoadingRate = false;
      });
      return;
    }

    setState(() {
      _isLoadingRate = true;
    });

    try {
      final response = await CurrencyService.getExchangeRates();
      if (response['success'] == true) {
        final rates = response['rates'] as Map<String, dynamic>;

        // Rates sudah dari IDR sebagai base currency
        final rate = rates[toCurrency];

        setState(() {
          _exchangeRate = (rate is int ? rate.toDouble() : rate as double);
          _isLoadingRate = false;
        });
      } else {
        throw Exception('API returned success=false');
      }
    } catch (e) {
      setState(() {
        _exchangeRate = 1.0;
        _selectedCurrency = 'IDR';
        _currencySymbol = 'Rp';
        _isLoadingRate = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal memuat kurs. Kembali ke IDR.'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  double _calculateTotal() {
    double total = 0;
    widget.selectedItems.forEach((key, quantity) {
      final parts = key.split('|');
      final price = double.parse(parts[1]);
      total += price * quantity;
    });
    double finalTotal = (total * _exchangeRate) - _discountAmount;
    return finalTotal > 0 ? finalTotal : 0; // Prevent negative total
  }

  List<Map<String, dynamic>> _getItemsList() {
    List<Map<String, dynamic>> items = [];
    widget.selectedItems.forEach((key, quantity) {
      final parts = key.split('|');
      final name = parts[2];
      final price = double.parse(parts[1]);
      items.add({
        'name': name,
        'quantity': quantity,
        'price': price,
        'subtotal': price * quantity,
      });
    });
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final total = _calculateTotal();
    final items = _getItemsList();

    return Scaffold(
      backgroundColor: const Color(0xFFE3F2FD),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Buat Pesanan',
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        children: [
          // Tab Switcher
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: _buildTabButton('Antar-Jemput/\n di Lokasi Kalian', 0),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTabButton('Drop di Outlet\nBuruh Sikat', 1),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Alamat / Lokasi Outlet
                  if (_selectedTab == 0) _buildPickupAddressSection(),
                  if (_selectedTab == 1) _buildOutletSection(),

                  const SizedBox(height: 20),

                  // Kontak WhatsApp
                  _buildWhatsAppSection(),

                  const SizedBox(height: 20),

                  // Kupon Diskon
                  _buildCouponSection(),

                  const SizedBox(height: 20),

                  // Biaya
                  _buildCostSection(items, total),

                  const SizedBox(height: 20),

                  // Catatan Pembayaran
                  _buildPaymentNoteSection(),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(total),
    );
  }

  Widget _buildTabButton(String text, int index) {
    final isSelected = _selectedTab == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTab = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey.shade300,
            width: 1.5,
          ),
        ),
        child: Center(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              color: isSelected ? AppColors.primary : AppColors.textLight,
              height: 1.3,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPickupAddressSection() {
    return Column(
      children: [
        // Alamat Section
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Alamat Antar Jemput',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 12),

              // Current Location Button with LBS
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoadingLocation
                          ? null
                          : _getCurrentLocation,
                      style:
                          ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 0,
                          ).copyWith(
                            backgroundColor: WidgetStateProperty.all(
                              Colors.transparent,
                            ),
                          ),
                      child: Ink(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, AppColors.secondary],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Container(
                          alignment: Alignment.center,
                          constraints: const BoxConstraints(minHeight: 48),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _isLoadingLocation
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.my_location, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                _isLoadingLocation
                                    ? 'Mendapatkan lokasi...'
                                    : 'Gunakan Lokasi Saat Ini',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Map Icon Button
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.primary),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      onPressed: () async {
                        final result = await Navigator.push<LatLng>(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MapPicker(
                              initialLat: _currentPosition?.latitude,
                              initialLng: _currentPosition?.longitude,
                            ),
                          ),
                        );

                        if (result != null) {
                          setState(() {
                            _currentPosition = Position(
                              latitude: result.latitude,
                              longitude: result.longitude,
                              timestamp: DateTime.now(),
                              accuracy: 0,
                              altitude: 0,
                              altitudeAccuracy: 0,
                              heading: 0,
                              headingAccuracy: 0,
                              speed: 0,
                              speedAccuracy: 0,
                            );
                            _currentAddress =
                                'Lat: ${result.latitude.toStringAsFixed(6)}, Lng: ${result.longitude.toStringAsFixed(6)}';
                            _addressController.text = _currentAddress!;
                          });

                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Lokasi berhasil dipilih dari peta',
                                ),
                                backgroundColor: Colors.green,
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.map, color: AppColors.primary),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Address TextField
              TextField(
                controller: _addressController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Atau masukkan alamat manual...',
                  hintStyle: TextStyle(color: Colors.grey.shade400),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),

              if (_currentPosition != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Akurasi: ${_currentPosition!.accuracy.toStringAsFixed(0)}m',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Waktu Penjemputan Section
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Waktu Penjemputan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 12),

              // Date & Time Picker
              InkWell(
                onTap: _selectPickupDateTime,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _selectedDate != null && _selectedTime != null
                          ? AppColors.primary
                          : Colors.grey.shade300,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        color: _selectedDate != null && _selectedTime != null
                            ? AppColors.primary
                            : Colors.grey,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _getFormattedPickupTime(),
                          style: TextStyle(
                            fontSize: 14,
                            color:
                                _selectedDate != null && _selectedTime != null
                                ? AppColors.primary
                                : Colors.grey.shade600,
                            fontWeight:
                                _selectedDate != null && _selectedTime != null
                                ? FontWeight.w500
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 14,
                        color: Colors.grey.shade400,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Timezone Selector
              const Text(
                'Zona Waktu',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textLight,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _timezones.map((tz) {
                  final isSelected = _selectedTimezone == tz['code'];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedTimezone = tz['code'];
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? const LinearGradient(
                                colors: [
                                  AppColors.primary,
                                  AppColors.secondary,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : null,
                        color: isSelected ? null : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : Colors.grey.shade300,
                        ),
                      ),
                      child: Text(
                        tz['name'],
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.normal,
                          color: isSelected ? Colors.white : AppColors.textDark,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOutletSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Lokasi Outlet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Buruh Sikat Sleman',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _outlets['Buruh Sikat Sleman'] ??
                      'Sembego, Maguwoharjo, Kec. Depok, Kabupaten Sleman, Daerah Istimewa Yogyakarta',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textLight,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWhatsAppSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: const TextSpan(
              text: 'Kontak WhatsApp Anda ',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
              children: [
                TextSpan(
                  text: '(wajib) ',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.normal,
                  ),
                ),
                TextSpan(
                  text: '0/8',
                  style: TextStyle(fontWeight: FontWeight.normal),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _whatsappController,
            keyboardType: TextInputType.phone,
            maxLength: 15,
            decoration: InputDecoration(
              hintText: 'Nomor WhatsApp Anda',
              hintStyle: TextStyle(color: Colors.grey.shade400),
              counterText: '',
              filled: true,
              fillColor: Colors.grey.shade50,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Histori Kontak Whatsapp',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _savedNumbers.map((number) {
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _whatsappController.text = number;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.secondary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    number,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCouponSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Kupon Diskon',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              GestureDetector(
                onTap: () {
                  // Navigate to promo screen
                  Navigator.pushNamed(context, '/main');
                },
                child: const Text(
                  'Lihat semua kupon',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Applied coupon display
          if (_appliedCoupon != null)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.local_offer,
                    color: Colors.green.shade700,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _appliedCoupon!.promoCode,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.green.shade900,
                          ),
                        ),
                        Text(
                          'Hemat ${currencyFormat.format(_discountAmount)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.green.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.close,
                      color: Colors.red.shade400,
                      size: 20,
                    ),
                    onPressed: _removePromo,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),

          // Coupon input field
          TextField(
            controller: _couponController,
            enabled: _appliedCoupon == null,
            decoration: InputDecoration(
              hintText: 'Kode kupon diskon',
              hintStyle: TextStyle(color: Colors.grey.shade400),
              filled: true,
              fillColor: _appliedCoupon != null
                  ? Colors.grey.shade100
                  : Colors.grey.shade50,
              suffixIcon: TextButton(
                onPressed: _appliedCoupon != null || _isValidatingPromo
                    ? null
                    : _validatePromoCode,
                child: _isValidatingPromo
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        'Gunakan',
                        style: TextStyle(
                          color: _appliedCoupon != null
                              ? Colors.grey
                              : AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: _promoError != null
                      ? Colors.red.shade300
                      : Colors.grey.shade300,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: _promoError != null
                      ? Colors.red.shade300
                      : Colors.grey.shade300,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: _promoError != null ? Colors.red : AppColors.primary,
                  width: 1.5,
                ),
              ),
            ),
          ),

          // Error message
          if (_promoError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _promoError!,
                style: TextStyle(fontSize: 12, color: Colors.red.shade700),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPaymentNoteSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: Colors.amber.shade700, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Catatan Pembayaran',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.amber.shade900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Pembayaran dilakukan dengan sistem COD (Cash On Delivery) saat sepatu diambil oleh mitra kami.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.amber.shade900,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCostSection(List<Map<String, dynamic>> items, double total) {
    final currencies = CurrencyService.getPopularCurrencies();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Biaya',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              // Currency Selector
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                ),
                child: DropdownButton<String>(
                  value: _selectedCurrency,
                  underline: const SizedBox(),
                  isDense: true,
                  icon: const Icon(
                    Icons.arrow_drop_down,
                    size: 20,
                    color: AppColors.primary,
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                  items: currencies.map((currency) {
                    return DropdownMenuItem<String>(
                      value: currency['code'],
                      child: Text('${currency['symbol']} ${currency['code']}'),
                    );
                  }).toList(),
                  onChanged: (String? newValue) async {
                    if (newValue != null && newValue != _selectedCurrency) {
                      final selectedCurr = currencies.firstWhere(
                        (c) => c['code'] == newValue,
                      );
                      setState(() {
                        _selectedCurrency = newValue;
                        _currencySymbol = selectedCurr['symbol']!;
                      });
                      await _loadExchangeRate(newValue);
                    }
                  },
                ),
              ),
            ],
          ),
          if (_isLoadingRate) ...[
            const SizedBox(height: 12),
            const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ],
          const SizedBox(height: 12),
          ...items.map((item) {
            final subtotalConverted = item['subtotal'] * _exchangeRate;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${item['name']} (x${item['quantity']})',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  Text(
                    currencyFormat.format(subtotalConverted),
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            );
          }),
          const Divider(height: 24),

          // Discount row (if applied)
          if (_discountAmount > 0) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Diskon',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.green,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '- ${currencyFormat.format(_discountAmount)}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.green,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],

          // Total row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              Text(
                currencyFormat.format(total),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          if (_selectedCurrency != 'IDR') ...[
            const SizedBox(height: 8),
            Text(
              'Rate: 1 IDR = ${_exchangeRate.toStringAsFixed(6)} $_selectedCurrency',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textLight,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomBar(double total) {
    return Container(
      padding: const EdgeInsets.all(16),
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total yang harus dibayarkan',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textDark,
                  ),
                ),
                Text(
                  currencyFormat.format(total),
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
                onPressed: _saveOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                  padding: EdgeInsets.zero,
                ),
                child: Ink(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.secondary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Container(
                    alignment: Alignment.center,
                    constraints: const BoxConstraints(minHeight: 50),
                    child: const Text(
                      'Pesan Sekarang',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _whatsappController.dispose();
    _addressController.dispose();
    _couponController.dispose();
    super.dispose();
  }
}
