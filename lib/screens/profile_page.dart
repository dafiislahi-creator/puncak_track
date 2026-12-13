import 'package:flutter/material.dart';
import 'jelajah_page.dart';
import 'history_page.dart';
import 'statistik_page.dart';
import 'admin/admin_dashboard_page.dart';

// Warna utama aplikasi digunakan untuk konsistensi tampilan seluruh page.
const Color green = Color(0xFF195C27);
const Color lightGreen = Color(0xFFEAF5EC);
const Color background = Color(0xFFF8F8F2);
const Color textColor = Color(0xFF183020);
const Color greyColor = Color(0xFF89928C);

// SKALA UKURAN UI
// HP = 1.0 (tampilan asli), tablet = 1.4, laptop/layar besar = 1.6.
// Ubah angka di bawah ini jika ingin lebih besar atau lebih kecil.
double profileScale(BuildContext context) {
  final double width = MediaQuery.of(context).size.width;

  if (width >= 1000) return 1.6;
  if (width >= 600) return 1.4;
  return 1.0;
}

// SKALA KHUSUS TOMBOL DAN IKON
// Dibuat lebih besar dari skala umum agar lebih terlihat di tablet/laptop.
// HP = 1.0 (tampilan asli), tablet = 1.8, laptop/layar besar = 2.1.
double profileButtonScale(BuildContext context) {
  final double width = MediaQuery.of(context).size.width;

  if (width >= 1000) return 2.1;
  if (width >= 600) return 1.8;
  return 1.0;
}

