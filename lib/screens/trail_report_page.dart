
import 'package:flutter/material.dart';
import '../services/monitoring_service.dart';

// =====================================
// SKALA UKURAN UI
// =====================================

double reportScale(BuildContext context) {
  final double width = MediaQuery.of(context).size.width;

  if (width >= 1000) return 1.6;
  if (width >= 600) return 1.4;
  return 1.0;
}

// =====================================
// SKALA KHUSUS TOMBOL DAN IKON
// =====================================

double reportButtonScale(BuildContext context) {
  final double width = MediaQuery.of(context).size.width;

  if (width >= 1000) return 2.1;
  if (width >= 600) return 1.8;
  return 1.0;
}

// =====================================
// HALAMAN LAPORAN JALUR
// =====================================

class TrailReportPage extends StatefulWidget {
  const TrailReportPage({super.key});

  @override
  State<TrailReportPage> createState() => _TrailReportPageState();
}

class _TrailReportPageState extends State<TrailReportPage> {
  // =====================================
  // VARIABEL
  // =====================================

  final _formKey = GlobalKey<FormState>();

  final TextEditingController deskripsiController =
      TextEditingController();

  String jenisLaporan = 'Jalur licin';

  bool sedangMengirim = false;

  // Daftar jenis laporan
  final List<String> daftarJenisLaporan = [
    'Jalur licin',
    'Jalur longsor',
    'Pohon tumbang',
    'Cuaca buruk',
    'Jalur berbahaya',
    'Jalur tertutup',
    'Lainnya',
  ];

  // =====================================
  // MEMBERSIHKAN CONTROLLER
  // =====================================

  @override
  void dispose() {
    deskripsiController.dispose();
    super.dispose();
  }

  // =====================================
  // FUNGSI KIRIM LAPORAN KE FIREBASE
  // =====================================

  Future<void> kirimLaporan() async {
    // Periksa apakah formulir sudah valid
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Mencegah pengiriman berulang
    if (sedangMengirim) return;

    setState(() {
      sedangMengirim = true;
    });

    try {
      // Mengirim dan menunggu laporan tersimpan di Firestore
      await MonitoringService.instance.kirimLaporan(
        jenis: jenisLaporan,
        deskripsi: deskripsiController.text.trim(),
      );

      // Pastikan halaman masih aktif
      if (!mounted) return;

      // Tampilkan notifikasi berhasil
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Laporan berhasil dikirim.'),
          backgroundColor: Color(0xFF287D36),
        ),
      );

