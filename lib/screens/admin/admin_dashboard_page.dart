
import 'package:flutter/material.dart';

import '../../services/monitoring_service.dart';
import 'mountain_management_page.dart';

const Color green = Color(0xFF195C27);
const Color background = Color(0xFFF8F8F2);
const Color textColor = Color(0xFF183020);
const Color greyColor = Color(0xFF89928C);

// SKALA UKURAN UI
double adminScale(BuildContext context) {
  final double width = MediaQuery.of(context).size.width;

  if (width >= 1000) return 1.6;
  if (width >= 600) return 1.4;
  return 1.0;
}

// SKALA KHUSUS TOMBOL DAN IKON
double adminButtonScale(BuildContext context) {
  final double width = MediaQuery.of(context).size.width;

  if (width >= 1000) return 2.1;
  if (width >= 600) return 1.8;
  return 1.0;
}

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() =>
      _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  final MonitoringService monitoring = MonitoringService.instance;

  final TextEditingController searchController =
      TextEditingController();

  String filterStatus = 'Semua';
  String? laporanSedangDiproses;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // FORMAT WAKTU
  String formatWaktu(DateTime? waktu) {
    if (waktu == null) return '-';

    final jam = waktu.hour.toString().padLeft(2, '0');
    final menit = waktu.minute.toString().padLeft(2, '0');

    final tanggal = waktu.day.toString().padLeft(2, '0');
    final bulan = waktu.month.toString().padLeft(2, '0');

    return '$tanggal/$bulan/${waktu.year}, $jam:$menit';
  }

  // =====================================
  // NAVIGASI KE KELOLA DATA GUNUNG
  // =====================================

  void bukaKelolaGunung() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const MountainManagementPage(),
      ),
    );
  }

  // =====================================
  // UPDATE STATUS LAPORAN
  // =====================================

  Future<void> tandaiLaporanDitinjau(String id) async {
    if (laporanSedangDiproses != null) return;

    setState(() {
      laporanSedangDiproses = id;
    });

    try {
      await monitoring.tinjauLaporan(id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Laporan berhasil ditandai sebagai Ditinjau.'),
          backgroundColor: Color(0xFF287D36),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui laporan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          laporanSedangDiproses = null;
        });
      }
    }
  }

  // TOMBOL TANDAI DITINJAU
  Widget tinjauButton(VoidCallback onPressed) {
    final double s = adminScale(context);
    final bool large = adminButtonScale(context) > 1;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: green,
          foregroundColor: Colors.white,
          padding: large
              ? EdgeInsets.symmetric(
                  vertical: 14 * s,
                  horizontal: 24 * s,
                )
              : null,
          textStyle: large
              ? TextStyle(
                  fontSize: 14 * s,
                  fontWeight: FontWeight.w600,
                )
              : null,
        ),
        child: const Text('Tandai Ditinjau'),
      ),
    );
  }

  // =====================================
  // HAPUS LAPORAN
  // =====================================

  Future<void> hapusLaporanDenganKonfirmasi(String id) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Laporan?'),
        content: const Text(
          'Apakah Anda yakin ingin menghapus laporan ini? '
          'Data yang dihapus tidak dapat dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true) return;

    try {
      await monitoring.hapusLaporan(id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Laporan berhasil dihapus.'),
          backgroundColor: Color(0xFF287D36),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus laporan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // =====================================
  // TAMPILAN UTAMA DASHBOARD
  // =====================================

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: monitoring,
      builder: (context, child) {
        final double s = adminScale(context);
        final double b = adminButtonScale(context);
        final bool large = b > 1;

        return Scaffold(
          backgroundColor: background,
          appBar: AppBar(
            backgroundColor: background,
            elevation: 0,
            centerTitle: true,
            toolbarHeight: kToolbarHeight * s,
            leadingWidth: 56 * s,
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: Icon(
                Icons.arrow_back_ios_new,
                size: 19 * b,
                color: textColor,
              ),
            ),
            title: Text(
              'Dashboard Admin',
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
                fontSize: 17 * s,
              ),
            ),
          ),

          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                14 * s,
                15 * s,
                14 * s,
                25 * s,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // =================================
                  // BAGIAN PANTAU PENDAKI
                  // =================================

                  Text(
                    'Pemantauan jalur',
                    style: TextStyle(
                      fontSize: 11 * s,
                      color: greyColor,
                    ),
                  ),

                  SizedBox(height: 5 * s),

                  Text(
                    'Pantau pendaki',
                    style: TextStyle(
                      fontSize: 19 * s,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                    ),
                  ),

                  SizedBox(height: 5 * s),

                  Text(
                    'Pos mengikuti checkpoint yang ditandai pendaki dalam sesi ini, bukan GPS langsung.',
                    style: TextStyle(
                      fontSize: 12 * s,
                      color: greyColor,
                      height: 1.4,
                    ),
                  ),

                  SizedBox(height: 12 * s),

                  buildPantauCard(),

                  SizedBox(height: 18 * s),

                  // =================================
                  // MENU KELOLA DATA GUNUNG
                  // =================================

                  Text(
                    'Pengelolaan data',
                    style: TextStyle(
                      fontSize: 11 * s,
                      color: greyColor,
                    ),
                  ),

                  SizedBox(height: 7 * s),

                  buildKelolaGunungCard(),

                  SizedBox(height: 20 * s),

                  // =================================
                  // STATISTIK SOS DAN LAPORAN
                  // =================================

                  Row(
                    children: [
                      Expanded(
                        child: buildStatistikCard(
                          monitoring.jumlahSOSMenunggu.toString(),
                          'SOS belum ditinjau',
                          Colors.red,
                          const Color(0xFFFFEAEA),
                        ),
                      ),
                      SizedBox(width: 9 * s),
                      Expanded(
                        child: buildStatistikCard(
                          monitoring.jumlahLaporanMenunggu.toString(),
                          'Laporan menunggu',
                          textColor,
                          Colors.white,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 20 * s),

                  // =================================
                  // BAGIAN SOS
                  // =================================

                  Text(
                    'SOS pendaki',
                    style: TextStyle(
                      fontSize: 16 * s,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                    ),
                  ),

                  SizedBox(height: 7 * s),

                  Text(
                    'SOS yang dikirim pendaki selama sesi tracking berlangsung.',
                    style: TextStyle(
                      fontSize: 12 * s,
                      color: greyColor,
                    ),
                  ),

                  SizedBox(height: 10 * s),

                  buildDaftarSOS(),

                  SizedBox(height: 28 * s),

                  // =================================
                  // BAGIAN LAPORAN JALUR
                  // =================================

                  Text(
                    'Laporan jalur dari pendaki',
                    style: TextStyle(
                      fontSize: 16 * s,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                    ),
                  ),

                  SizedBox(height: 7 * s),

                  Text(
                    'Laporan dari pendaki tersimpan di Cloud Firestore dan ditampilkan secara realtime.',
                    style: TextStyle(
                      fontSize: 12 * s,
                      color: greyColor,
                    ),
                  ),

                  SizedBox(height: 13 * s),

                  // STATISTIK LAPORAN

                  Row(
                    children: [
                      Expanded(
                        child: buildSmallStat(
                          monitoring.daftarLaporan.length,
                          'Total',
                        ),
                      ),
                      SizedBox(width: 7 * s),
                      Expanded(
                        child: buildSmallStat(
                          monitoring.jumlahLaporanMenunggu,
                          'Menunggu',
                        ),
                      ),
                      SizedBox(width: 7 * s),
                      Expanded(
                        child: buildSmallStat(
                          monitoring.daftarLaporan
                              .where((e) => e.status == 'Ditinjau')
                              .length,
                          'Ditinjau',
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 18 * s),

                  // PENCARIAN

                  Text(
                    'Cari laporan',
                    style: TextStyle(
                      fontSize: 12 * s,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 7 * s),

                  TextField(
                    controller: searchController,
                    onChanged: (_) => setState(() {}),
                    style: large ? TextStyle(fontSize: 16 * s) : null,
                    decoration: InputDecoration(
                      hintText: 'Jenis, pendaki, atau deskripsi',
                      hintStyle: TextStyle(
                        fontSize: 12 * s,
                        color: greyColor,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 13 * s,
                        vertical: 14 * s,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(11 * s),
                        borderSide: const BorderSide(
                          color: Color(0xFFE0E5DF),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(11 * s),
                        borderSide: const BorderSide(
                          color: Color(0xFFE0E5DF),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 15 * s),

                  // FILTER STATUS

                  Text(
                    'Status laporan',
                    style: TextStyle(
                      fontSize: 12 * s,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 7 * s),

                  DropdownButtonFormField<String>(
                    initialValue: filterStatus,
                    iconSize: 24 * b,
                    style: large
                        ? TextStyle(
                            fontSize: 16 * s,
                            color: textColor,
                          )
                        : null,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 13 * s,
                        vertical: 12 * s,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(11 * s),
                        borderSide: const BorderSide(
                          color: Color(0xFFE0E5DF),
                        ),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Semua',
                        child: Text('Semua'),
                      ),
                      DropdownMenuItem(
                        value: 'Menunggu',
                        child: Text('Menunggu'),
                      ),
                      DropdownMenuItem(
                        value: 'Ditinjau',
                        child: Text('Ditinjau'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        filterStatus = value;
                      });
                    },
                  ),

                  SizedBox(height: 12 * s),

                  buildDaftarLaporan(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // =====================================
  // KARTU MENU KELOLA DATA GUNUNG
  // =====================================

  Widget buildKelolaGunungCard() {
    final double s = adminScale(context);

    return InkWell(
      onTap: bukaKelolaGunung,
      borderRadius: BorderRadius.circular(16 * s),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(16 * s),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16 * s),
          border: Border.all(
            color: const Color(0xFFE0E5DF),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 52 * s,
              height: 52 * s,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF3E9),
                borderRadius: BorderRadius.circular(13 * s),
              ),
              child: Icon(
                Icons.landscape_outlined,
                color: green,
                size: 29 * s,
              ),
            ),

            SizedBox(width: 13 * s),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kelola Data Gunung',
                    style: TextStyle(
                      fontSize: 15 * s,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  SizedBox(height: 5 * s),
                  Text(
                    'Tambah, edit, dan hapus informasi gunung serta jalur pendakian.',
                    style: TextStyle(
                      fontSize: 11 * s,
                      color: greyColor,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),

            Icon(
              Icons.arrow_forward_ios,
              size: 17 * s,
              color: greyColor,
            ),
          ],
        ),
      ),
    );
  }

  // =====================================
  // KARTU PANTAU PENDAKI
  // =====================================

  Widget buildPantauCard() {
    final double s = adminScale(context);

    String status;

    if (monitoring.sesiAktif) {
      status = monitoring.sesiDijeda
          ? 'Sesi dijeda'
          : 'Sesi berjalan';
    } else if (monitoring.sesiSelesai) {
      status = 'Sesi selesai';
    } else {
      status = 'Belum ada sesi';
    }

    double progress = monitoring.totalCheckpoint == 0
        ? 0
        : monitoring.checkpointSekarang /
            monitoring.totalCheckpoint;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(15 * s),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17 * s),
        border: Border.all(
          color: const Color(0xFFE0E5DF),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: 10 * s,
              vertical: 6 * s,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFEEF1ED),
              borderRadius: BorderRadius.circular(20 * s),
            ),
            child: Text(
              status,
              style: TextStyle(
                fontSize: 10 * s,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ),

          SizedBox(height: 14 * s),

          Text(
            monitoring.namaPendaki,
            style: TextStyle(
              fontSize: 17 * s,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),

          SizedBox(height: 7 * s),

          Text(
            '${monitoring.namaGunung} - ${monitoring.namaJalur}',
            style: TextStyle(
              fontSize: 12 * s,
              color: greyColor,
            ),
          ),

          SizedBox(height: 13 * s),

          Text(
            'Pos terakhir: Pos ${monitoring.checkpointSekarang}',
            style: TextStyle(
              fontSize: 12 * s,
              color: greyColor,
            ),
          ),

          SizedBox(height: 12 * s),

          Text(
            'Ditandai ${formatWaktu(monitoring.waktuUpdateTerakhir)}',
            style: TextStyle(
              fontSize: 11 * s,
              color: greyColor,
            ),
          ),

          SizedBox(height: 13 * s),

          ClipRRect(
            borderRadius: BorderRadius.circular(3 * s),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 12 * s,
              backgroundColor: Colors.grey.shade400,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(green),
            ),
          ),

          SizedBox(height: 11 * s),

          Text(
            '${monitoring.checkpointSekarang} dari '
            '${monitoring.totalCheckpoint} checkpoint',
            style: TextStyle(
              fontSize: 11 * s,
              color: greyColor,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // KARTU STATISTIK
  // =====================================

  Widget buildStatistikCard(
    String angka,
    String judul,
    Color warnaAngka,
    Color warnaBackground,
  ) {
    final double s = adminScale(context);

    return Container(
      padding: EdgeInsets.all(13 * s),
      decoration: BoxDecoration(
        color: warnaBackground,
        borderRadius: BorderRadius.circular(16 * s),
        border: Border.all(
          color: const Color(0xFFE0E5DF),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            angka,
            style: TextStyle(
              fontSize: 23 * s,
              fontWeight: FontWeight.bold,
              color: warnaAngka,
            ),
          ),
          SizedBox(height: 5 * s),
          Text(
            judul,
            style: TextStyle(
              fontSize: 10 * s,
              color: greyColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSmallStat(int angka, String judul) {
    final double s = adminScale(context);

    return Container(
      padding: EdgeInsets.symmetric(
        vertical: 12 * s,
        horizontal: 5 * s,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13 * s),
        border: Border.all(
          color: const Color(0xFFE0E5DF),
        ),
      ),
      child: Column(
        children: [
          Text(
            angka.toString(),
            style: TextStyle(
              fontSize: 16 * s,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4 * s),
          Text(
            judul,
            style: TextStyle(
              fontSize: 9 * s,
              color: greyColor,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // DAFTAR SOS
  // =====================================

  Widget buildDaftarSOS() {
    final double s = adminScale(context);
    final double b = adminButtonScale(context);

    if (monitoring.daftarSOS.isEmpty) {
      return buildEmptyCard(
        'Belum ada SOS diterima. '
        'Coba kirim SOS dalam mode online dari layar Tracking.',
      );
    }

    return Column(
      children: monitoring.daftarSOS.map((sos) {
        bool sudahDitinjau = sos.status == 'Ditinjau';

        return Container(
          width: double.infinity,
          margin: EdgeInsets.only(bottom: 10 * s),
          padding: EdgeInsets.all(13 * s),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14 * s),
            border: Border.all(
              color: sudahDitinjau
                  ? const Color(0xFFE0E5DF)
                  : Colors.red.shade200,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.warning_rounded,
                    color: Colors.red,
                    size: 24 * b,
                  ),
                  SizedBox(width: 8 * s),
                  Expanded(
                    child: Text(
                      sos.namaPendaki,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14 * s,
                      ),
                    ),
                  ),
                  Text(
                    sos.status,
                    style: TextStyle(
                      fontSize: 10 * s,
                      fontWeight: FontWeight.bold,
                      color: sudahDitinjau ? green : Colors.red,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 10 * s),

              Text(
                '${sos.gunung} - ${sos.jalur}',
                style: TextStyle(
                  fontSize: 12 * s,
                  color: greyColor,
                ),
              ),

              SizedBox(height: 6 * s),

              Text(
                'Pos terakhir: Pos ${sos.checkpoint}',
                style: TextStyle(fontSize: 12 * s),
              ),

              SizedBox(height: 5 * s),

              Text(
                'Waktu: ${formatWaktu(sos.waktu)}',
                style: TextStyle(
                  fontSize: 11 * s,
                  color: greyColor,
                ),
              ),

              SizedBox(height: 10 * s),

              if (!sudahDitinjau)
                tinjauButton(() {
                  monitoring.tinjauSOS(sos.id);
                }),
            ],
          ),
        );
      }).toList(),
    );
  }

  // =====================================
  // DAFTAR LAPORAN JALUR
  // =====================================

  Widget buildDaftarLaporan() {
    final double s = adminScale(context);
    final kataKunci = searchController.text.toLowerCase();

    final hasil = monitoring.daftarLaporan.where((laporan) {
      final cocokStatus = filterStatus == 'Semua' ||
          laporan.status == filterStatus;

      final cocokPencarian =
          laporan.namaPendaki.toLowerCase().contains(kataKunci) ||
          laporan.jenis.toLowerCase().contains(kataKunci) ||
          laporan.deskripsi.toLowerCase().contains(kataKunci);

      return cocokStatus && cocokPencarian;
    }).toList();

    if (hasil.isEmpty) {
      return buildEmptyCard(
        'Belum ada laporan ditemukan. '
        'Kirim laporan dari halaman Tracking untuk mencobanya.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${hasil.length} laporan ditemukan',
          style: TextStyle(
            fontSize: 12 * s,
            color: textColor,
          ),
        ),

        SizedBox(height: 10 * s),

        ...hasil.map((laporan) {
          bool sudahDitinjau = laporan.status == 'Ditinjau';

          return Container(
            width: double.infinity,
            margin: EdgeInsets.only(bottom: 10 * s),
            padding: EdgeInsets.all(14 * s),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14 * s),
              border: Border.all(
                color: const Color(0xFFE0E5DF),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        laporan.jenis,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14 * s,
                        ),
                      ),
                    ),
                    Text(
                      laporan.status,
                      style: TextStyle(
                        fontSize: 10 * s,
                        fontWeight: FontWeight.bold,
                        color: sudahDitinjau ? green : Colors.orange,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 8 * s),

                Text(
                  laporan.namaPendaki,
                  style: TextStyle(fontSize: 12 * s),
                ),

                SizedBox(height: 5 * s),

                Text(
                  '${laporan.gunung} - ${laporan.jalur}',
                  style: TextStyle(
                    fontSize: 11 * s,
                    color: greyColor,
                  ),
                ),

                SizedBox(height: 5 * s),

                Text(
                  'Pos ${laporan.checkpoint}',
                  style: TextStyle(
                    fontSize: 11 * s,
                    color: greyColor,
                  ),
                ),

                SizedBox(height: 8 * s),

                Text(
                  laporan.deskripsi,
                  style: TextStyle(
                    fontSize: 12 * s,
                    height: 1.4,
                  ),
                ),

                SizedBox(height: 8 * s),

                Text(
                  formatWaktu(laporan.waktu),
                  style: TextStyle(
                    fontSize: 10 * s,
                    color: greyColor,
                  ),
                ),

                if (!sudahDitinjau) ...[
                  SizedBox(height: 10 * s),

                  Row(
                    children: [
                      Expanded(
                        child: tinjauButton(() {
                          tandaiLaporanDitinjau(laporan.id);
                        }),
                      ),

                      SizedBox(width: 8 * s),

                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            hapusLaporanDenganKonfirmasi(laporan.id);
                          },
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Hapus'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                            padding: EdgeInsets.symmetric(
                              vertical: 12 * s,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          );
        }),
      ],
    );
  }

  // =====================================
  // KARTU KOSONG
  // =====================================

  Widget buildEmptyCard(String pesan) {
    final double s = adminScale(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14 * s),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14 * s),
        border: Border.all(
          color: const Color(0xFFE0E5DF),
        ),
      ),
      child: Text(
        pesan,
        style: TextStyle(
          fontSize: 12 * s,
          color: greyColor,
          height: 1.5,
        ),
      ),
    );
  }
}
