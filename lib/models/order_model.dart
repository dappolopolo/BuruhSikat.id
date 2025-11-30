import 'package:hive/hive.dart';

part 'order_model.g.dart';

@HiveType(typeId: 3)
class Order extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String userId;

  @HiveField(2)
  String serviceId;

  @HiveField(3)
  String serviceName;

  @HiveField(4)
  double servicePrice;

  @HiveField(5)
  int quantity;

  @HiveField(6)
  double totalPrice;

  @HiveField(7)
  String status; // menunggu, dijemput, diproses, selesai, dikirim, dibatalkan

  @HiveField(8)
  String pickupAddress;

  @HiveField(9)
  double pickupLatitude;

  @HiveField(10)
  double pickupLongitude;

  @HiveField(11)
  String? notes;

  @HiveField(12)
  DateTime createdAt;

  @HiveField(13)
  DateTime? pickedUpAt;

  @HiveField(14)
  DateTime? processedAt;

  @HiveField(15)
  DateTime? completedAt;

  @HiveField(16)
  DateTime? deliveredAt;

  @HiveField(17)
  String? paymentMethod;

  @HiveField(18)
  bool isPaid;

  Order({
    required this.id,
    required this.userId,
    required this.serviceId,
    required this.serviceName,
    required this.servicePrice,
    required this.quantity,
    required this.totalPrice,
    this.status = 'menunggu',
    required this.pickupAddress,
    required this.pickupLatitude,
    required this.pickupLongitude,
    this.notes,
    required this.createdAt,
    this.pickedUpAt,
    this.processedAt,
    this.completedAt,
    this.deliveredAt,
    this.paymentMethod = 'Dummy Payment',
    this.isPaid = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'servicePrice': servicePrice,
      'quantity': quantity,
      'totalPrice': totalPrice,
      'status': status,
      'pickupAddress': pickupAddress,
      'pickupLatitude': pickupLatitude,
      'pickupLongitude': pickupLongitude,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'pickedUpAt': pickedUpAt?.toIso8601String(),
      'processedAt': processedAt?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'deliveredAt': deliveredAt?.toIso8601String(),
      'paymentMethod': paymentMethod,
      'isPaid': isPaid,
    };
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      userId: json['userId'],
      serviceId: json['serviceId'],
      serviceName: json['serviceName'],
      servicePrice: json['servicePrice'].toDouble(),
      quantity: json['quantity'],
      totalPrice: json['totalPrice'].toDouble(),
      status: json['status'] ?? 'menunggu',
      pickupAddress: json['pickupAddress'],
      pickupLatitude: json['pickupLatitude'].toDouble(),
      pickupLongitude: json['pickupLongitude'].toDouble(),
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
      pickedUpAt: json['pickedUpAt'] != null
          ? DateTime.parse(json['pickedUpAt'])
          : null,
      processedAt: json['processedAt'] != null
          ? DateTime.parse(json['processedAt'])
          : null,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'])
          : null,
      deliveredAt: json['deliveredAt'] != null
          ? DateTime.parse(json['deliveredAt'])
          : null,
      paymentMethod: json['paymentMethod'] ?? 'Dummy Payment',
      isPaid: json['isPaid'] ?? false,
    );
  }
}
