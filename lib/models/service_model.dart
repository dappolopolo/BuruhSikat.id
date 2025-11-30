import 'package:hive/hive.dart';

part 'service_model.g.dart';

@HiveType(typeId: 2)
class Service extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String description;

  @HiveField(3)
  double price;

  @HiveField(4)
  int estimatedDays;

  @HiveField(5)
  String? imageUrl;

  @HiveField(6)
  String category;

  @HiveField(7)
  bool isActive;

  Service({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.estimatedDays,
    this.imageUrl,
    this.category = 'General',
    this.isActive = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'estimatedDays': estimatedDays,
      'imageUrl': imageUrl,
      'category': category,
      'isActive': isActive,
    };
  }

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      price: json['price'].toDouble(),
      estimatedDays: json['estimatedDays'],
      imageUrl: json['imageUrl'],
      category: json['category'] ?? 'General',
      isActive: json['isActive'] ?? true,
    );
  }
}
