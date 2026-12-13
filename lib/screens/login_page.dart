
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'home_page.dart';
import 'register_page.dart';

// SKALA UKURAN UI
double loginScale(BuildContext context) {
  final double width = MediaQuery.of(context).size.width;

  if (width >= 1000) return 1.6;
  if (width >= 600) return 1.4;
  return 1.0;
}

// SKALA KHUSUS TOMBOL DAN IKON
double loginButtonScale(BuildContext context) {
  final double width = MediaQuery.of(context).size.width;

  if (width >= 1000) return 2.1;
  if (width >= 600) return 1.8;
  return 1.0;
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const Color green = Color(0xFF195C27);
  static const Color background = Color(0xFFF5F7F0);

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool obscurePassword = true;
  bool sedangLogin = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email dan password harus diisi.'),
        ),
      );
      return;
    }

    if (sedangLogin) return;

    setState(() {
      sedangLogin = true;
    });

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const HomePage(),
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String pesan;

      switch (e.code) {
        case 'invalid-email':
          pesan = 'Format email tidak valid.';
          break;
        case 'user-not-found':
        case 'invalid-credential':
          pesan = 'Email atau password salah. Silakan coba lagi.';
          break;
        case 'wrong-password':
          pesan = 'Password yang kamu masukkan salah.';
          break;
        case 'user-disabled':
          pesan = 'Akun ini telah dinonaktifkan.';
          break;
        case 'too-many-requests':
          pesan = 'Terlalu banyak percobaan. Coba lagi nanti.';
          break;
        case 'network-request-failed':
          pesan = 'Periksa koneksi internet kamu.';
          break;
        default:
          pesan = 'Login gagal. Silakan coba kembali.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(pesan),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Terjadi kesalahan. Silakan coba kembali.'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          sedangLogin = false;
        });
      }
    }
  }

  Widget inputLabel(String title) {
    final double s = loginScale(context);

    return Padding(
      padding: EdgeInsets.only(bottom: 8 * s),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13 * s,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF263329),
        ),
      ),
    );
  }

  InputDecoration inputDecoration({
    required String hint,
    Widget? prefix,
    Widget? suffix,
  }) {
    final double s = loginScale(context);

    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontSize: 12 * s,
        color: Colors.grey,
      ),
      prefixIcon: prefix,
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: EdgeInsets.symmetric(
        horizontal: 15 * s,
        vertical: 16 * s,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12 * s),
        borderSide: const BorderSide(
          color: Color(0xFFDCE3D9),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12 * s),
        borderSide: const BorderSide(
          color: green,
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double s = loginScale(context);
    final double b = loginButtonScale(context);
    final bool large = b > 1;
    final double bs = large ? b * 0.85 : 1.0;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 25 * s,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Spacer(flex: 2),

                        // Logo
                        Center(
                          child: Container(
                            width: 78 * s,
                            height: 78 * s,
                            decoration: BoxDecoration(
                              color: const Color(0xFFDCEEDC),
                              borderRadius: BorderRadius.circular(24 * s),
                            ),
                            child: Icon(
                              Icons.landscape_outlined,
                              size: 47 * s,
                              color: green,
                            ),
                          ),
                        ),

                        SizedBox(height: 23 * s),

                        // Judul
                        Center(
                          child: Text(
                            'Selamat Datang',
                            style: TextStyle(
                              fontSize: 25 * s,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF203325),
                            ),
                          ),
                        ),

                        SizedBox(height: 8 * s),

                        Center(
                          child: Text(
                            'Masuk untuk melanjutkan perjalananmu',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.blueGrey,
                              fontSize: 12 * s,
                            ),
                          ),
                        ),

                        SizedBox(height: 34 * s),

                        // Email
                        inputLabel('Email'),

                        TextField(
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          autocorrect: false,
                          style: large ? TextStyle(fontSize: 16 * s) : null,
                          decoration: inputDecoration(
                            hint: 'Masukkan email kamu',
                            prefix: Icon(
                              Icons.email_outlined,
                              size: 20 * b,
                              color: green,
                            ),
                          ),
                        ),

                        SizedBox(height: 19 * s),

                        // Password
                        inputLabel('Password'),

                        TextField(
                          controller: passwordController,
                          obscureText: obscurePassword,
                          style: large ? TextStyle(fontSize: 16 * s) : null,
                          decoration: inputDecoration(
                            hint: 'Masukkan password',
                            prefix: Icon(
                              Icons.lock_outline,
                              size: 20 * b,
                              color: green,
                            ),
                            suffix: IconButton(
                              onPressed: () {
                                setState(() {
                                  obscurePassword = !obscurePassword;
                                });
                              },
                              icon: Icon(
                                obscurePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 20 * b,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: 12 * s),

                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Fitur lupa password belum tersedia.',
                                  ),
                                ),
                              );
                            },
                            child: Text(
                              'Lupa Password?',
                              style: TextStyle(
                                color: green,
                                fontSize: 11 * s,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: 15 * s),

                        // Tombol Login
                        SizedBox(
                          width: double.infinity,
                          height: 50 * bs,
                          child: ElevatedButton(
                            onPressed: sedangLogin ? null : login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: green,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: green.withValues(alpha: 0.6),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12 * s),
                              ),
                            ),
                            child: sedangLogin
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    'Masuk',
                                    style: TextStyle(
                                      fontSize: 14 * bs,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),

                        SizedBox(height: 18 * s),

                        // Menu Registrasi
                        Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            children: [
                              Text(
                                'Belum punya akun? ',
                                style: TextStyle(
                                  fontSize: 12 * s,
                                  color: Colors.blueGrey,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const RegisterPage(),
                                    ),
                                  );
                                },
                                child: Text(
                                  'Daftar sekarang',
                                  style: TextStyle(
                                    fontSize: 12 * s,
                                    color: green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const Spacer(flex: 2),

                        // Footer
                        Center(
                          child: Padding(
                            padding: EdgeInsets.only(bottom: 18 * s),
                            child: Text(
                              'PUNCAK TRACK',
                              style: TextStyle(
                                color: green,
                                fontSize: 10 * s,
                                letterSpacing: 2 * s,
                                fontWeight: FontWeight.bold,
                              ),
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
