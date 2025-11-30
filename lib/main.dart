import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'services/hive_service.dart';
import 'services/notification_service.dart';
import 'screens/splash_screen.dart';
// ignore: unused_import
import 'screens/main/order/service_detail_screen.dart';
// ignore: unused_import
import 'models/service_model.dart';
import 'screens/main/home/main_screen.dart';
import 'utils/constants.dart';
import 'utils/date_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive Database
  await HiveService.init();

  // Initialize Notifications
  await NotificationService.initialize();
  await NotificationService.requestPermission();

  // Initialize Date Formatting
  await DateHelper.initialize();

  // Set system UI
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const BuruhSikatApp());
}

class BuruhSikatApp extends StatelessWidget {
  const BuruhSikatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.secondary,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const SplashScreen(),
      onGenerateRoute: (settings) {
        if (settings.name == '/service-detail') {
          final service = settings.arguments as Service;
          return MaterialPageRoute(
            builder: (context) => ServiceDetailScreen(service: service),
          );
        }
        if (settings.name == '/main') {
          return MaterialPageRoute(builder: (context) => const MainScreen());
        }
        return null;
      },
    );
  }
}
