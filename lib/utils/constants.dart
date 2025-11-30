import 'package:flutter/material.dart';

// App Constants
class AppConstants {
  static const String appName = 'Buruh Sikat';
  static const String appVersion = 'v1.0.0';

  // API Base URL (ganti dengan IP lokal Anda saat testing)
  static const String apiBaseUrl = 'http://192.168.1.74:3000/api';

  // Toko Location (Sembego, Maguwoharjo, Depok, Sleman)
  static const double tokoLatitude =
      -7.7524; // Contoh koordinat area Maguwoharjo
  static const double tokoLongitude = 110.4151;
  static const double maxRadiusKm = 5.0; // Radius maksimal 5 km

  // Hive Box Names
  static const String userBoxName = 'users';
  static const String sessionBoxName = 'session';
  static const String orderBoxName = 'orders';
  static const String serviceBoxName = 'services';

  // Currency API
  static const String currencyApiKey =
      'YOUR_CURRENCY_API_KEY'; // Ganti dengan API key Anda
  static const String currencyApiUrl =
      'https://api.exchangerate-api.com/v4/latest/IDR';

  // Time Zone API
  static const String timeZoneApiUrl = 'http://worldtimeapi.org/api/timezone';
}

// App Colors
class AppColors {
  static const Color primary = Color(0xFF2C3E50);
  static const Color secondary = Color(0xFF3498DB);
  static const Color accent = Color(0xFFE74C3C);
  static const Color background = Color(0xFFE3F2FD);
  static const Color textDark = Color(0xFF2C3E50);
  static const Color textLight = Color(0xFF95A5A6);
  static const Color border = Color(0xFFDFE6E9);
  static const Color success = Color(0xFF27AE60);
  static const Color warning = Color(0xFFF39C12);
  static const Color error = Color(0xFFE74C3C);
  static const Color info = Color(0xFF3498DB);
  static const Color white = Color(0xFFFFFFFF);
}

// Order Status
enum OrderStatus { menunggu, dijemput, diproses, selesai, dikirim, dibatalkan }

extension OrderStatusExtension on OrderStatus {
  String get displayName {
    switch (this) {
      case OrderStatus.menunggu:
        return 'Menunggu Pickup';
      case OrderStatus.dijemput:
        return 'Sedang Dijemput';
      case OrderStatus.diproses:
        return 'Sedang Diproses';
      case OrderStatus.selesai:
        return 'Selesai Dicuci';
      case OrderStatus.dikirim:
        return 'Sedang Dikirim';
      case OrderStatus.dibatalkan:
        return 'Dibatalkan';
    }
  }

  Color get color {
    switch (this) {
      case OrderStatus.menunggu:
        return AppColors.warning;
      case OrderStatus.dijemput:
        return AppColors.secondary;
      case OrderStatus.diproses:
        return AppColors.primary;
      case OrderStatus.selesai:
        return AppColors.success;
      case OrderStatus.dikirim:
        return AppColors.secondary;
      case OrderStatus.dibatalkan:
        return AppColors.error;
    }
  }
}
