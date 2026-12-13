
import 'package:flutter/material.dart';
import '../services/mountain_service.dart';

const Color primaryGreen = Color(0xFF195C27);
const Color pageBackground = Color(0xFFF7F8F2);

// SKALA UKURAN UI
double jelajahScale(BuildContext context) {
  final double width = MediaQuery.of(context).size.width;

  if (width >= 1000) return 1.6;
  if (width >= 600) return 1.4;
  return 1.0;
}

// SKALA KHUSUS TOMBOL DAN IKON
double jelajahButtonScale(BuildContext context) {
  final double width = MediaQuery.of(context).size.width;

  if (width >= 1000) return 2.1;
  if (width >= 600) return 1.8;
  return 1.0;
}

// MODEL DATA JALUR
class MountainRoute {
  final String name;
  final String distance;
  final String duration;
  final String difficulty;

  const MountainRoute({
    required this.name,
    required this.distance,
    required this.duration,
    required this.difficulty,
  });
}

// MODEL DATA GUNUNG
class MountainData {
  final String name;
  final String location;
  final String elevation;
  final String rating;
  final bool isOpen;
  final String weather;
  final String weatherUpdate;
  final List<MountainRoute> routes;
  final String image;

  const MountainData({
    required this.name,
    required this.location,
    required this.elevation,
    required this.rating,
    required this.isOpen,
    required this.weather,
    required this.weatherUpdate,
    required this.routes,
    required this.image,
  });
}

// HALAMAN JELAJAH
class JelajahPage extends StatefulWidget {
  const JelajahPage({super.key});

  @override
  State<JelajahPage> createState() => _JelajahPageState();
}

class _JelajahPageState extends State<JelajahPage> {
  final TextEditingController searchController =
      TextEditingController();

  String selectedFilter = 'Semua';

  // FILTER DATA GUNUNG
  List<MountainData> filteredMountains(
    List<MountainData> data,
  ) {
    return data.where((mountain) {
      final search = searchController.text.toLowerCase();

      final matchesSearch =
          mountain.name.toLowerCase().contains(search) ||
          mountain.location.toLowerCase().contains(search);

      final matchesFilter =
          selectedFilter == 'Semua' ||
          (selectedFilter == 'Buka' && mountain.isOpen) ||
          (selectedFilter == 'Jawa Barat' &&
              mountain.location.contains('Jawa Barat'));

      return matchesSearch && matchesFilter;
    }).toList();
  }