/// Halaman profil pengguna yang menampilkan data akun, pengaturan, dan akses menu tambahan.
/// Bagian ini berfungsi sebagai pusat informasi personal pengguna sebelum masuk ke fitur pendakian.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Index 3 menandakan tab "Profil" sedang aktif pada bottom navigation.
  // Jika tombol lain ditekan, maka navigasi akan berpindah ke halaman lain.
  int selectedIndex = 3;
  bool darkMode = false;

  /// Menampilkan notifikasi singkat di bagian bawah layar.
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  /// Navigasi antar tab utama: Beranda, Jelajah, Riwayat, dan Profil.
  /// Profil sendiri tidak memindah halaman karena tab ini sedang aktif.
  void navigateTo(int index) {
    if (index == 0) {
      Navigator.popUntil(context, (route) => route.isFirst);
    } else if (index == 1) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const JelajahPage(),
        ),
      );
    } else if (index == 2) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const HistoryPage(),
        ),
      );
    }
  }

  /// Membuka halaman detail profil keselamatan untuk data identitas dan kontak darurat.
  void openSafetyProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SafetyProfilePage(),
      ),
    );
  }

  /// Membuka halaman statistik pendakian agar pengguna bisa melihat aktivitasnya.
  void openStatistics() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const StatistikPage(),
      ),
    );
  }

  /// Validasi sebelum logout: menampilkan dialog konfirmasi agar pengguna tidak keluar secara tidak sengaja.
  void confirmLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar Akun'),
        content: const Text(
          'Apakah kamu yakin ingin keluar dari akun?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Batal',
              style: TextStyle(color: greyColor),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              showMessage('Fitur logout belum dihubungkan');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  Widget bottomItem(IconData icon, String label, int index) {
    final bool active = selectedIndex == index;
    final double s = profileScale(context);
    final double b = profileButtonScale(context);
    final bool large = b > 1;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            selectedIndex = index;
          });

          if (index != 3) {
            navigateTo(index);
          }
        },
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 9 * s),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Di tablet/laptop, menu aktif diberi latar "pil" agar lebih jelas.
              Container(
                padding: large
                    ? EdgeInsets.symmetric(horizontal: 18 * s, vertical: 5 * s)
                    : EdgeInsets.zero,
                decoration: large && active
                    ? BoxDecoration(
                        color: darkMode
                            ? Colors.white12
                            : lightGreen,
                        borderRadius: BorderRadius.circular(20 * s),
                      )
                    : null,
                child: Icon(
                  icon,
                  size: 23 * b,
                  color: active ? green : greyColor,
                ),
              ),
              SizedBox(height: 4 * s),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11 * (large ? b * 0.9 : s),
                  color: active ? green : greyColor,
                  fontWeight:
                      active ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double s = profileScale(context);
    final double b = profileButtonScale(context);
    final bool large = b > 1;

    // Skala tombol "Keluar dari Akun": lebih besar dari skala umum,
    // tapi tidak sebesar ikon.
    final double bs = large ? b * 0.85 : 1.0;

    final Color pageColor =
        darkMode ? const Color(0xFF17221A) : background;
    final Color cardColor =
        darkMode ? const Color(0xFF26352A) : Colors.white;
    final Color primaryText =
        darkMode ? Colors.white : textColor;

    return Scaffold(
      backgroundColor: pageColor,
      body: SafeArea(
        child: Column(
          children: [
            // HEADER: bagian paling atas berisi judul halaman profil dan tombol mode gelap.
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 18 * s,
                vertical: 14 * s,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.landscape_outlined,
                    color: green,
                    size: 33 * b,
                  ),
                  SizedBox(width: 10 * s),
                  Expanded(
                    child: Text(
                      'Profil',
                      style: TextStyle(
                        fontSize: 21 * s,
                        fontWeight: FontWeight.bold,
                        color: primaryText,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        darkMode = !darkMode;
                      });
                    },
                    iconSize: 24 * b,
                    // Di tablet/laptop tombol diberi latar agar lebih terlihat.
                    style: large
                        ? IconButton.styleFrom(
                            backgroundColor: darkMode
                                ? Colors.white12
                                : lightGreen,
                            padding: EdgeInsets.all(10 * s),
                          )
                        : null,
                    icon: Icon(
                      darkMode
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      color: primaryText,
                    ),
                  ),
                ],
              ),
            ),

            // PROFILE CONTENT: area utama berisi data akun, menu pengaturan, dan tombol aksi penting.
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16 * s),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // USER INFORMATION: kartu identitas pengguna seperti nama, email, dan status role.
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(18 * s),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(16 * s),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 65 * s,
                            height: 65 * s,
                            decoration: const BoxDecoration(
                              color: lightGreen,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                'RP',
                                style: TextStyle(
                                  color: green,
                                  fontSize: 22 * s,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 15 * s),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Raka Pratama',
                                  style: TextStyle(
                                    fontSize: 18 * s,
                                    fontWeight: FontWeight.bold,
                                    color: primaryText,
                                  ),
                                ),
                                SizedBox(height: 5 * s),
                                Text(
                                  'raka@email.com',
                                  style: TextStyle(
                                    fontSize: 13 * s,
                                    color: darkMode
                                        ? Colors.white70
                                        : greyColor,
                                  ),
                                ),
                                SizedBox(height: 5 * s),
                                Text(
                                  'Pendaki',
                                  style: TextStyle(
                                    color: green,
                                    fontSize: 12 * s,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.edit_outlined,
                            color: darkMode ? Colors.white70 : greyColor,
                            size: 21 * b,
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 22 * s),

                    // Pengaturan akun berisi menu yang berkaitan dengan keamanan, notifikasi, dan statistik.
                    Text(
                      'Pengaturan Akun',
                      style: TextStyle(
                        fontSize: 16 * s,
                        fontWeight: FontWeight.bold,
                        color: primaryText,
                      ),
                    ),
                    SizedBox(height: 10 * s),

                    // ACCOUNT MENU
                    MenuCard(
                      darkMode: darkMode,
                      items: const [
                        MenuItem(
                          icon: Icons.shield_outlined,
                          title: 'Profil Keselamatan',
                          subtitle: 'Identitas dan kontak darurat',
                        ),
                        MenuItem(
                          icon: Icons.notifications_none,
                          title: 'Notifikasi',
                          subtitle: 'Pengaturan pemberitahuan',
                        ),
                        MenuItem(
                          icon: Icons.bar_chart_outlined,
                          title: 'Statistik Pendakian',
                          subtitle: 'Lihat aktivitas pendakian',
                        ),
                      ],
                      onTap: (index) {
                        if (index == 0) {
                          openSafetyProfile();
                        } else if (index == 1) {
                          showMessage('Pengaturan notifikasi');
                        } else if (index == 2) {
                          openStatistics();
                        }
                      },
                    ),

                    SizedBox(height: 20 * s),

                    // Akses pengguna menampilkan peran yang mungkin dipilih oleh user seperti ranger atau admin.
                    Text(
                      'Akses Pengguna',
                      style: TextStyle(
                        fontSize: 16 * s,
                        fontWeight: FontWeight.bold,
                        color: primaryText,
                      ),
                    ),
                    SizedBox(height: 10 * s),

                    // ROLE MENU
                    MenuCard(
                      darkMode: darkMode,
                      items: const [
                        MenuItem(
                          icon: Icons.explore_outlined,
                          title: 'Dashboard Ranger/Pemandu',
                          subtitle: 'Kelola aktivitas pendakian',
                        ),
                        MenuItem(
                          icon: Icons.admin_panel_settings_outlined,
                          title: 'Dashboard Admin',
                          subtitle: 'Pantau pendaki dan laporan SOS',
                        ),
                      ],
                      onTap: (index) {
                        if (index == 0) {
                          showMessage('Dashboard Ranger/Pemandu');
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const AdminDashboardPage(),
                            ),
                          );
                        }
                      },
                    ),

                    SizedBox(height: 20 * s),

                    // AUTOMATIC SYNC: informasi bahwa data pendakian sudah tersinkronisasi secara otomatis.
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(15 * s),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(14 * s),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.sync,
                            color: green,
                            size: 25 * b,
                          ),
                          SizedBox(width: 12 * s),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Sinkronisasi Otomatis',
                                  style: TextStyle(
                                    fontSize: 14 * s,
                                    fontWeight: FontWeight.bold,
                                    color: primaryText,
                                  ),
                                ),
                                SizedBox(height: 4 * s),
                                Text(
                                  'Data pendakian tersinkronisasi',
                                  style: TextStyle(
                                    fontSize: 12 * s,
                                    color: darkMode
                                        ? Colors.white70
                                        : greyColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.check_circle,
                            color: green,
                            size: 22 * b,
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20 * s),

                    // LOGOUT: tombol paling penting untuk keluar dari akun dengan konfirmasi tambahan.
                    SizedBox(
                      width: double.infinity,
                      height: 49 * bs,
                      child: ElevatedButton.icon(
                        onPressed: confirmLogout,
                        icon: Icon(Icons.logout, size: 19 * b),
                        label: Text(
                          'Keluar dari Akun',
                          style: TextStyle(
                            fontSize: 14 * bs,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: green,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12 * s),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 20 * s),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: cardColor,
          border: Border(
            top: BorderSide(
              color: darkMode
                  ? Colors.white12
                  : const Color(0xFFE8EDE8),
            ),
          ),
        ),
        child: SafeArea(
          child: Row(
            children: [
              bottomItem(Icons.home_outlined, 'Beranda', 0),
              bottomItem(Icons.explore_outlined, 'Jelajah', 1),
              bottomItem(Icons.history, 'Riwayat', 2),
              bottomItem(Icons.person_outline, 'Profil', 3),
            ],
          ),
        ),
      ),
    );
  }
}

