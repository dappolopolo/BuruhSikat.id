import 'package:hive/hive.dart';

part 'promo_model.g.dart';

@HiveType(typeId: 5)
class Promo extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String code;

  @HiveField(2)
  final String title;

  @HiveField(3)
  final String description;

  @HiveField(4)
  final int discountPercent; // Persentase diskon (10 = 10%)

  @HiveField(5)
  final double? discountAmount; // Diskon fixed amount (opsional)

  @HiveField(6)
  final double? minPurchase; // Minimal pembelian untuk pakai promo

  @HiveField(7)
  final double? maxDiscount; // Maksimal potongan

  @HiveField(8)
  final DateTime validFrom;

  @HiveField(9)
  final DateTime validUntil;

  @HiveField(10)
  final bool isActive;

  @HiveField(11)
  final String promoType; // 'shake', 'special', 'seasonal', 'first-order'

  Promo({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    this.discountPercent = 0,
    this.discountAmount,
    this.minPurchase,
    this.maxDiscount,
    required this.validFrom,
    required this.validUntil,
    this.isActive = true,
    this.promoType = 'special',
  });

  bool get isValid {
    final now = DateTime.now();
    return isActive && now.isAfter(validFrom) && now.isBefore(validUntil);
  }

  double calculateDiscount(double totalPrice) {
    if (!isValid) return 0;
    if (minPurchase != null && totalPrice < minPurchase!) return 0;

    double discount = 0;

    if (discountAmount != null) {
      discount = discountAmount!;
    } else if (discountPercent > 0) {
      discount = totalPrice * (discountPercent / 100);
    }

    if (maxDiscount != null && discount > maxDiscount!) {
      discount = maxDiscount!;
    }

    return discount;
  }
}

@HiveType(typeId: 6)
class UserCoupon extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String userId;

  @HiveField(2)
  final String promoId;

  @HiveField(3)
  final String promoCode;

  @HiveField(4)
  final DateTime claimedAt;

  @HiveField(5)
  bool isUsed;

  @HiveField(6)
  DateTime? usedAt;

  @HiveField(7)
  String? orderId; // ID pesanan yang menggunakan kupon ini

  UserCoupon({
    required this.id,
    required this.userId,
    required this.promoId,
    required this.promoCode,
    required this.claimedAt,
    this.isUsed = false,
    this.usedAt,
    this.orderId,
  });
}
