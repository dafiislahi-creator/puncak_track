
import 'package:flutter/material.dart';
import '../database/hive_database.dart';
import 'jelajah_page.dart';
import 'profile_page.dart';
import 'statistik_page.dart';

const Color historyGreen = Color(0xFF195C27);
const Color historyLightGreen = Color(0xFFEAF5EC);
const Color historyBackground = Color(0xFFF8F8F2);
const Color historyText = Color(0xFF183020);
const Color historyGrey = Color(0xFF89928C);

// SKALA UKURAN UI
double historyScale(BuildContext context) {
  final double width = MediaQuery.of(context).size.width;

  if (width >= 1000) return 1.6;
  if (width >= 600) return 1.4;
  return 1.0;
}

// SKALA KHUSUS TOMBOL DAN IKON
double historyButtonScale(BuildContext context) {
  final double width = MediaQuery.of(context).size.width;

  if (width >= 1000) return 2.1;
  if (width >= 600) return 1.8;
  return 1.0;
}

// MODEL DATA RIWAYAT
class TrekData {
  final String mountain;
  final String route;
  final String date;
  final String distance;
  final String duration;
  final String elevation;
  final String status;
  final String? savedAt;

  const TrekData({
    required this.mountain,
    required this.route,
    required this.date,
    required this.distance,
    required this.duration,
    required this.elevation,
    required this.status,
    this.savedAt,
  });

