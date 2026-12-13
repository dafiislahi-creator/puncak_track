import 'dart:async';
import 'package:flutter/material.dart';
import 'login_page.dart';

// SKALA UKURAN UI
// HP = 1.0 (tampilan asli), tablet = 1.5, laptop/layar besar = 1.8.
// Ubah angka di bawah ini jika ingin lebih besar atau lebih kecil.
double splashScale(BuildContext context) {
  final double width = MediaQuery.of(context).size.width;

  if (width >= 1000) return 1.8;
  if (width >= 600) return 1.5;
  return 1.0;
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const Color green = Color(0xFF195C27);

  @override
  void initState() {
    super.initState();

    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginPage(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final double s = splashScale(context);

    return Scaffold(
      backgroundColor: green,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Scroll + IntrinsicHeight menjaga agar tidak overflow di layar
            // pendek (mis. HP/tablet landscape), tetapi Spacer tetap bekerja.
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                  minWidth: constraints.maxWidth,
                ),
                child: IntrinsicHeight(
                  child: SizedBox(
                    width: double.infinity,
                    child: Column(
                      children: [
                        const Spacer(flex: 3),

                        // Logo aplikasi
                        Container(
                          width: 112 * s,
                          height: 112 * s,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.landscape_outlined,
                            size: 67 * s,
                            color: green,
                          ),
                        ),

                        SizedBox(height: 24 * s),

                        // Nama aplikasi
                        Text(
                          'PUNCAK TRACK',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 27 * s,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2.5 * s,
                          ),
                        ),

                        SizedBox(height: 10 * s),

                        // Slogan
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 30 * s),
                          child: Text(
                            'Jelajahi alam, nikmati perjalanan,\ndan tetap aman di setiap langkah.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: const Color(0xFFDCEEDC),
                              fontSize: 13 * s,
                              height: 1.6,
                            ),
                          ),
                        ),

                        const Spacer(flex: 3),

                        // Loading
                        SizedBox(
                          width: 25 * s,
                          height: 25 * s,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5 * s,
                          ),
                        ),

                        SizedBox(height: 15 * s),

                        Text(
                          'Mempersiapkan perjalananmu...',
                          style: TextStyle(
                            color: const Color(0xFFDCEEDC),
                            fontSize: 11 * s,
                          ),
                        ),

                        const Spacer(flex: 1),

                        Padding(
                          padding: EdgeInsets.only(bottom: 15 * s),
                          child: Text(
                            'VERSION 1.0.0',
                            style: TextStyle(
                              color: const Color(0xFFB9D1BA),
                              fontSize: 9 * s,
                              letterSpacing: 1.5 * s,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}