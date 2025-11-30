import 'package:hive/hive.dart';

part 'order_history_model.g.dart';

@HiveType(typeId: 4)
class OrderHistory extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String orderType; // 'antar-jemput' or 'drop-outlet'

  @HiveField(2)
  final String? address;

  @HiveField(3)
  final double? latitude;

  @HiveField(4)
  final double? longitude;

  @HiveField(5)
  final String? outletName;

  @HiveField(6)
  final String whatsappNumber;

  @HiveField(7)
  final DateTime? pickupDate;

  @HiveField(8)
  final String? pickupTime;

  @HiveField(9)
  final String timezone;

  @HiveField(10)
  final Map<String, dynamic> items; // {itemName: quantity}

  @HiveField(11)
  final double totalPrice;

  @HiveField(12)
  final String currency;

  @HiveField(13)
  final double exchangeRate;

  @HiveField(14)
  final String? couponCode;

  @HiveField(15)
  final DateTime createdAt;

  @HiveField(16)
  String status; // 'pending', 'processing', 'completed', 'cancelled'

  OrderHistory({
    required this.id,
    required this.orderType,
    this.address,
    this.latitude,
    this.longitude,
    this.outletName,
    required this.whatsappNumber,
    this.pickupDate,
    this.pickupTime,
    required this.timezone,
    required this.items,
    required this.totalPrice,
    required this.currency,
    required this.exchangeRate,
    this.couponCode,
    required this.createdAt,
    this.status = 'pending',
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderType': orderType,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'outletName': outletName,
      'whatsappNumber': whatsappNumber,
      'pickupDate': pickupDate?.toIso8601String(),
      'pickupTime': pickupTime,
      'timezone': timezone,
      'items': items,
      'totalPrice': totalPrice,
      'currency': currency,
      'exchangeRate': exchangeRate,
      'couponCode': couponCode,
      'createdAt': createdAt.toIso8601String(),
      'status': status,
    };
  }

  // Create from JSON
  factory OrderHistory.fromJson(Map<String, dynamic> json) {
    return OrderHistory(
      id: json['id'],
      orderType: json['orderType'],
      address: json['address'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      outletName: json['outletName'],
      whatsappNumber: json['whatsappNumber'],
      pickupDate: json['pickupDate'] != null
          ? DateTime.parse(json['pickupDate'])
          : null,
      pickupTime: json['pickupTime'],
      timezone: json['timezone'],
      items: Map<String, dynamic>.from(json['items']),
      totalPrice: json['totalPrice'],
      currency: json['currency'],
      exchangeRate: json['exchangeRate'],
      couponCode: json['couponCode'],
      createdAt: DateTime.parse(json['createdAt']),
      status: json['status'] ?? 'pending',
    );
  }
}
