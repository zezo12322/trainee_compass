import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'services/database_service.dart';
import 'services/notification_service.dart';
import 'screens/auth/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تثبيت اتجاه الشاشة عمودياً فقط
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // تهيئة Firebase
  await Firebase.initializeApp();

  // تهيئة Hive للتخزين المحلي
  await DatabaseService.initHive();

  // تهيئة OneSignal للإشعارات
  await NotificationService.initialize();

  runApp(const TraineeCompassApp());
}

class TraineeCompassApp extends StatelessWidget {
  const TraineeCompassApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // يمكن إضافة Providers هنا لاحقاً
      ],
      child: MaterialApp(
        title: 'بوصلة المتدرب',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        home: const SplashScreen(),
        builder: (context, child) {
          return Directionality(
            textDirection: TextDirection.rtl, // دعم العربية
            child: child!,
          );
        },
      ),
    );
  }
}
