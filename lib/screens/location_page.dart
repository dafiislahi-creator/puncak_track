import 'package:flutter/material.dart';
import 'tracking_page.dart';

// SKALA UKURAN UI
// HP = 1.0 (tampilan asli), tablet = 1.4, laptop/layar besar = 1.6.
// Ubah angka di bawah ini jika ingin lebih besar atau lebih kecil.
double locationScale(BuildContext context) {
  final double width = MediaQuery.of(context).size.width;

  if (width >= 1000) return 1.6;
  if (width >= 600) return 1.4;
  return 1.0;
}

// SKALA KHUSUS TOMBOL DAN IKON
// Dibuat lebih besar dari skala umum agar lebih terlihat di tablet/laptop.
// HP = 1.0 (tampilan asli), tablet = 1.8, laptop/layar besar = 2.1.
double locationButtonScale(BuildContext context) {
  final double width = MediaQuery.of(context).size.width;

  if (width >= 1000) return 2.1;
  if (width >= 600) return 1.8;
  return 1.0;
}

class LocationPage extends StatelessWidget {
  const LocationPage({super.key});

  static const green = Color(0xFF195C27);

  Widget permissionInfo(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
  ) {
    final double s = locationScale(context);
    final double b = locationButtonScale(context);

    return Padding(
      padding: EdgeInsets.only(bottom: 19 * s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                    fontWeight: FontWeight.bold,
                    fontSize: 13 * s,
                  ),
                ),
                SizedBox(height: 4 * s),
                Text(
                  subtitle,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final double s = locationScale(context);
    final double b = locationButtonScale(context);
    final bool large = b > 1;

    // Skala tombol "Izinkan"/"Tolak": lebih besar dari skala umum,
    // tapi tidak sebesar ikon.
    final double bs = large ? b * 0.85 : 1.0;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: kToolbarHeight * s,
        leadingWidth: 56 * s,
        title: Text(
          'Izin lokasi',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20 * s,
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            size: 24 * b,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(22 * s),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Scroll + IntrinsicHeight menjaga agar tidak overflow di layar
            // pendek (mis. landscape), tetapi Spacer tetap bekerja.
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                  minWidth: constraints.maxWidth,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      SizedBox(height: 28 * s),

                      Container(
                        width: 145 * s,
                        height: 145 * s,
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCEEDC),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFBDE5C2),
                            width: 2 * s,
                          ),
                        ),
                        child: Icon(
                          Icons.my_location,
                          color: green,
                          size: 65 * b,
                        ),
                      ),

                      SizedBox(height: 27 * s),

                      Text(
                        'Izinkan akses lokasimu',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22 * s,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      SizedBox(height: 8 * s),

                      Text(
                        'Agar jejak pendakian tetap terekam meski aplikasi berada di latar belakang atau tanpa internet.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.blueGrey,
                          fontSize: 12 * s,
                          height: 1.5,
                        ),
                      ),

                      SizedBox(height: 30 * s),

                      permissionInfo(
                        context,
                        Icons.route,
                        'Rekam jalur secara akurat',
                        'Lokasi tetap dicatat saat layar terkunci.',
                      ),

                      permissionInfo(
                        context,
                        Icons.cloud_outlined,
                        'Bekerja tanpa internet',
                        'Data disimpan lokal lalu disinkronkan.',
                      ),

                      permissionInfo(
                        context,
                        Icons.shield_outlined,
                        'Mendukung fitur keselamatan',
                        'Menyimpan koordinat terakhir untuk SOS.',
                      ),

                      const Spacer(),

                      Container(
                        padding: EdgeInsets.all(12 * s),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEDF7ED),
                          borderRadius: BorderRadius.circular(12 * s),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              color: green,
                              size: 24 * b,
                            ),
                            SizedBox(width: 9 * s),
                            Expanded(
                              child: Text(
                                'Lokasimu hanya digunakan sesuai izin dan kebijakan privasi.',
                                style: TextStyle(
                                  fontSize: 10 * s,
                                  color: green,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 18 * s),

                      ElevatedButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const TrackingPage(),
                            ),
                          );
                        },
                        // Di tablet/laptop tombol dibuat lebih besar.
                        style: large
                            ? ElevatedButton.styleFrom(
                                padding: EdgeInsets.symmetric(
                                  vertical: 14 * s,
                                  horizontal: 40 * s,
                                ),
                              )
                            : null,
                        child: Text(
                          'Izinkan',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14 * bs,
                          ),
                        ),
                      ),

                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: large
                            ? TextButton.styleFrom(
                                padding: EdgeInsets.symmetric(
                                  vertical: 12 * s,
                                  horizontal: 32 * s,
                                ),
                              )
                            : null,
                        child: Text(
                          'Tolak',
                          style: TextStyle(
                            color: green,
                            fontWeight: FontWeight.bold,
                            fontSize: 14 * bs,
                          ),
                        ),
                      ),

                      SizedBox(height: 8 * s),
                    ],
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