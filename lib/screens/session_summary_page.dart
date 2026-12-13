
import 'package:flutter/material.dart';
import '../database/hive_database.dart';
import 'history_page.dart';

// SKALA UKURAN UI
double summaryScale(BuildContext context) {
  final double width = MediaQuery.of(context).size.width;

  if (width >= 1000) return 1.6;
  if (width >= 600) return 1.4;
  return 1.0;
}

// SKALA KHUSUS TOMBOL DAN IKON
double summaryButtonScale(BuildContext context) {
  final double width = MediaQuery.of(context).size.width;

  if (width >= 1000) return 2.1;
  if (width >= 600) return 1.8;
  return 1.0;
}

class SessionSummaryPage extends StatefulWidget {
  final int totalCheckpoint;

  const SessionSummaryPage({
    super.key,
    required this.totalCheckpoint,
  });

  @override
  State<SessionSummaryPage> createState() => _SessionSummaryPageState();
}

class _SessionSummaryPageState extends State<SessionSummaryPage> {
  static const green = Color(0xFF195C27);

  bool isSaving = false;
  bool isSaved = false;

  // Format tanggal pendakian
  String getTanggal() {
    final now = DateTime.now();

    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];

    return '${now.day.toString().padLeft(2, '0')} '
        '${bulan[now.month - 1]} ${now.year}';
  }

  // Menyimpan data pendakian ke Hive
  Future<void> simpanRiwayat() async {
    if (isSaving || isSaved) return;

    setState(() {
      isSaving = true;
    });

    try {
      await HiveDatabase.simpanRiwayat({
        'mountain': 'Gunung Gede',
        'route': 'Jalur Cibodas',
        'date': getTanggal(),
        'distance': '8,4 km',
        'duration': '5 j 20 m',
        'elevation': '+1.120 m',
        'status': 'Selesai',
        'checkpoint': widget.totalCheckpoint,
        'savedAt': DateTime.now().toIso8601String(),
      });

      if (!mounted) return;

      setState(() {
        isSaved = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Riwayat pendakian berhasil disimpan ke Hive!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan riwayat: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  Widget info(
    BuildContext context,
    IconData icon,
    String value,
    String label,
  ) {
    final double s = summaryScale(context);
    final double b = summaryButtonScale(context);

    return Container(
      padding: EdgeInsets.all(12 * s),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14 * s),
        border: Border.all(color: const Color(0xFFE0E5DE)),
      ),
      child: Row(
        children: [
          Icon(icon, color: green, size: 22 * b),
          SizedBox(width: 9 * s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14 * s,
                  ),
                ),
                Text(
                  label,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final double s = summaryScale(context);
    final double b = summaryButtonScale(context);
    final bool large = b > 1;

    final double bs = large ? b * 0.85 : 1.0;

    final double titleSize =
        (Theme.of(context).textTheme.titleLarge?.fontSize ?? 20) * s;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: kToolbarHeight * s,
        title: Text(
          'Ringkasan sesi',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: titleSize,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),

      body: ListView(
        padding: EdgeInsets.all(17 * s),
        children: [
          Icon(
            Icons.check_circle,
            color: const Color(0xFFDCEEDC),
            size: 54 * b,
          ),

          SizedBox(height: 5 * s),

          Text(
            'Pendakian selesai!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 23 * s,
              fontWeight: FontWeight.w500,
            ),
          ),

          SizedBox(height: 5 * s),

          Text(
            'Gunung Gede • Jalur Cibodas',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12 * s,
              color: Colors.blueGrey,
            ),
          ),

          SizedBox(height: 12 * s),

          Center(
            child: Chip(
              backgroundColor: const Color(0xFFDCEEDC),
              padding: large
                  ? EdgeInsets.symmetric(
                      horizontal: 8 * s,
                      vertical: 4 * s,
                    )
                  : null,
              label: Text(
                '✓ COMPLETED',
                style: TextStyle(
                  color: green,
                  fontSize: 10 * s,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          SizedBox(height: 12 * s),

          Container(
            height: 160 * s,
            decoration: BoxDecoration(
              color: const Color(0xFFE5EBDD),
              borderRadius: BorderRadius.circular(17 * s),
            ),
            child: CustomPaint(
              painter: SummaryMapPainter(scale: s),
              child: const SizedBox.expand(),
            ),
          ),

          SizedBox(height: 14 * s),

          GridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10 * s,
              mainAxisSpacing: 10 * s,
              childAspectRatio: 2.1,
              mainAxisExtent: large ? 78 * s : null,
            ),
            children: [
              info(context, Icons.route, '8,4 km', 'Total jarak'),
              info(context, Icons.access_time, '5 j 20 m', 'Durasi'),
              info(context, Icons.landscape, '+1.120 m', 'Elevasi naik'),
              info(
                context,
                Icons.location_on_outlined,
                '${widget.totalCheckpoint} / 5',
                'Checkpoint',
              ),
            ],
          ),

          SizedBox(height: 12 * s),

          Container(
            padding: EdgeInsets.all(13 * s),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13 * s),
              border: Border.all(color: const Color(0xFFE0E5DE)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.cloud_outlined,
                  color: green,
                  size: 24 * b,
                ),
                SizedBox(width: 10 * s),
                Expanded(
                  child: Text(
                    'Data disimpan secara lokal menggunakan Hive dan dapat disinkronkan saat koneksi tersedia.',
                    style: TextStyle(fontSize: 10 * s),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 13 * s),

          ElevatedButton.icon(
            onPressed: isSaving || isSaved ? null : simpanRiwayat,
            icon: Icon(
              isSaved
                  ? Icons.check_circle_outline
                  : Icons.cloud_upload_outlined,
              size: large ? 18 * b : null,
            ),
            label: Text(
              isSaving
                  ? 'Menyimpan...'
                  : isSaved
                      ? 'Berhasil Disimpan'
                      : 'Simpan & Sinkronkan',
              style: TextStyle(fontSize: 14 * bs),
            ),
            style: large
                ? ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      vertical: 16 * s,
                      horizontal: 16 * s,
                    ),
                  )
                : null,
          ),

          SizedBox(height: 7 * s),

          OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Fitur bagikan belum tersedia.'),
                ),
              );
            },
            icon: Icon(
              Icons.share,
              size: large ? 18 * b : null,
            ),
            label: Text(
              'Bagikan',
              style: TextStyle(fontSize: 14 * bs),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: green,
              side: const BorderSide(color: green),
              minimumSize: Size(double.infinity, 48 * bs),
            ),
          ),

          SizedBox(height: 7 * s),

          TextButton(
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => const HistoryPage(),
                ),
                (route) => route.isFirst,
              );
            },
            style: large
                ? TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      vertical: 14 * s,
                      horizontal: 16 * s,
                    ),
                  )
                : null,
            child: Text(
              'Lihat Riwayat',
              style: TextStyle(
                color: green,
                fontWeight: FontWeight.bold,
                fontSize: 14 * bs,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SummaryMapPainter extends CustomPainter {
  final double scale;

  SummaryMapPainter({this.scale = 1.0});

  @override
  void paint(Canvas canvas, Size size) {
    final terrain = Paint()
      ..color = const Color(0xFFB8C9AD)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1 * scale;

    for (int i = 0; i < 4; i++) {
      final path = Path();
      path.moveTo(0, size.height * (0.2 + i * 0.2));
      path.quadraticBezierTo(
        size.width / 2,
        size.height * (0.05 + i * 0.2),
        size.width,
        size.height * (0.2 + i * 0.2),
      );
      canvas.drawPath(path, terrain);
    }

    final route = Path()
      ..moveTo(size.width * 0.15, size.height * 0.8)
      ..cubicTo(
        size.width * 0.25,
        size.height * 0.25,
        size.width * 0.55,
        size.height * 0.75,
        size.width * 0.85,
        size.height * 0.15,
      );

    canvas.drawPath(
      route,
      Paint()
        ..color = Colors.deepOrange
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * scale
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.15),
      5 * scale,
      Paint()..color = const Color(0xFF195C27),
    );
  }

  @override
  bool shouldRepaint(covariant SummaryMapPainter oldDelegate) =>
      oldDelegate.scale != scale;
}