      // Kembali ke halaman sebelumnya
      Navigator.pop(context);
    } catch (e) {
      // Pastikan halaman masih aktif
      if (!mounted) return;

      setState(() {
        sedangMengirim = false;
      });

      // Tampilkan pesan jika gagal
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengirim laporan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // =====================================
  // TAMPILAN UTAMA
  // =====================================

  @override
  Widget build(BuildContext context) {
    final double s = reportScale(context);
    final double b = reportButtonScale(context);
    final bool large = b > 1;

    // Skala tombol kirim laporan
    final double bs = large ? b * 0.85 : 1.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F2),

      // =====================================
      // HEADER
      // =====================================

      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F8F2),
        elevation: 0,
        toolbarHeight: kToolbarHeight * s,
        leadingWidth: 56 * s,

        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            size: 19 * b,
            color: const Color(0xFF292929),
          ),
          onPressed: sedangMengirim
              ? null
              : () {
                  Navigator.pop(context);
                },
        ),

        title: Text(
          'Laporan Jalur',
          style: TextStyle(
            color: const Color(0xFF292929),
            fontSize: 16 * s,
            fontWeight: FontWeight.bold,
          ),
        ),

        centerTitle: true,
      ),

      // =====================================
      // KONTEN
      // =====================================

      body: SingleChildScrollView(
        padding: EdgeInsets.all(18 * s),

        child: Form(
          key: _formKey,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // JUDUL
              Text(
                'Laporkan Kondisi Jalur',
                style: TextStyle(
                  fontSize: 20 * s,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF252525),
                ),
              ),

              SizedBox(height: 8 * s),

              Text(
                'Bantu pendaki lain dengan memberikan informasi mengenai kondisi jalur pendakian yang kamu temukan.',
                style: TextStyle(
                  fontSize: 12 * s,
                  color: Colors.black54,
                  height: 1.5,
                ),
              ),

              SizedBox(height: 25 * s),

              // KARTU INFORMASI
              Container(
                padding: EdgeInsets.all(14 * s),

                decoration: BoxDecoration(
                  color: const Color(0xFFE8F1E6),
                  borderRadius: BorderRadius.circular(12 * s),
                ),

                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: const Color(0xFF287D36),
                      size: 21 * b,
                    ),

                    SizedBox(width: 10 * s),

                    Expanded(
                      child: Text(
                        'Pastikan laporan sesuai dengan kondisi sebenarnya agar membantu keselamatan pendaki lainnya.',
                        style: TextStyle(
                          fontSize: 11 * s,
                          color: const Color(0xFF315D35),
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 25 * s),

              // JENIS LAPORAN
              Text(
                'Jenis Laporan',
                style: TextStyle(
                  fontSize: 12 * s,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 9 * s),

              DropdownButtonFormField<String>(
                initialValue: jenisLaporan,
                iconSize: 24 * b,

                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,

                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 14 * s,
                    vertical: 14 * s,
                  ),

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12 * s),
                    borderSide: const BorderSide(
                      color: Color(0xFFE0E0E0),
                    ),
                  ),

                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12 * s),
                    borderSide: const BorderSide(
                      color: Color(0xFFE0E0E0),
                    ),
                  ),
                ),

                items: daftarJenisLaporan.map((jenis) {
                  return DropdownMenuItem<String>(
                    value: jenis,
                    child: Text(
                      jenis,
                      style: TextStyle(fontSize: 12 * s),
                    ),
                  );
                }).toList(),

                onChanged: sedangMengirim
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() {
                            jenisLaporan = value;
                          });
                        }
                      },
              ),

              SizedBox(height: 22 * s),

              // DESKRIPSI
              Text(
                'Deskripsi Laporan',
                style: TextStyle(
                  fontSize: 12 * s,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 9 * s),

              TextFormField(
                controller: deskripsiController,
                maxLines: 5,
                maxLength: 500,
                enabled: !sedangMengirim,
                style: large ? TextStyle(fontSize: 16 * s) : null,

                decoration: InputDecoration(
                  hintText:
                      'Contoh: Kondisi jalur menuju Pos 2 sangat licin setelah hujan.',

                  hintStyle: TextStyle(
                    fontSize: 11 * s,
                    color: Colors.black38,
                  ),

                  filled: true,
                  fillColor: Colors.white,

                  alignLabelWithHint: true,

                  contentPadding: EdgeInsets.all(14 * s),

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12 * s),
                    borderSide: const BorderSide(
                      color: Color(0xFFE0E0E0),
                    ),
                  ),

                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12 * s),
                    borderSide: const BorderSide(
                      color: Color(0xFFE0E0E0),
                    ),
                  ),
                ),

                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Deskripsi laporan wajib diisi.';
                  }

                  if (value.trim().length < 5) {
                    return 'Deskripsi minimal 5 karakter.';
                  }

                  return null;
                },
              ),

              SizedBox(height: 25 * s),

              // TOMBOL KIRIM
              SizedBox(
                width: double.infinity,
                height: 50 * bs,

                child: ElevatedButton.icon(
                  onPressed: sedangMengirim
                      ? null
                      : kirimLaporan,

                  icon: sedangMengirim
                      ? SizedBox(
                          width: 18 * b,
                          height: 18 * b,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2 * s,
                          ),
                        )
                      : Icon(
                          Icons.send,
                          size: 18 * b,
                        ),

                  label: Text(
                    sedangMengirim
                        ? 'Mengirim...'
                        : 'Kirim Laporan',
                    style: TextStyle(
                      fontSize: 13 * bs,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF195C27),
                    foregroundColor: Colors.white,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12 * s),
                    ),

                    elevation: 0,
                  ),
                ),
              ),

              SizedBox(height: 15 * s),

              // CATATAN
              Center(
                child: Text(
                  'Laporan akan ditampilkan pada Dashboard Admin.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10 * s,
                    color: Colors.black45,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