  factory TrekData.fromMap(Map<String, dynamic> data) {
    return TrekData(
      mountain: data['mountain']?.toString() ?? '',
      route: data['route']?.toString() ?? '',
      date: data['date']?.toString() ?? '',
      distance: data['distance']?.toString() ?? '',
      duration: data['duration']?.toString() ?? '',
      elevation: data['elevation']?.toString() ?? '',
      status: data['status']?.toString() ?? 'Selesai',
      savedAt: data['savedAt']?.toString(),
    );
  }
}

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  int selectedIndex = 2;
  String selectedFilter = 'Semua waktu';

  List<TrekData> historyData = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  // MEMBACA DATA RIWAYAT DARI HIVE
  Future<void> loadHistory() async {
    try {
      final savedData = HiveDatabase.ambilRiwayat();

      final loadedHistory = savedData
          .map((item) => TrekData.fromMap(item))
          .toList()
          .reversed
          .toList();

      if (!mounted) return;

      setState(() {
        historyData = loadedHistory;
        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = 'Gagal membaca riwayat: $e';
      });
    }
  }

  // FILTER RIWAYAT
  List<TrekData> get filteredHistory {
    if (selectedFilter == '2025') {
      return historyData
          .where((item) => item.date.contains('2025'))
          .toList();
    }

    if (selectedFilter == '30 hari') {
      final batasTanggal =
          DateTime.now().subtract(const Duration(days: 30));

      return historyData.where((item) {
        if (item.savedAt == null) return false;

        final tanggalSimpan = DateTime.tryParse(item.savedAt!);

        if (tanggalSimpan == null) return false;

        return tanggalSimpan.isAfter(batasTanggal) ||
            tanggalSimpan.isAtSameMomentAs(batasTanggal);
      }).toList();
    }

    return historyData;
  }

  // MEMBUKA HALAMAN STATISTIK
  void openStatistics() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const StatistikPage(),
      ),
    );
  }

  // NAVIGASI BOTTOM BAR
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
    } else if (index == 3) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const ProfilePage(),
        ),
      );
    }
  }

  // ITEM BOTTOM NAVIGATION
  Widget bottomItem(IconData icon, String label, int index) {
    final bool active = selectedIndex == index;
    final double s = historyScale(context);
    final double b = historyButtonScale(context);
    final bool large = b > 1;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            selectedIndex = index;
          });

          if (index != 2) {
            navigateTo(index);
          } else {
            loadHistory();
          }
        },
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 9 * s),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: large
                    ? EdgeInsets.symmetric(
                        horizontal: 18 * s,
                        vertical: 5 * s,
                      )
                    : EdgeInsets.zero,
                decoration: large && active
                    ? BoxDecoration(
                        color: historyLightGreen,
                        borderRadius: BorderRadius.circular(20 * s),
                      )
                    : null,
                child: Icon(
                  icon,
                  size: 23 * b,
                  color: active ? historyGreen : historyGrey,
                ),
              ),
              SizedBox(height: 4 * s),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11 * (large ? b * 0.9 : s),
                  color: active ? historyGreen : historyGrey,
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

  // TOMBOL FILTER
  Widget filterButton(String label) {
    final bool active = selectedFilter == label;
    final double s = historyButtonScale(context);

    return InkWell(
      onTap: () {
        setState(() {
          selectedFilter = label;
        });
      },
      borderRadius: BorderRadius.circular(20 * s),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 16 * s,
          vertical: 9 * s,
        ),
        decoration: BoxDecoration(
          color: active ? historyGreen : Colors.white,
          borderRadius: BorderRadius.circular(20 * s),
          border: Border.all(
            color: active ? historyGreen : const Color(0xFFE3E5DC),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12 * s,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : historyGrey,
          ),
        ),
      ),
    );
  }

  // TAMPILAN KETIKA BELUM ADA DATA
  Widget emptyHistory(double s) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        vertical: 35 * s,
        horizontal: 20 * s,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16 * s),
      ),
      child: Column(
        children: [
          Icon(
            Icons.history,
            color: historyGrey,
            size: 40 * s,
          ),
          SizedBox(height: 12 * s),
          Text(
            'Belum ada riwayat pendakian',
            style: TextStyle(
              fontSize: 14 * s,
              fontWeight: FontWeight.w600,
              color: historyText,
            ),
          ),
          SizedBox(height: 5 * s),
          Text(
            'Aktivitas pendakian akan muncul di sini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12 * s,
              color: historyGrey,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final records = filteredHistory;
    final double s = historyScale(context);
    final double b = historyButtonScale(context);

    return Scaffold(
      backgroundColor: historyBackground,
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 16 * s,
                vertical: 12 * s,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.landscape_outlined,
                    color: historyGreen,
                    size: 31 * b,
                  ),
                  SizedBox(width: 10 * s),
                  Expanded(
                    child: Text(
                      'Riwayat Pendakian',
                      style: TextStyle(
                        fontSize: 20 * s,
                        fontWeight: FontWeight.bold,
                        color: historyText,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: openStatistics,
                    tooltip: 'Statistik Pendakian',
                    iconSize: 28 * b,
                    style: b > 1
                        ? IconButton.styleFrom(
                            backgroundColor: historyLightGreen,
                            padding: EdgeInsets.all(10 * s),
                          )
                        : null,
                    icon: const Icon(
                      Icons.bar_chart_rounded,
                      color: historyGreen,
                    ),
                  ),
                ],
              ),
            ),

            const Divider(
              height: 1,
              color: Color(0xFFE3E5DC),
            ),

            // CONTENT
            Expanded(
              child: RefreshIndicator(
                onRefresh: loadHistory,
                color: historyGreen,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.all(16 * s),
                  child: SizedBox(
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // FILTER
                        Text(
                          'Filter Riwayat',
                          style: TextStyle(
                            fontSize: 15 * s,
                            fontWeight: FontWeight.bold,
                            color: historyText,
                          ),
                        ),
                        SizedBox(height: 12 * s),

                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              filterButton('Semua waktu'),
                              SizedBox(width: 8 * s),
                              filterButton('30 hari'),
                              SizedBox(width: 8 * s),
                              filterButton('2025'),
                            ],
                          ),
                        ),

                        SizedBox(height: 22 * s),

                        // JUDUL AKTIVITAS
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Aktivitas Pendakian',
                              style: TextStyle(
                                fontSize: 17 * s,
                                fontWeight: FontWeight.bold,
                                color: historyText,
                              ),
                            ),
                            Text(
                              '${records.length} aktivitas',
                              style: TextStyle(
                                fontSize: 12 * s,
                                color: historyGrey,
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 12 * s),

                        // DAFTAR RIWAYAT
                        if (isLoading)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(30),
                              child: CircularProgressIndicator(
                                color: historyGreen,
                              ),
                            ),
                          )
                        else if (errorMessage != null)
                          Center(
                            child: Padding(
                              padding: EdgeInsets.all(20 * s),
                              child: Text(
                                errorMessage!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 12 * s,
                                ),
                              ),
                            ),
                          )
                        else if (records.isEmpty)
                          emptyHistory(s)
                        else
                          ...records.map(
                            (item) => Padding(
                              padding: EdgeInsets.only(bottom: 13 * s),
                              child: HistoryCard(data: item),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(
              color: Color(0xFFE8EDE8),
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

// KARTU RIWAYAT PENDAKIAN
class HistoryCard extends StatelessWidget {
  final TrekData data;

  const HistoryCard({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final double s = historyScale(context);
    final double b = historyButtonScale(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(15 * s),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16 * s),
        border: Border.all(
          color: const Color(0xFFE3E5DC),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // NAMA GUNUNG DAN STATUS
          Row(
            children: [
              Container(
                width: 43 * b,
                height: 43 * b,
                decoration: BoxDecoration(
                  color: historyLightGreen,
                  borderRadius: BorderRadius.circular(12 * s),
                ),
                child: Icon(
                  Icons.terrain,
                  color: historyGreen,
                  size: 25 * b,
                ),
              ),
              SizedBox(width: 12 * s),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.mountain,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15 * s,
                        fontWeight: FontWeight.bold,
                        color: historyText,
                      ),
                    ),
                    SizedBox(height: 4 * s),
                    Text(
                      data.route,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12 * s,
                        color: historyGrey,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8 * s),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10 * s,
                  vertical: 6 * s,
                ),
                decoration: BoxDecoration(
                  color: historyLightGreen,
                  borderRadius: BorderRadius.circular(20 * s),
                ),
                child: Text(
                  data.status,
                  style: TextStyle(
                    color: historyGreen,
                    fontSize: 10 * s,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 14 * s),
          const Divider(
            height: 1,
            color: Color(0xFFE8EDE8),
          ),
          SizedBox(height: 12 * s),

          // TANGGAL
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 15 * b,
                color: historyGrey,
              ),
              SizedBox(width: 7 * s),
              Text(
                data.date,
                style: TextStyle(
                  fontSize: 12 * s,
                  color: historyGrey,
                ),
              ),
            ],
          ),

          SizedBox(height: 14 * s),

          // DETAIL AKTIVITAS
          Row(
            children: [
              _HistoryInfo(
                icon: Icons.route_outlined,
                label: 'Jarak',
                value: data.distance,
              ),
              _HistoryInfo(
                icon: Icons.access_time,
                label: 'Durasi',
                value: data.duration,
              ),
              _HistoryInfo(
                icon: Icons.trending_up,
                label: 'Elevasi',
                value: data.elevation,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// INFORMASI KECIL DI KARTU
class _HistoryInfo extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _HistoryInfo({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final double s = historyScale(context);
    final double b = historyButtonScale(context);

    return Expanded(
      child: Row(
        children: [
          Icon(
            icon,
            size: 17 * b,
            color: historyGreen,
          ),
          SizedBox(width: 6 * s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10 * s,
                    color: historyGrey,
                  ),
                ),
                SizedBox(height: 3 * s),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11 * s,
                    fontWeight: FontWeight.bold,
                    color: historyText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