/// Model data untuk setiap item menu di profil.
/// Setiap item berisi icon, judul, dan keterangan singkat yang ditampilkan pada kartu menu.
class MenuItem {
  final IconData icon;
  final String title;
  final String subtitle;

  const MenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
}

/// Kartu reusable yang menampilkan daftar menu dengan efek klik dan pembatas antar item.
/// Digunakan untuk mengelompokkan menu akun dan akses pengguna agar tampilan lebih konsisten.
class MenuCard extends StatelessWidget {
  final List<MenuItem> items;
  final Function(int) onTap;
  final bool darkMode;

  const MenuCard({
    super.key,
    required this.items,
    required this.onTap,
    this.darkMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final double s = profileScale(context);
    final double b = profileButtonScale(context);

    final Color cardColor =
        darkMode ? const Color(0xFF26352A) : Colors.white;
    final Color primaryText =
        darkMode ? Colors.white : textColor;

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15 * s),
      ),
      child: Column(
        children: List.generate(items.length, (index) {
          final item = items[index];

          return Column(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(15 * s),
                onTap: () => onTap(index),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 15 * s,
                    vertical: 14 * s,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        item.icon,
                        color: green,
                        size: 25 * b,
                      ),
                      SizedBox(width: 13 * s),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: TextStyle(
                                fontSize: 14 * s,
                                fontWeight: FontWeight.w600,
                                color: primaryText,
                              ),
                            ),
                            SizedBox(height: 4 * s),
                            Text(
                              item.subtitle,
                              style: TextStyle(
                                fontSize: 12 * s,
                                color: darkMode
                                    ? Colors.white70
                                    : greyColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        color: darkMode ? Colors.white54 : greyColor,
                        size: 23 * b,
                      ),
                    ],
                  ),
                ),
              ),
              if (index != items.length - 1)
                Divider(
                  height: 1,
                  thickness: 0.7,
                  // Sejajar dengan awal teks: padding + ikon + jarak.
                  indent: 15 * s + 25 * b + 13 * s,
                  color: darkMode
                      ? Colors.white12
                      : const Color(0xFFE8EDE8),
                ),
            ],
          );
        }),
      ),
    );
  }
}

