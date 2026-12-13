
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'location_page.dart';
import 'history_page.dart';
import 'jelajah_page.dart';
import 'profile_page.dart';
import '../services/mountain_service.dart';

// SKALA UKURAN UI
double homeScale(BuildContext context) {
  final double width = MediaQuery.of(context).size.width;

  if (width >= 1000) return 1.6;
  if (width >= 600) return 1.4;
  return 1.0;
}

// SKALA KHUSUS TOMBOL DAN IKON
double homeButtonScale(BuildContext context) {
  final double width = MediaQuery.of(context).size.width;

  if (width >= 1000) return 2.1;
  if (width >= 600) return 1.8;
  return 1.0;
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const green = Color(0xFF195C27);

  // SAPAAN BERDASARKAN WAKTU
  String getSapaan() {
    final int jam = DateTime.now().hour;

    if (jam >= 4 && jam < 11) {
      return 'Selamat pagi,';
    } else if (jam >= 11 && jam < 15) {
      return 'Selamat siang,';
    } else if (jam >= 15 && jam < 18) {
      return 'Selamat sore,';
    } else {
      return 'Selamat malam,';
    }
  }

  // MENGAMBIL NAMA PENGGUNA DARI FIREBASE
  String getNamaPengguna() {
    final User? user = FirebaseAuth.instance.currentUser;
    final String? nama = user?.displayName;

    if (nama != null && nama.trim().isNotEmpty) {
      return nama.trim();
    }

    return 'Pendaki';
  }

  // JUDUL SECTION
  Widget sectionTitle(
    BuildContext context,
    String title,
    String action,
  ) {
    final double s = homeScale(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16 * s,
            fontWeight: FontWeight.w600,
          ),
        ),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const JelajahPage(),
              ),
            );
          },
          child: Text(
            action,
            style: TextStyle(
              color: green,
              fontSize: 12 * s,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  // KARTU GUNUNG DENGAN FOTO DARI ASSETS
  Widget mountainCard(
    BuildContext context,
    String name,
    String location,
    String height,
    String image,
  ) {
    final double s = homeScale(context);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const JelajahPage(),
          ),
        );
      },
      child: Container(
        width: 145 * s,
        margin: EdgeInsets.only(right: 12 * s),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15 * s),
          border: Border.all(
            color: const Color(0xFFE0E5DE),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(15 * s),
              ),
              child: SizedBox(
                height: 80 * s,
                width: double.infinity,
                child: image.isNotEmpty
                    ? Image.asset(
                        image,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: const Color(0xFFDDEEDB),
                            child: const Icon(
                              Icons.landscape_outlined,
                              color: green,
                              size: 42,
                            ),
                          );
                        },
                      )
                    : Container(
                        color: const Color(0xFFDDEEDB),
                        child: const Icon(
                          Icons.landscape_outlined,
                          color: green,
                          size: 42,
                        ),
                      ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(10 * s),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13 * s,
                    ),
                  ),
                  SizedBox(height: 4 * s),
                  Text(
                    '$location • $height',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 10 * s,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // DAFTAR GUNUNG POPULER DARI FIRESTORE
  Widget buildGunungPopuler(BuildContext context) {
    final double s = homeScale(context);

    return StreamBuilder(
      stream: MountainService.instance.pantauGunung(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 20 * s),
            child: Text(
              'Gagal mengambil data gunung.',
              style: TextStyle(
                color: Colors.red,
                fontSize: 12 * s,
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 25 * s),
            child: const Center(
              child: CircularProgressIndicator(
                color: green,
              ),
            ),
          );
        }

        final docs = snapshot.data?.docs ?? [];

        if (docs.isEmpty) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 20 * s),
            child: Text(
              'Belum ada data gunung.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12 * s,
              ),
            ),
          );
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: docs.map((doc) {
              final data = doc.data();

              final String nama =
                  data['nama']?.toString() ?? 'Tanpa nama';

              final String lokasi =
                  data['lokasi']?.toString() ?? '-';

              final String ketinggian =
                  data['ketinggian']?.toString() ?? '-';

              // MENGAMBIL PATH FOTO DARI FIRESTORE
              final String image =
                  data['image']?.toString() ?? '';

              return mountainCard(
                context,
                nama,
                lokasi,
                ketinggian,
                image,
              );
            }).toList(),
          ),
        );
      },
    );
  }

  // NAVIGASI HALAMAN
  void navigateTo(BuildContext context, int index) {
    if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const JelajahPage(),
        ),
      );
    } else if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const HistoryPage(),
        ),
      );
    } else if (index == 3) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const ProfilePage(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double s = homeScale(context);
    final double b = homeButtonScale(context);
    final bool large = b > 1;

    // DATA PENGGUNA YANG SEDANG LOGIN
    final String namaUser = getNamaPengguna();
    final String sapaan = getSapaan();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            17 * s,
            15 * s,
            17 * s,
            20 * s,
          ),
          children: [
            // HEADER
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sapaan,
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12 * s,
                        ),
                      ),
                      SizedBox(height: 3 * s),
                      Text(
                        namaUser,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 21 * s,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.black12,
                    ),
                  ),
                  child: IconButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Belum ada notifikasi baru.',
                          ),
                        ),
                      );
                    },
                    iconSize: 24 * b,
                    padding: EdgeInsets.all(8 * s),
                    icon: const Icon(
                      Icons.notifications_none,
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 17 * s),

            // SEARCH
            TextField(
              readOnly: true,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const JelajahPage(),
                  ),
                );
              },
              style: large ? TextStyle(fontSize: 16 * s) : null,
              decoration: InputDecoration(
                hintText: 'Cari gunung atau jalur',
                hintStyle: TextStyle(
                  fontSize: 13 * s,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: green,
                  size: 24 * b,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: EdgeInsets.symmetric(
                  vertical: 13 * s,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14 * s),
                  borderSide: const BorderSide(
                    color: Color(0xFFE0E5DE),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14 * s),
                  borderSide: const BorderSide(
                    color: green,
                  ),
                ),
              ),
            ),

            SizedBox(height: 17 * s),

            // SESI TERAKHIR
            Container(
              padding: EdgeInsets.all(15 * s),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F7EF),
                borderRadius: BorderRadius.circular(17 * s),
                border: Border.all(
                  color: const Color(0xFFDCE8DA),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'SESI TERAKHIR',
                        style: TextStyle(
                          color: green,
                          fontWeight: FontWeight.bold,
                          fontSize: 10 * s,
                          letterSpacing: 1 * s,
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10 * s,
                          vertical: 5 * s,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCEEDC),
                          borderRadius:
                              BorderRadius.circular(20 * s),
                        ),
                        child: Text(
                          '✓ Tersinkron',
                          style: TextStyle(
                            color: green,
                            fontSize: 10 * s,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 12 * s),

                  Text(
                    'Gunung Gede',
                    style: TextStyle(
                      fontSize: 19 * s,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  SizedBox(height: 4 * s),

                  Text(
                    'Jalur Cibodas • 12 Jan 2025',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 11 * s,
                    ),
                  ),

                  Divider(height: 25 * s),

                  const Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      _SessionInfo(
                        icon: Icons.route,
                        value: '8,4 km',
                        label: 'Jarak',
                      ),
                      _SessionInfo(
                        icon: Icons.access_time,
                        value: '5j 20m',
                        label: 'Durasi',
                      ),
                      _SessionInfo(
                        icon: Icons.landscape,
                        value: '+1.120 m',
                        label: 'Naik',
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // RIWAYAT
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const HistoryPage(),
                    ),
                  );
                },
                child: Text(
                  'Lihat ringkasan ›',
                  style: TextStyle(
                    color: green,
                    fontSize: 14 * s,
                  ),
                ),
              ),
            ),

            // GUNUNG POPULER
            sectionTitle(
              context,
              'Gunung populer',
              'Lihat semua',
            ),

            SizedBox(height: 12 * s),

            buildGunungPopuler(context),

            SizedBox(height: 20 * s),

            // INFO GUNUNG
            Container(
              padding: EdgeInsets.all(14 * s),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16 * s),
                border: Border.all(
                  color: const Color(0xFFE0E5DE),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.orange,
                    size: 32 * b,
                  ),
                  SizedBox(width: 12 * s),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          'INFO GUNUNG',
                          style: TextStyle(
                            color: green,
                            fontSize: 10 * s,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 5 * s),
                        Text(
                          'Waspada hujan lebat',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14 * s,
                          ),
                        ),
                        SizedBox(height: 4 * s),
                        Text(
                          'Prakiraan hujan pukul 14.00–17.00 di Gunung Gede.',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 11 * s,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 18 * s),

            // MULAI TRACKING
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LocationPage(),
                  ),
                );
              },
              style: large
                  ? ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        vertical: 14 * s,
                        horizontal: 24 * s,
                      ),
                      iconSize: 24 * b,
                    )
                  : null,
              icon: const Icon(Icons.route),
              label: Text(
                'Mulai Tracking',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14 * s,
                ),
              ),
            ),
          ],
        ),
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: green,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        iconSize: 24 * b,
        selectedFontSize: 14 * (large ? b * 0.7 : 1.0),
        unselectedFontSize: 12 * (large ? b * 0.7 : 1.0),
        onTap: (index) {
          navigateTo(context, index);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            label: 'Jelajah',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Riwayat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

// WIDGET INFORMASI SESI
class _SessionInfo extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _SessionInfo({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final double s = homeScale(context);
    final double b = homeButtonScale(context);

    return Row(
      children: [
        Icon(
          icon,
          color: const Color(0xFF195C27),
          size: 18 * b,
        ),
        SizedBox(width: 5 * s),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 11 * s,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 10 * s,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
