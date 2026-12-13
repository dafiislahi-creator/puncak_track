
import 'package:flutter/material.dart';

import 'checkpoint_page.dart';
import 'sos_page.dart';
import 'session_summary_page.dart';
import 'trail_report_page.dart';

import '../services/monitoring_service.dart';

class TrackingPage extends StatefulWidget {
  const TrackingPage({super.key});

  @override
  State<TrackingPage> createState() => _TrackingPageState();
}

class _TrackingPageState extends State<TrackingPage> {
  bool aktif = true;
  bool offline = false;
  bool sedangMemuat = true;

  int checkpoint = 2;

  static const green = Color(0xFF195C27);

  final MonitoringService service = MonitoringService.instance;

  @override
  void initState() {
    super.initState();
    persiapkanTracking();
  }

  // =========================
  // MEMULIHKAN ATAU MEMULAI SESI
  // =========================

  Future<void> persiapkanTracking() async {
    try {
      // Periksa apakah ada sesi pendakian sebelumnya.
      final berhasilDipulihkan = await service.pulihkanSesi();

      if (!mounted) return;

      if (berhasilDipulihkan) {
        // Gunakan data sesi sebelumnya.
        setState(() {
          checkpoint = service.checkpointSekarang;
          aktif = !service.sesiDijeda;
          sedangMemuat = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Sesi pendakian sebelumnya berhasil dipulihkan.',
            ),
          ),
        );
      } else {
        // Jika tidak ada sesi aktif, buat sesi baru.
        await service.mulaiTracking(
          checkpointAwal: 2,
          total: 5,
        );

        if (!mounted) return;

        setState(() {
          checkpoint = service.checkpointSekarang;
          aktif = true;
          sedangMemuat = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        sedangMemuat = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mempersiapkan tracking: $e'),
        ),
      );
    }
  }

  // =========================
  // MEMBUKA HALAMAN CHECKPOINT
  // =========================

