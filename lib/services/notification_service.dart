import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const initSettings = InitializationSettings(android: androidSettings);

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        // Handle notification tap
      },
    );
  }

  static Future<void> requestPermission() async {
    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await androidPlugin?.requestNotificationsPermission();
  }

  static Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'general_channel',
      'General Notifications',
      channelDescription: 'General app notifications',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const details = NotificationDetails(android: androidDetails);

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
      payload: payload,
    );
  }

  static Future<void> showOrderStatusNotification({
    required String orderId,
    required String title,
    required String body,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'order_status_channel',
      'Order Status',
      channelDescription: 'Notifications for order status updates',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );

    const details = NotificationDetails(android: androidDetails);

    await _notifications.show(orderId.hashCode, title, body, details);
  }

  static Future<void> showOrderCreatedNotification(String orderId) async {
    await showOrderStatusNotification(
      orderId: orderId,
      title: 'Pesanan Dibuat',
      body: 'Pesanan Anda berhasil dibuat dan menunggu pickup',
    );
  }

  static Future<void> showOrderPickedUpNotification(String orderId) async {
    await showOrderStatusNotification(
      orderId: orderId,
      title: 'Sepatu Dijemput',
      body: 'Sepatu Anda sedang dalam perjalanan ke toko',
    );
  }

  static Future<void> showOrderProcessingNotification(String orderId) async {
    await showOrderStatusNotification(
      orderId: orderId,
      title: 'Sepatu Sedang Diproses',
      body: 'Sepatu Anda sedang dalam proses pembersihan',
    );
  }

  static Future<void> showOrderCompletedNotification(String orderId) async {
    await showOrderStatusNotification(
      orderId: orderId,
      title: 'Sepatu Selesai Dicuci',
      body: 'Sepatu Anda sudah selesai dan siap dikirim',
    );
  }

  static Future<void> showOrderDeliveredNotification(String orderId) async {
    await showOrderStatusNotification(
      orderId: orderId,
      title: 'Sepatu Sedang Dikirim',
      body: 'Sepatu Anda sedang dalam perjalanan ke alamat Anda',
    );
  }

  static Future<void> showOrderCancelledNotification(String orderId) async {
    await showOrderStatusNotification(
      orderId: orderId,
      title: 'Pesanan Dibatalkan',
      body:
          'Pesanan #${orderId.substring(orderId.length - 6)} telah dibatalkan',
    );
  }

  static Future<void> showOrderDeletedNotification(String orderId) async {
    await showOrderStatusNotification(
      orderId: orderId,
      title: 'Pesanan Dihapus',
      body: 'Pesanan #${orderId.substring(orderId.length - 6)} telah dihapus',
    );
  }

  static Future<void> showOrderMarkedCompletedNotification(
    String orderId,
  ) async {
    await showOrderStatusNotification(
      orderId: orderId,
      title: 'Pesanan Selesai',
      body:
          'Pesanan #${orderId.substring(orderId.length - 6)} ditandai selesai',
    );
  }
}
