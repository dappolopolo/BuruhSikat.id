import 'package:flutter/material.dart';
import 'package:shake/shake.dart';
import 'dart:math';
import '../../../utils/constants.dart';
import '../../../services/hive_service.dart';
import '../../../services/auth_service.dart';
import '../../../services/notification_service.dart';
import '../../../models/promo_model.dart';
import '../../../models/user_model.dart';
import 'package:intl/intl.dart';

class PromoScreen extends StatefulWidget {
  const PromoScreen({super.key});

  @override
  State<PromoScreen> createState() => _PromoScreenState();
}

class _PromoScreenState extends State<PromoScreen>
    with SingleTickerProviderStateMixin {
  List<Promo> allPromos = [];
  List<UserCoupon> myCoupons = [];
  User? currentUser;
  ShakeDetector? shakeDetector;
  bool isShaking = false;
  late AnimationController _shakeAnimController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    currentUser = AuthService.getCurrentUser();
    _initializePromos();
    _loadMyCoupons();
    _initShakeDetector();

    _shakeAnimController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 10).animate(
      CurvedAnimation(parent: _shakeAnimController, curve: Curves.elasticIn),
    );
  }

  void _initializePromos() {
    // Initialize default promos if empty
    try {
      if (HiveService.promoBox.isEmpty) {
        final now = DateTime.now();
        final defaultPromos = [
          Promo(
            id: 'shake_${DateTime.now().millisecondsSinceEpoch}',
            code: 'SHAKE${Random().nextInt(9999).toString().padLeft(4, '0')}',
            title: 'Shake & Get 15% OFF!',
            description: 'Kocok HP mu dan dapatkan diskon 15%',
            discountPercent: 15,
            minPurchase: 50000,
            maxDiscount: 30000,
            validFrom: now,
            validUntil: now.add(const Duration(days: 7)),
            promoType: 'shake',
          ),
          Promo(
            id: 'special_001',
            code: 'CUCI25',
            title: 'Diskon 25% Sepatu Kotor',
            description: 'Diskon spesial 25% untuk semua jenis sepatu',
            discountPercent: 25,
            minPurchase: 100000,
            maxDiscount: 50000,
            validFrom: now,
            validUntil: now.add(const Duration(days: 30)),
            promoType: 'special',
          ),
          Promo(
            id: 'seasonal_001',
            code: 'MURAH20K',
            title: 'Potongan Rp 20.000',
            description: 'Potongan langsung Rp 20.000',
            discountAmount: 20000,
            minPurchase: 80000,
            validFrom: now,
            validUntil: now.add(const Duration(days: 14)),
            promoType: 'seasonal',
          ),
        ];

        for (var promo in defaultPromos) {
          HiveService.promoBox.put(promo.id, promo);
        }
      }

      setState(() {
        allPromos =
            HiveService.promoBox.values.where((promo) => promo.isValid).toList()
              ..sort((a, b) => b.validUntil.compareTo(a.validUntil));
      });
    } catch (e) {
      print('Error initializing promos: $e');
      setState(() {
        allPromos = [];
      });
    }
  }

  void _loadMyCoupons() {
    if (currentUser == null) return;

    try {
      setState(() {
        myCoupons =
            HiveService.userCouponBox.values
                .where(
                  (coupon) =>
                      coupon.userId == currentUser!.id && !coupon.isUsed,
                )
                .toList()
              ..sort((a, b) => b.claimedAt.compareTo(a.claimedAt));
      });
    } catch (e) {
      print('Error loading coupons: $e');
      setState(() {
        myCoupons = [];
      });
    }
  }

  void _initShakeDetector() {
    try {
      shakeDetector = ShakeDetector.autoStart(
        onPhoneShake: (ShakeEvent event) {
          if (!isShaking) {
            _handleShake();
          }
        },
        minimumShakeCount: 2,
        shakeSlopTimeMS: 500,
        shakeCountResetTime: 3000,
        shakeThresholdGravity: 2.7,
      );
    } catch (e) {
      print('Error initializing shake detector: $e');
    }
  }

  Future<void> _handleShake() async {
    if (isShaking || currentUser == null) return;

    setState(() => isShaking = true);

    // Start animation
    _shakeAnimController.repeat(reverse: true);

    await Future.delayed(const Duration(milliseconds: 500));

    // Stop animation
    if (_shakeAnimController.isAnimating) {
      _shakeAnimController.stop();
      _shakeAnimController.reset();
    }

    try {
      // Get shake promo
      final shakePromos = allPromos
          .where((p) => p.promoType == 'shake' && p.isValid)
          .toList();

      if (shakePromos.isEmpty) {
        _showMessage('Tidak ada promo shake saat ini', isError: true);
        setState(() => isShaking = false);
        return;
      }

      // Check if already claimed today
      final today = DateTime.now();
      final todayCoupons = myCoupons.where((c) {
        return c.claimedAt.year == today.year &&
            c.claimedAt.month == today.month &&
            c.claimedAt.day == today.day;
      }).toList();

      if (todayCoupons.length >= 3) {
        _showMessage(
          'Kamu sudah claim 3 kupon hari ini. Coba lagi besok!',
          isError: true,
        );
        setState(() => isShaking = false);
        return;
      }

      // Claim random shake promo
      final promo = shakePromos[Random().nextInt(shakePromos.length)];
      final coupon = UserCoupon(
        id: 'coupon_${DateTime.now().millisecondsSinceEpoch}',
        userId: currentUser!.id,
        promoId: promo.id,
        promoCode: promo.code,
        claimedAt: DateTime.now(),
      );

      await HiveService.userCouponBox.put(coupon.id, coupon);
      _loadMyCoupons();

      // Show success
      await NotificationService.showNotification(
        title: '🎉 Kupon Berhasil Didapat!',
        body: 'Kamu mendapat ${promo.title}',
      );

      _showSuccessDialog(promo);
    } catch (e) {
      print('Error handling shake: $e');
      _showMessage('Terjadi kesalahan, coba lagi', isError: true);
    } finally {
      setState(() => isShaking = false);
    }
  }

  void _showSuccessDialog(Promo promo) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.secondary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.celebration, size: 80, color: Colors.amber),
              const SizedBox(height: 16),
              const Text(
                'Selamat!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Kamu mendapat kupon:',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      promo.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.primary,
                          width: 2,
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: Text(
                        promo.code,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Oke, Siap!',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
      ),
    );
  }

  @override
  void dispose() {
    shakeDetector?.stopListening();
    _shakeAnimController.dispose();
    super.dispose();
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
          'Promo & Diskon',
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
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Shake to Get Promo Section
            AnimatedBuilder(
              animation: _shakeAnimation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(_shakeAnimation.value, 0),
                  child: child,
                );
              },
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.secondary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.secondary.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.phone_android,
                      size: 60,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Kocok HP Kamu!',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Kocok HP untuk mendapatkan kupon diskon gratis',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.9),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Max 3x per hari',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // My Coupons Section
            if (myCoupons.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    const Icon(Icons.local_offer, color: AppColors.primary),
                    const SizedBox(width: 8),
                    const Text(
                      'Kupon Saya',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${myCoupons.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: myCoupons.length,
                itemBuilder: (context, index) {
                  final coupon = myCoupons[index];
                  final promo = HiveService.promoBox.get(coupon.promoId);
                  if (promo == null) return const SizedBox();

                  return _buildCouponCard(coupon, promo, currencyFormat);
                },
              ),
              const SizedBox(height: 16),
            ],

            // All Promos Section
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Icon(Icons.discount, color: AppColors.secondary),
                  SizedBox(width: 8),
                  Text(
                    'Semua Promo',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              itemCount: allPromos.length,
              itemBuilder: (context, index) {
                final promo = allPromos[index];
                return _buildPromoCard(promo, currencyFormat);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCouponCard(
    UserCoupon coupon,
    Promo promo,
    NumberFormat currencyFormat,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.success.withOpacity(0.1),
              AppColors.success.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.success, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.success,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.confirmation_number,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      promo.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        promo.code,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.success,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Berlaku sampai ${DateFormat('dd MMM yyyy').format(promo.validUntil)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textLight,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPromoCard(Promo promo, NumberFormat currencyFormat) {
    Color promoColor = AppColors.primary;
    IconData promoIcon = Icons.discount;

    switch (promo.promoType) {
      case 'shake':
        promoColor = AppColors.secondary;
        promoIcon = Icons.phone_android;
        break;
      case 'seasonal':
        promoColor = AppColors.info;
        promoIcon = Icons.card_giftcard;
        break;
      case 'special':
        promoColor = AppColors.secondary;
        promoIcon = Icons.star;
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: promoColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(promoIcon, color: promoColor, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    promo.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    promo.description,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textLight,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (promo.minPurchase != null)
                    Text(
                      'Min. pembelian ${currencyFormat.format(promo.minPurchase)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: promoColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  Text(
                    'Berlaku sampai ${DateFormat('dd MMM yyyy').format(promo.validUntil)}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textLight,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
