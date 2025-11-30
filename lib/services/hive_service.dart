import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_model.dart';
import '../models/session_model.dart';
import '../models/service_model.dart';
import '../models/order_model.dart';
import '../models/order_history_model.dart';
import '../models/promo_model.dart';
import '../utils/constants.dart';

class HiveService {
  static Future<void> init() async {
    await Hive.initFlutter();

    // Register Adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(UserAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(SessionAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(ServiceAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(OrderAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(OrderHistoryAdapter());
    }
    if (!Hive.isAdapterRegistered(5)) {
      Hive.registerAdapter(PromoAdapter());
    }
    if (!Hive.isAdapterRegistered(6)) {
      Hive.registerAdapter(UserCouponAdapter());
    }

    // Open Boxes
    await Hive.openBox<User>(AppConstants.userBoxName);
    await Hive.openBox<Session>(AppConstants.sessionBoxName);
    await Hive.openBox<Service>(AppConstants.serviceBoxName);
    await Hive.openBox<Order>(AppConstants.orderBoxName);
    await Hive.openBox<OrderHistory>('order_history');
    await Hive.openBox<Promo>('promos');
    await Hive.openBox<UserCoupon>('user_coupons');

    // Initialize default services if empty
    await _initializeDefaultServices();
  }

  static Future<void> _initializeDefaultServices() async {
    final serviceBox = Hive.box<Service>(AppConstants.serviceBoxName);

    if (serviceBox.isEmpty) {
      final defaultServices = [
        Service(
          id: 's1',
          name: 'Deep Clean',
          description: 'Pembersihan menyeluruh untuk sepatu kotor berat',
          price: 25000,
          estimatedDays: 3,
          category: 'Cleaning',
        ),
        Service(
          id: 's2',
          name: 'Fast Clean',
          description: 'Pembersihan cepat untuk sepatu kotor ringan',
          price: 15000,
          estimatedDays: 1,
          category: 'Cleaning',
        ),
        Service(
          id: 's3',
          name: 'Repair',
          description: 'Perbaikan sol, jahitan, dan kerusakan sepatu',
          price: 35000,
          estimatedDays: 5,
          category: 'Repair',
        ),
        Service(
          id: 's4',
          name: 'Whitening',
          description: 'Pemutihan khusus untuk sepatu putih',
          price: 30000,
          estimatedDays: 3,
          category: 'Treatment',
        ),
        Service(
          id: 's5',
          name: 'Repaint',
          description: 'Pengecatan ulang sepatu sesuai warna pilihan',
          price: 50000,
          estimatedDays: 7,
          category: 'Treatment',
        ),
        Service(
          id: 's6',
          name: 'Unyellowing',
          description: 'Menghilangkan warna kuning pada midsole',
          price: 40000,
          estimatedDays: 4,
          category: 'Treatment',
        ),
      ];

      for (var service in defaultServices) {
        await serviceBox.add(service);
      }
    }
  }

  static Box<User> get userBox => Hive.box<User>(AppConstants.userBoxName);
  static Box<Session> get sessionBox =>
      Hive.box<Session>(AppConstants.sessionBoxName);
  static Box<Service> get serviceBox =>
      Hive.box<Service>(AppConstants.serviceBoxName);
  static Box<Order> get orderBox => Hive.box<Order>(AppConstants.orderBoxName);
  static Box<OrderHistory> get orderHistoryBox =>
      Hive.box<OrderHistory>('order_history');

  static Box<Promo> get promoBox => Hive.box<Promo>('promos');
  static Box<UserCoupon> get userCouponBox =>
      Hive.box<UserCoupon>('user_coupons');

  static Future<void> closeAll() async {
    await Hive.close();
  }
}