/// Halaman detail profil keselamatan.
/// Di sini terdapat data kontak darurat, status verifikasi, dan informasi keamanan pendaki.
class SafetyProfilePage extends StatelessWidget {
  const SafetyProfilePage({super.key});

  /// Menampilkan snackbar di halaman profil keselamatan untuk memberi tahu aksi yang sedang berjalan.
  void showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  /// Widget helper untuk menampilkan baris informasi seperti nomor telepon dan status verifikasi.
  Widget infoRow(
    BuildContext context,
    IconData icon,
    String title,
    String value,
  ) {
    final double s = profileScale(context);
    final double b = profileButtonScale(context);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 11 * s),
      child: Row(
        children: [
          Icon(icon, color: green, size: 21 * b),
          SizedBox(width: 13 * s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: greyColor,
                    fontSize: 12 * s,
                  ),
                ),
                SizedBox(height: 4 * s),
                Text(
                  value,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14 * s,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget statusChip(
    BuildContext context,
    String label,
    Color color,
    Color chipBackground,
  ) {
    final double s = profileScale(context);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 11 * s,
        vertical: 8 * s,
      ),
      decoration: BoxDecoration(
        color: chipBackground,
        borderRadius: BorderRadius.circular(20 * s),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10 * s,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double s = profileScale(context);
    final double b = profileButtonScale(context);
    final bool large = b > 1;

    // Skala tombol: lebih besar dari skala umum, tapi tidak sebesar ikon.
    final double bs = large ? b * 0.85 : 1.0;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Column(
          children: [
            // HEADER: tombol kembali dan judul halaman profil keselamatan.
            SizedBox(
              height: 60 * s,
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.arrow_back,
                      color: textColor,
                      size: 24 * b,
                    ),
                  ),
                  Text(
                    'Profil Keselamatan',
                    style: TextStyle(
                      fontSize: 18 * s,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                ],
              ),
            ),

            // CONTENT: semua detail penting untuk keamanan pendaki seperti identitas, kontak darurat, dan verifikasi akun.
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  16 * s, 10 * s, 16 * s, 20 * s,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // PROFILE CARD: ringkasan identitas utama pendaki dengan status verifikasi.
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(17 * s),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16 * s),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 62 * s,
                            height: 62 * s,
                            decoration: const BoxDecoration(
                              color: lightGreen,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                'RP',
                                style: TextStyle(
                                  color: green,
                                  fontSize: 19 * s,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 15 * s),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Raka Pratama',
                                  style: TextStyle(
                                    fontSize: 18 * s,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),
                                SizedBox(height: 5 * s),
                                Text(
                                  'Pendaki',
                                  style: TextStyle(
                                    fontSize: 13 * s,
                                    color: greyColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 11 * s,
                              vertical: 7 * s,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF3D6),
                              borderRadius: BorderRadius.circular(20 * s),
                            ),
                            child: Text(
                              'PENDING',
                              style: TextStyle(
                                color: const Color(0xFFB7791F),
                                fontSize: 10 * s,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 16 * s),

                    // Informasi identitas berisi data dasar yang penting untuk keperluan keamanan dan verifikasi akun.
                    Text(
                      'Informasi Identitas',
                      style: TextStyle(
                        fontSize: 16 * s,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    SizedBox(height: 9 * s),

                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 15 * s,
                        vertical: 3 * s,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15 * s),
                      ),
                      child: Column(
                        children: [
                          infoRow(
                            context,
                            Icons.phone_outlined,
                            'Nomor Telepon',
                            '+62 812 3456 7890',
                          ),
                          const Divider(
                            height: 1,
                            color: Color(0xFFE8EDE8),
                          ),
                          infoRow(
                            context,
                            Icons.badge_outlined,
                            'Nomor Identitas',
                            '3273••••••••0001',
                          ),
                          const Divider(
                            height: 1,
                            color: Color(0xFFE8EDE8),
                          ),
                          infoRow(
                            context,
                            Icons.verified_user_outlined,
                            'Status Verifikasi',
                            'Sedang ditinjau',
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 17 * s),

                    // Kontak darurat adalah data utama yang dipakai saat pendaki sedang dalam kondisi darurat.
                    Text(
                      'Kontak Darurat',
                      style: TextStyle(
                        fontSize: 16 * s,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    SizedBox(height: 9 * s),

                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(15 * s),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15 * s),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 48 * s,
                                height: 48 * s,
                                decoration: const BoxDecoration(
                                  color: lightGreen,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.person_outline,
                                  color: green,
                                  size: 25 * b,
                                ),
                              ),
                              SizedBox(width: 13 * s),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Dina Pratama',
                                      style: TextStyle(
                                        fontSize: 15 * s,
                                        fontWeight: FontWeight.bold,
                                        color: textColor,
                                      ),
                                    ),
                                    SizedBox(height: 4 * s),
                                    Text(
                                      'Adik',
                                      style: TextStyle(
                                        fontSize: 12 * s,
                                        color: greyColor,
                                      ),
                                    ),
                                    SizedBox(height: 4 * s),
                                    Text(
                                      '+62 813 8877 2100',
                                      style: TextStyle(
                                        fontSize: 13 * s,
                                        color: textColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () {
                                  showMessage(
                                    context,
                                    'Menghubungi kontak darurat...',
                                  );
                                },
                                iconSize: 24 * b,
                                // Di tablet/laptop tombol diberi latar agar lebih terlihat.
                                style: large
                                    ? IconButton.styleFrom(
                                        backgroundColor: lightGreen,
                                        padding: EdgeInsets.all(10 * s),
                                      )
                                    : null,
                                icon: Icon(
                                  Icons.call,
                                  color: green,
                                  size: 23 * b,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 15 * s),
                          SizedBox(
                            width: double.infinity,
                            height: 47 * bs,
                            child: OutlinedButton(
                              onPressed: () {
                                showMessage(
                                  context,
                                  'Fitur pengelolaan kontak darurat',
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: green,
                                side: const BorderSide(color: green),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10 * s),
                                ),
                              ),
                              child: Text(
                                'Kelola Kontak Darurat',
                                style: TextStyle(
                                  fontSize: 14 * bs,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 17 * s),

                    // Verifikasi akun menunjukkan tahap proses validasi user sebelum bisa menggunakan fitur tertentu.
                    Text(
                      'Verifikasi Akun',
                      style: TextStyle(
                        fontSize: 16 * s,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    SizedBox(height: 9 * s),

                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(15 * s),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15 * s),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Status Verifikasi',
                            style: TextStyle(
                              fontSize: 13 * s,
                              fontWeight: FontWeight.w600,
                              color: textColor,
                            ),
                          ),
                          SizedBox(height: 12 * s),
                          Wrap(
                            spacing: 7 * s,
                            runSpacing: 8 * s,
                            children: [
                              statusChip(
                                context,
                                'UNVERIFIED',
                                greyColor,
                                const Color(0xFFF0F1F0),
                              ),
                              statusChip(
                                context,
                                'PENDING',
                                const Color(0xFFB7791F),
                                const Color(0xFFFFF3D6),
                              ),
                              statusChip(
                                context,
                                'VERIFIED',
                                green,
                                lightGreen,
                              ),
                              statusChip(
                                context,
                                'REJECTED',
                                Colors.red,
                                const Color(0xFFFFE8E8),
                              ),
                            ],
                          ),
                          SizedBox(height: 15 * s),
                          SizedBox(
                            width: double.infinity,
                            height: 49 * bs,
                            child: ElevatedButton(
                              onPressed: () {
                                showMessage(
                                  context,
                                  'Pengajuan verifikasi berhasil dikirim',
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: green,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10 * s),
                                ),
                              ),
                              child: Text(
                                'Ajukan Verifikasi',
                                style: TextStyle(
                                  fontSize: 14 * bs,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 16 * s),

                    // SECURITY NOTE: catatan penting untuk menjelaskan fungsi data keselamatan pendaki.
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(14 * s),
                      decoration: BoxDecoration(
                        color: lightGreen,
                        borderRadius: BorderRadius.circular(13 * s),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.shield_outlined,
                            color: green,
                            size: 21 * b,
                          ),
                          SizedBox(width: 11 * s),
                          Expanded(
                            child: Text(
                              'Informasi keselamatan digunakan untuk membantu melindungi pendaki selama melakukan aktivitas pendakian.',
                              style: TextStyle(
                                color: textColor,
                                fontSize: 12 * s,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}