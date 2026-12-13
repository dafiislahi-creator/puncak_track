
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

double registerScale(BuildContext context) {
  final width = MediaQuery.of(context).size.width;

  if (width >= 1000) return 1.6;
  if (width >= 600) return 1.4;
  return 1.0;
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  static const Color green = Color(0xFF195C27);
  static const Color background = Color(0xFFF5F7F0);

  final namaController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final konfirmasiController = TextEditingController();

  bool obscurePassword = true;
  bool obscureKonfirmasi = true;
  bool sedangRegistrasi = false;

  @override
  void dispose() {
    namaController.dispose();
    emailController.dispose();
    passwordController.dispose();
    konfirmasiController.dispose();
    super.dispose();
  }

  Future<void> registrasi() async {
    final nama = namaController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final konfirmasi = konfirmasiController.text;

    if (nama.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        konfirmasi.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua kolom harus diisi.'),
        ),
      );
      return;
    }

    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password minimal 6 karakter.'),
        ),
      );
      return;
    }

    if (password != konfirmasi) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Konfirmasi password tidak sama.'),
        ),
      );
      return;
    }

    if (sedangRegistrasi) return;

    setState(() {
      sedangRegistrasi = true;
    });

    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await credential.user?.updateDisplayName(nama);

      // Kembali ke halaman login agar pengguna login menggunakan akun barunya.
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registrasi berhasil! Silakan login.'),
          backgroundColor: Color(0xFF287D36),
        ),
      );

      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String pesan;

      switch (e.code) {
        case 'email-already-in-use':
          pesan = 'Email sudah terdaftar. Gunakan email lain.';
          break;
        case 'invalid-email':
          pesan = 'Format email tidak valid.';
          break;
        case 'weak-password':
          pesan = 'Password terlalu lemah. Gunakan minimal 6 karakter.';
          break;
        case 'network-request-failed':
          pesan = 'Periksa koneksi internet kamu.';
          break;
        case 'operation-not-allowed':
          pesan = 'Metode Email/Password belum diaktifkan di Firebase.';
          break;
        default:
          pesan = 'Registrasi gagal. Silakan coba kembali.';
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
          content: Text('Terjadi kesalahan saat registrasi.'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          sedangRegistrasi = false;
        });
      }
    }
  }

  Widget inputLabel(String title, double s) {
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
    required double s,
    Widget? prefix,
    Widget? suffix,
  }) {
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
    final s = registerScale(context);

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        foregroundColor: green,
        title: Text(
          'Registrasi',
          style: TextStyle(
            fontSize: 18 * s,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: 25 * s,
            vertical: 20 * s,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 550),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 75 * s,
                      height: 75 * s,
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCEEDC),
                        borderRadius: BorderRadius.circular(23 * s),
                      ),
                      child: Icon(
                        Icons.person_add_alt_1,
                        size: 43 * s,
                        color: green,
                      ),
                    ),
                  ),

                  SizedBox(height: 22 * s),

                  Center(
                    child: Text(
                      'Buat Akun Baru',
                      style: TextStyle(
                        fontSize: 24 * s,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF203325),
                      ),
                    ),
                  ),

                  SizedBox(height: 8 * s),

                  Center(
                    child: Text(
                      'Daftar untuk mulai menjelajahi Puncak Track',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12 * s,
                        color: Colors.blueGrey,
                      ),
                    ),
                  ),

                  SizedBox(height: 30 * s),

                  inputLabel('Nama Lengkap', s),
                  TextField(
                    controller: namaController,
                    textCapitalization: TextCapitalization.words,
                    decoration: inputDecoration(
                      hint: 'Masukkan nama lengkap',
                      s: s,
                      prefix: Icon(
                        Icons.person_outline,
                        color: green,
                        size: 20 * s,
                      ),
                    ),
                  ),

                  SizedBox(height: 18 * s),

                  inputLabel('Email', s),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    decoration: inputDecoration(
                      hint: 'Masukkan email kamu',
                      s: s,
                      prefix: Icon(
                        Icons.email_outlined,
                        color: green,
                        size: 20 * s,
                      ),
                    ),
                  ),

                  SizedBox(height: 18 * s),

                  inputLabel('Password', s),
                  TextField(
                    controller: passwordController,
                    obscureText: obscurePassword,
                    decoration: inputDecoration(
                      hint: 'Minimal 6 karakter',
                      s: s,
                      prefix: Icon(
                        Icons.lock_outline,
                        color: green,
                        size: 20 * s,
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
                          color: Colors.grey,
                          size: 20 * s,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 18 * s),

                  inputLabel('Konfirmasi Password', s),
                  TextField(
                    controller: konfirmasiController,
                    obscureText: obscureKonfirmasi,
                    decoration: inputDecoration(
                      hint: 'Masukkan ulang password',
                      s: s,
                      prefix: Icon(
                        Icons.lock_outline,
                        color: green,
                        size: 20 * s,
                      ),
                      suffix: IconButton(
                        onPressed: () {
                          setState(() {
                            obscureKonfirmasi = !obscureKonfirmasi;
                          });
                        },
                        icon: Icon(
                          obscureKonfirmasi
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: Colors.grey,
                          size: 20 * s,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 28 * s),

                  SizedBox(
                    width: double.infinity,
                    height: 50 * s,
                    child: ElevatedButton(
                      onPressed:
                          sedangRegistrasi ? null : registrasi,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: green,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor:
                            green.withValues(alpha: 0.6),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12 * s),
                        ),
                      ),
                      child: sedangRegistrasi
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              'Daftar Sekarang',
                              style: TextStyle(
                                fontSize: 14 * s,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),

                  SizedBox(height: 20 * s),

                  Center(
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