  // MENGUBAH DATA FIRESTORE MENJADI MODEL GUNUNG
  MountainData konversiDataGunung(
    Map<String, dynamic> data,
  ) {
    final List<dynamic> dataJalur =
        data['jalur'] is List ? data['jalur'] : [];

    final List<MountainRoute> routes = dataJalur.map((jalur) {
      final Map<String, dynamic> route =
          Map<String, dynamic>.from(jalur);

      return MountainRoute(
        name: route['nama']?.toString() ?? '',
        distance: route['jarak']?.toString() ?? '-',
        duration: route['durasi']?.toString() ?? '-',
        difficulty: route['kesulitan']?.toString() ?? '-',
      );
    }).toList();

    return MountainData(
      name: data['nama']?.toString() ?? 'Tanpa nama',
      location: data['lokasi']?.toString() ?? '-',
      elevation: data['ketinggian']?.toString() ?? '-',
      rating: data['rating']?.toString() ?? '-',
      isOpen: data['isOpen'] == true,
      weather: data['cuaca']?.toString() ??
          'Belum ada informasi cuaca.',
      weatherUpdate: data['updateCuaca']?.toString() ?? '-',
      routes: routes,
      image: data['image']?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double s = jelajahScale(context);
    final double b = jelajahButtonScale(context);

    return Scaffold(
      backgroundColor: pageBackground,
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Container(
              height: 65 * s,
              padding: EdgeInsets.symmetric(horizontal: 12 * s),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Color(0xFFE3E6DF),
                  ),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: Icon(
                      Icons.arrow_back_ios_new,
                      color: primaryGreen,
                      size: 21 * b,
                    ),
                  ),
                  SizedBox(width: 5 * s),
                  Expanded(
                    child: Text(
                      'Jelajah Gunung',
                      style: TextStyle(
                        fontSize: 19 * s,
                        fontWeight: FontWeight.bold,
                        color: primaryGreen,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Belum ada notifikasi baru.',
                          ),
                        ),
                      );
                    },
                    icon: Icon(
                      Icons.notifications_none,
                      color: primaryGreen,
                      size: 25 * b,
                    ),
                  ),
                ],
              ),
            ),

            // ISI HALAMAN
            Expanded(
              child: StreamBuilder(
                stream: MountainService.instance.pantauGunung(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: EdgeInsets.all(20 * s),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 45 * b,
                              color: Colors.red,
                            ),
                            SizedBox(height: 10 * s),
                            Text(
                              'Gagal mengambil data gunung.',
                              style: TextStyle(fontSize: 14 * s),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 5 * s),
                            Text(
                              '${snapshot.error}',
                              style: TextStyle(
                                fontSize: 11 * s,
                                color: Colors.black54,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: primaryGreen,
                      ),
                    );
                  }

                  final docs = snapshot.data?.docs ?? [];

                  final List<MountainData> dataGunung =
                      docs.map((doc) {
                    return konversiDataGunung(doc.data());
                  }).toList();

                  final mountains = filteredMountains(dataGunung);

                  return ListView(
                    padding: EdgeInsets.fromLTRB(
                      18 * s,
                      20 * s,
                      18 * s,
                      25 * s,
                    ),
                    children: [
                      Text(
                        'Temukan Pendakian Berikutnya',
                        style: TextStyle(
                          fontSize: 19 * s,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),

                      SizedBox(height: 7 * s),

                      Text(
                        'Cari gunung dan jalur pendakian favoritmu.',
                        style: TextStyle(
                          fontSize: 13 * s,
                          color: Colors.black54,
                        ),
                      ),

                      SizedBox(height: 20 * s),

                      // SEARCH BAR
                      Container(
                        height: 52 * s,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14 * s),
                          border: Border.all(
                            color: const Color(0xFFE0E5DF),
                          ),
                        ),
                        child: TextField(
                          controller: searchController,
                          onChanged: (_) => setState(() {}),
                          style: TextStyle(fontSize: 14 * s),
                          decoration: InputDecoration(
                            prefixIcon: Icon(
                              Icons.search,
                              color: primaryGreen,
                              size: 23 * b,
                            ),
                            hintText: 'Cari nama gunung atau kota',
                            hintStyle: TextStyle(
                              fontSize: 13 * s,
                              color: Colors.black38,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              vertical: 15 * s,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 17 * s),

                      // FILTER
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            filterButton('Semua'),
                            filterButton('Buka'),
                            filterButton('Jawa Barat'),
                          ],
                        ),
                      ),

                      SizedBox(height: 25 * s),

                      // JUMLAH GUNUNG
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${mountains.length} Gunung Ditemukan',
                              style: TextStyle(
                                fontSize: 16 * s,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedFilter = 'Semua';
                                searchController.clear();
                              });
                            },
                            child: Text(
                              'Reset',
                              style: TextStyle(
                                fontSize: 13 * s,
                                color: primaryGreen,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 14 * s),

                      // DAFTAR GUNUNG
                      if (mountains.isEmpty)
                        Padding(
                          padding: EdgeInsets.only(top: 45 * s),
                          child: Column(
                            children: [
                              Icon(
                                Icons.search_off,
                                size: 50 * b,
                                color: Colors.black38,
                              ),
                              SizedBox(height: 12 * s),
                              Text(
                                dataGunung.isEmpty
                                    ? 'Belum ada data gunung.'
                                    : 'Gunung tidak ditemukan',
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontSize: 14 * s,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ...mountains.map(
                          (mountain) => mountainCard(mountain),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // FILTER BUTTON
  Widget filterButton(String label) {
    final isSelected = selectedFilter == label;
    final double s = jelajahScale(context);
    final double b = jelajahButtonScale(context);
    final double fb = b > 1 ? b * 0.85 : 1.0;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedFilter = label;
        });
      },
      child: Container(
        margin: EdgeInsets.only(right: 9 * s),
        padding: EdgeInsets.symmetric(
          horizontal: 17 * fb,
          vertical: 11 * fb,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFDCEFE0)
              : const Color(0xFFEEF0EC),
          borderRadius: BorderRadius.circular(22 * fb),
        ),
        child: Row(
          children: [
            if (isSelected) ...[
              Icon(
                Icons.check,
                size: 14 * b,
                color: primaryGreen,
              ),
              SizedBox(width: 5 * s),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12 * fb,
                fontWeight: FontWeight.bold,
                color: isSelected ? primaryGreen : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // WIDGET FOTO GUNUNG
  Widget fotoGunung({
    required String image,
    required double width,
    required double height,
    required double radius,
    required double iconSize,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: width,
        height: height,
        child: image.trim().isNotEmpty
            ? Image.asset(
                image,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: const Color(0xFFDCE9D8),
                    child: Icon(
                      Icons.broken_image_rounded,
                      size: iconSize,
                      color: primaryGreen,
                    ),
                  );
                },
              )
            : Container(
                color: const Color(0xFFDCE9D8),
                child: Icon(
                  Icons.landscape_outlined,
                  size: iconSize,
                  color: primaryGreen,
                ),
              ),
      ),
    );
  }

  // KARTU GUNUNG
  Widget mountainCard(MountainData mountain) {
    final double s = jelajahScale(context);
    final double b = jelajahButtonScale(context);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                DetailGunungPage(mountain: mountain),
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 14 * s),
        padding: EdgeInsets.all(12 * s),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16 * s),
          border: Border.all(
            color: const Color(0xFFE0E5DF),
          ),
        ),
        child: Row(
          children: [
            // FOTO GUNUNG
            fotoGunung(
              image: mountain.image,
              width: 85 * s,
              height: 85 * s,
              radius: 13 * s,
              iconSize: 42 * b,
            ),

            SizedBox(width: 13 * s),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mountain.name,
                    style: TextStyle(
                      fontSize: 14 * s,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 7 * s),

                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 15 * b,
                        color: Colors.blueGrey,
                      ),
                      SizedBox(width: 4 * s),
                      Expanded(
                        child: Text(
                          mountain.location,
                          style: TextStyle(
                            fontSize: 12 * s,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 7 * s),

                  Row(
                    children: [
                      Icon(
                        Icons.landscape_outlined,
                        size: 15 * b,
                        color: Colors.blueGrey,
                      ),
                      SizedBox(width: 5 * s),
                      Text(
                        mountain.elevation,
                        style: TextStyle(
                          fontSize: 12 * s,
                          color: Colors.blueGrey,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 7 * s),

                  Row(
                    children: [
                      Icon(
                        Icons.star,
                        size: 14 * b,
                        color: Colors.orange,
                      ),
                      SizedBox(width: 4 * s),
                      Text(
                        mountain.rating,
                        style: TextStyle(
                          fontSize: 12 * s,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(width: 7 * s),

            Container(
              padding: EdgeInsets.symmetric(
                horizontal: 10 * s,
                vertical: 7 * s,
              ),
              decoration: BoxDecoration(
                color: mountain.isOpen
                    ? const Color(0xFFDCEFE0)
                    : const Color(0xFFEEF0EC),
                borderRadius: BorderRadius.circular(20 * s),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (mountain.isOpen)
                    Icon(
                      Icons.check,
                      color: primaryGreen,
                      size: 12 * b,
                    ),
                  if (mountain.isOpen)
                    SizedBox(width: 3 * s),
                  Text(
                    mountain.isOpen ? 'Buka' : 'Tutup',
                    style: TextStyle(
                      fontSize: 11 * s,
                      fontWeight: FontWeight.bold,
                      color: mountain.isOpen
                          ? primaryGreen
                          : Colors.black54,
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
}

// HALAMAN DETAIL GUNUNG
class DetailGunungPage extends StatelessWidget {
  final MountainData mountain;

  const DetailGunungPage({
    super.key,
    required this.mountain,
  });

  Color _warnaCuaca(String cuaca) {
    final kondisi = cuaca.toLowerCase();

    if (kondisi.contains('hujan')) {
      return Colors.orange;
    } else if (kondisi.contains('cerah')) {
      return Colors.amber;
    } else if (kondisi.contains('berawan') ||
        kondisi.contains('mendung') ||
        kondisi.contains('kabut')) {
      return Colors.blueGrey;
    }

    return primaryGreen;
  }

  IconData _ikonCuaca(String cuaca) {
    final kondisi = cuaca.toLowerCase();

    if (kondisi.contains('hujan')) {
      return Icons.umbrella_rounded;
    } else if (kondisi.contains('cerah')) {
      return Icons.wb_sunny_rounded;
    } else if (kondisi.contains('berawan') ||
        kondisi.contains('mendung') ||
        kondisi.contains('kabut')) {
      return Icons.cloud_rounded;
    }

    return Icons.info_outline_rounded;
  }

  Color _warnaKesulitan(String kesulitan) {
    final tingkat = kesulitan.toLowerCase();

    if (tingkat.contains('mudah')) {
      return Colors.green;
    } else if (tingkat.contains('sedang')) {
      return Colors.orange;
    } else if (tingkat.contains('sulit') ||
        tingkat.contains('berat')) {
      return Colors.red;
    }

    return Colors.blueGrey;
  }

  Widget _badgeKesulitan(String kesulitan) {
    final warna = _warnaKesulitan(kesulitan);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: warna.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        kesulitan.isEmpty ? 'Belum ditentukan' : kesulitan,
        style: TextStyle(
          color: warna,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _itemStatistik(
    IconData icon,
    String label,
    String value,
  ) {
    return Expanded(
      child: Column(
        children: [
          Icon(
            icon,
            color: primaryGreen,
            size: 25,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartuJalur(MountainRoute route) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  route.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _badgeKesulitan(route.difficulty),
            ],
          ),

          const SizedBox(height: 14),

          Wrap(
            spacing: 20,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.straighten_rounded,
                    size: 17,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    route.distance.isEmpty
                        ? 'Jarak belum tersedia'
                        : route.distance,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.schedule_rounded,
                    size: 17,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    route.duration.isEmpty
                        ? 'Durasi belum tersedia'
                        : route.duration,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final warnaCuaca = _warnaCuaca(mountain.weather);
    final ikonCuaca = _ikonCuaca(mountain.weather);

    final informasiCuaca = mountain.weather.trim().isEmpty
        ? 'Belum ada informasi cuaca.'
        : mountain.weather;

    final pembaruanCuaca = mountain.weatherUpdate.trim().isEmpty
        ? 'Waktu pembaruan belum tersedia.'
        : mountain.weatherUpdate;

    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        title: const Text(
          'Detail Gunung',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // FOTO UTAMA GUNUNG
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                height: 190,
                width: double.infinity,
                child: mountain.image.trim().isNotEmpty
                    ? Image.asset(
                        mountain.image,
                        width: double.infinity,
                        height: 190,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: const Color(0xFFDCE9D8),
                            child: const Center(
                              child: Icon(
                                Icons.broken_image_rounded,
                                size: 60,
                                color: primaryGreen,
                              ),
                            ),
                          );
                        },
                      )
                    : Container(
                        color: const Color(0xFFDCE9D8),
                        child: const Center(
                          child: Icon(
                            Icons.landscape_rounded,
                            size: 70,
                            color: primaryGreen,
                          ),
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 20),

            // INFORMASI UTAMA GUNUNG
            Text(
              mountain.name,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  color: Colors.grey,
                  size: 18,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    mountain.location,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: mountain.isOpen
                    ? Colors.green.withOpacity(0.12)
                    : Colors.red.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                mountain.isOpen ? 'Buka' : 'Ditutup',
                style: TextStyle(
                  color: mountain.isOpen
                      ? Colors.green
                      : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 24),

            // STATISTIK GUNUNG
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  _itemStatistik(
                    Icons.terrain_rounded,
                    'Ketinggian',
                    mountain.elevation,
                  ),
                  _itemStatistik(
                    Icons.route_rounded,
                    'Jumlah Jalur',
                    '${mountain.routes.length} Jalur',
                  ),
                  _itemStatistik(
                    Icons.star_rounded,
                    'Rating',
                    mountain.rating,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // INFORMASI CUACA
            const Text(
              'Informasi Cuaca',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: warnaCuaca.withOpacity(0.10),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: warnaCuaca.withOpacity(0.25),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    ikonCuaca,
                    color: warnaCuaca,
                    size: 32,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          informasiCuaca,
                          style: TextStyle(
                            color: warnaCuaca,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          pembaruanCuaca,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // DAFTAR JALUR PENDAKIAN
            const Text(
              'Pilihan Jalur Pendakian',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            if (mountain.routes.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  'Belum ada informasi jalur pendakian.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              )
            else
              ...mountain.routes.map(
                (route) => _kartuJalur(route),
              ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
