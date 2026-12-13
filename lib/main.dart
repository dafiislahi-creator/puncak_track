
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'firebase_options.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Inisialisasi Hive
  await Hive.initFlutter();

  // Membuka database
  final historyBox = await Hive.openBox('trek_history');
  await Hive.openBox('checkpoints');
  await Hive.openBox('active_session');

  // Informasi pengecekan database
  debugPrint('========== CEK DATABASE HIVE ==========');
  debugPrint('Jumlah riwayat: ${historyBox.length}');
  debugPrint('========================================');

  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Puncak Track',
      debugShowCheckedModeBanner: false,
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,

      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF5F7F0),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF195C27),
          primary: const Color(0xFF195C27),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF5F7F0),
          foregroundColor: Color(0xFF222B23),
          elevation: 0,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF195C27),
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        useMaterial3: true,
      ),

      home: const SplashScreen(),
    );
  }
}