  Future<void> bukaCheckpoint() async {
    final String? idSesi = service.sesiId;

    if (idSesi == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ID sesi pendakian tidak ditemukan.'),
        ),
      );
      return;
    }

    final hasil = await Navigator.push<int>(
      context,
      MaterialPageRoute(
        builder: (_) => CheckpointPage(
          checkpointAwal: checkpoint,
          sesiId: idSesi,
        ),
      ),
    );

    if (!mounted || hasil == null) return;

    await service.updateCheckpoint(hasil);

    if (!mounted) return;

    setState(() {
      checkpoint = hasil;
    });
  }

  // =========================
  // JEDA / LANJUT TRACKING
  // =========================

  Future<void> ubahTracking() async {
    final bool statusBaru = !aktif;

    setState(() {
      aktif = statusBaru;
    });

    try {
      await service.ubahStatusJeda(!statusBaru);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        aktif = !statusBaru;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengubah status tracking: $e'),
        ),
      );
    }
  }

  // =========================
  // MENGAKHIRI SESI
  // =========================

  Future<void> akhiriSesi() async {
    final bool? konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Akhiri Pendakian?'),
          content: const Text(
            'Apakah kamu yakin ingin mengakhiri sesi pendakian ini?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Akhiri'),
            ),
          ],
        );
      },
    );

    if (konfirmasi != true || !mounted) return;

    try {
      await service.akhiriTracking();

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => SessionSummaryPage(
            totalCheckpoint: checkpoint,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengakhiri sesi: $e'),
        ),
      );
    }
  }

  // =========================
  // BUILD
  // =========================

  @override
  Widget build(BuildContext context) {
    if (sedangMemuat) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: green,
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // HEADER STATUS SINKRONISASI
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 12,
              ),
              color: const Color(0xFF103F1B),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.cloud_outlined,
                        color: Colors.white,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Status sinkronisasi',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCEEDC),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      '✓ Tersinkron',
                      style: TextStyle(
                        color: green,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // AREA PETA TRACKING
            Expanded(
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    color: const Color(0xFFE5EBDD),
                    child: CustomPaint(
                      painter: TrackingMapPainter(),
                      child: const SizedBox.expand(),
                    ),
                  ),

                  // STATUS TRACKING
                  Positioned(
                    top: 14,
                    left: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.5),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.circle,
                            color: aktif
                                ? Colors.green
                                : Colors.orange,
                            size: 13,
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              aktif
                                  ? 'Tracking sedang berjalan'
                                  : 'Tracking dijeda',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            aktif ? '✓ AKTIF' : 'JEDA',
                            style: TextStyle(
                              color: aktif ? green : Colors.orange,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // SIMULASI MODE OFFLINE
                  Positioned(
                    top: 90,
                    right: 12,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        setState(() {
                          offline = !offline;
                        });

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              offline
                                  ? 'Simulasi mode offline aktif.'
                                  : 'Simulasi mode offline dinonaktifkan.',
                            ),
                          ),
                        );
                      },
                      icon: Icon(
                        offline ? Icons.cloud_off : Icons.cloud,
                        size: 17,
                      ),
                      label: Text(
                        offline
                            ? 'Mode Offline'
                            : 'Simulasikan Offline',
                        style: const TextStyle(fontSize: 10),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black87,
                      ),
                    ),
                  ),

                  // IKON LOKASI
                  Positioned(
                    bottom: 18,
                    left: 18,
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.my_location,
                        color: green,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // PANEL INFORMASI TRACKING
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(17, 8, 17, 15),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(25),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x16000000),
                    blurRadius: 12,
                    offset: Offset(0, -3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: SizedBox(
                      width: 45,
                      child: Divider(
                        thickness: 4,
                        color: Color(0xFFD0D5D0),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  const Text(
                    'JALUR CIBODAS',
                    style: TextStyle(
                      color: green,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),

                  const SizedBox(height: 4),

                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Sedang tracking',
                        style: TextStyle(fontSize: 17),
                      ),
                      Text(
                        '01:42:18',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const Divider(height: 25),

                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _TrackingInfo(
                        icon: Icons.route,
                        value: '3,8 km',
                        label: 'Jarak',
                      ),
                      _TrackingInfo(
                        icon: Icons.landscape_outlined,
                        value: '1.978 m',
                        label: 'Ketinggian',
                      ),
                      _TrackingInfo(
                        icon: Icons.my_location,
                        value: '± 6 m',
                        label: 'Akurasi GPS',
                      ),
                    ],
                  ),

                  const Divider(height: 22),

                  // TOMBOL JEDA DAN CHECKPOINT
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: ubahTracking,
                          icon: Icon(
                            aktif ? Icons.pause : Icons.play_arrow,
                            size: 17,
                          ),
                          label: Text(
                            aktif ? 'Jeda' : 'Lanjut',
                          ),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xFFFFF2D5),
                            foregroundColor: const Color(0xFF9C6900),
                            side: const BorderSide(
                              color: Color(0xFFFFD078),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 8),

                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: bukaCheckpoint,
                          icon: const Icon(
                            Icons.location_on_outlined,
                            size: 17,
                          ),
                          label: const Text(
                            'Tandai Checkpoint',
                            style: TextStyle(fontSize: 11),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: green,
                            side: const BorderSide(color: green),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // TOMBOL SOS DAN AKHIRI SESI
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SosPage(),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.sos,
                            size: 17,
                          ),
                          label: const Text('SOS'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                          ),
                        ),
                      ),

                      const SizedBox(width: 8),

                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: akhiriSesi,
                          icon: const Icon(
                            Icons.stop,
                            size: 17,
                          ),
                          label: const Text(
                            'Akhiri Sesi',
                            style: TextStyle(fontSize: 12),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFB82018),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // TOMBOL LAPORAN JALUR
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const TrailReportPage(),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.report_problem_outlined,
                        size: 17,
                      ),
                      label: const Text(
                        'Laporan Jalur',
                        style: TextStyle(fontSize: 12),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFB56A00),
                        side: const BorderSide(
                          color: Color(0xFFB56A00),
                        ),
                      ),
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

// =========================
// WIDGET INFORMASI TRACKING
// =========================

class _TrackingInfo extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _TrackingInfo({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          color: const Color(0xFF195C27),
          size: 19,
        ),
        const SizedBox(width: 5),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 9,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// =========================
// CUSTOM PAINTER PETA TRACKING
// =========================

class TrackingMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final terrain = Paint()
      ..color = const Color(0xFFB8C9AD)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (int i = 0; i < 6; i++) {
      final path = Path();

      path.moveTo(
        0,
        size.height * (0.15 + i * 0.15),
      );

      path.quadraticBezierTo(
        size.width * 0.45,
        size.height * (0.03 + i * 0.15),
        size.width,
        size.height * (0.15 + i * 0.15),
      );

      canvas.drawPath(path, terrain);
    }

    final route = Path()
      ..moveTo(
        size.width * 0.15,
        size.height * 0.85,
      )
      ..cubicTo(
        size.width * 0.13,
        size.height * 0.55,
        size.width * 0.40,
        size.height * 0.62,
        size.width * 0.50,
        size.height * 0.35,
      )
      ..cubicTo(
        size.width * 0.60,
        size.height * 0.10,
        size.width * 0.75,
        size.height * 0.28,
        size.width * 0.90,
        size.height * 0.10,
      );

    canvas.drawPath(
      route,
      Paint()
        ..color = const Color(0xFFEF7417)
        ..strokeWidth = 4
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(
      Offset(
        size.width * 0.15,
        size.height * 0.85,
      ),
      7,
      Paint()..color = const Color(0xFF195C27),
    );

    canvas.drawCircle(
      Offset(
        size.width * 0.15,
        size.height * 0.85,
      ),
      3,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(
    covariant CustomPainter oldDelegate,
  ) => false;
}
