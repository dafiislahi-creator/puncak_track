
import 'package:flutter/material.dart';
import '../database/hive_database.dart';

// SKALA UKURAN UI
double checkpointScale(BuildContext context) {
  final double width = MediaQuery.of(context).size.width;

  if (width >= 1000) return 1.9;
  if (width >= 600) return 1.7;
  return 1.0;
}

// SKALA KHUSUS TOMBOL DAN IKON
double checkpointButtonScale(BuildContext context) {
  final double width = MediaQuery.of(context).size.width;

  if (width >= 1000) return 2.3;
  if (width >= 600) return 2.0;
  return 1.0;
}

class CheckpointPage extends StatefulWidget {
  final int checkpointAwal;
  final String sesiId;

  const CheckpointPage({
    super.key,
    required this.checkpointAwal,
    required this.sesiId,
  });

  @override
  State<CheckpointPage> createState() => _CheckpointPageState();
}

class _CheckpointPageState extends State<CheckpointPage> {
  late int checkpoint;
  bool sedangMemuat = true;
  bool sedangMenyimpan = false;

  final List<String> daftar = [
    'Gerbang Cibodas',
    'Pos 1',
    'Pos 2',
    'Pos 3',
    'Puncak',
  ];

  @override
  void initState() {
    super.initState();
    muatCheckpoint();
  }

  // MEMBACA CHECKPOINT DARI HIVE
  Future<void> muatCheckpoint() async {
    try {
      final data =
          HiveDatabase.ambilCheckpoint(widget.sesiId);

      if (!mounted) return;

      setState(() {
        checkpoint = data != null
            ? (data['checkpoint'] as num)
                .toInt()
                .clamp(0, 5)
            : widget.checkpointAwal.clamp(0, 5);

        sedangMemuat = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        checkpoint = widget.checkpointAwal.clamp(0, 5);
        sedangMemuat = false;
      });

      tampilkanPesan('Gagal membaca checkpoint: $e');
    }
  }

  // NOTIFIKASI
  void tampilkanPesan(String pesan) {
    if (!mounted) return;

    final double s = checkpointScale(context);
    final bool large = checkpointButtonScale(context) > 1;
    final double ss = large ? s * 0.65 : 1.0;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          pesan,
          style: large ? TextStyle(fontSize: 14 * ss) : null,
        ),
        behavior:
            large ? SnackBarBehavior.floating : null,
        margin: large ? EdgeInsets.all(16 * ss) : null,
        padding: large
            ? EdgeInsets.symmetric(
                horizontal: 16 * ss,
                vertical: 12 * ss,
              )
            : null,
        shape: large
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12 * ss),
              )
            : null,
      ),
    );
  }

  // MENYIMPAN CHECKPOINT KE HIVE
  Future<void> tandai() async {
    if (sedangMenyimpan) return;

    if (checkpoint >= 5) {
      tampilkanPesan(
        'Semua checkpoint sudah dilewati.',
      );
      return;
    }

    setState(() {
      sedangMenyimpan = true;
    });

    final int checkpointBaru = checkpoint + 1;

    try {
      await HiveDatabase.simpanCheckpoint(
        widget.sesiId,
        {
          'checkpoint': checkpointBaru,
          'total': 5,
          'namaCheckpoint': daftar[checkpointBaru - 1],
          'updatedAt': DateTime.now().toIso8601String(),
        },
      );

      if (!mounted) return;

      setState(() {
        checkpoint = checkpointBaru;
        sedangMenyimpan = false;
      });

      tampilkanPesan(
        '${daftar[checkpoint - 1]} berhasil disimpan.',
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        sedangMenyimpan = false;
      });

      tampilkanPesan(
        'Gagal menyimpan checkpoint: $e',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double s = checkpointScale(context);
    final double b = checkpointButtonScale(context);
    final bool large = b > 1;

    final double bs = large ? b * 0.85 : 1.0;
    final double hs = large ? s * 0.85 : 1.0;
    final double tl = large ? s * 1.3 : 1.0;

    final double titleSize =
        (Theme.of(context).textTheme.titleLarge?.fontSize ?? 20) * hs;

    final double circle = 36 * tl;

    if (sedangMemuat) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: kToolbarHeight * hs,
        leadingWidth: 56 * hs,
        title: Text(
          'Checkpoint',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: titleSize,
          ),
        ),
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context, checkpoint);
          },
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
        padding: EdgeInsets.all(20 * s),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16 * s),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16 * s),
                border: Border.all(color: Colors.black12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$checkpoint dari 5 checkpoint',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13 * s,
                        ),
                      ),
                      Text(
                        '${(checkpoint / 5 * 100).toInt()}%',
                        style: TextStyle(fontSize: 12 * s),
                      ),
                    ],
                  ),
                  SizedBox(height: 13 * s),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10 * s),
                    child: LinearProgressIndicator(
                      value: checkpoint / 5,
                      minHeight: 8 * s,
                      backgroundColor:
                          const Color(0xFFEDF0EE),
                      color: const Color(0xFF287D37),
                    ),
                  ),
                  SizedBox(height: 10 * s),
                  Text(
                    checkpoint == 5
                        ? 'Semua checkpoint berhasil dilewati.'
                        : 'Berikutnya: ${daftar[checkpoint]} • sekitar 1,2 km',
                    style: TextStyle(
                      fontSize: 10 * s,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20 * s),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final double baseHeight = 75 * tl;

                  final double itemHeight = large
                      ? (constraints.maxHeight / daftar.length)
                          .clamp(baseHeight, 150 * tl)
                          .toDouble()
                      : baseHeight;

                  return ListView.builder(
                    itemCount: daftar.length,
                    itemBuilder: (context, index) {
                      final selesai = index < checkpoint;

                      final Widget teks = Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        mainAxisAlignment: large
                            ? MainAxisAlignment.center
                            : MainAxisAlignment.start,
                        children: [
                          if (!large)
                            SizedBox(height: 7 * tl),
                          Text(
                            daftar[index],
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13 * tl,
                            ),
                          ),
                          SizedBox(height: 5 * tl),
                          Text(
                            selesai ? 'Terlewati' : 'Belum',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 10 * tl,
                            ),
                          ),
                        ],
                      );

                      return SizedBox(
                        height: itemHeight,
                        child: Row(
                          crossAxisAlignment: large
                              ? CrossAxisAlignment.start
                              : CrossAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: circle + 2 * tl,
                              child: Column(
                                children: [
                                  Container(
                                    width: circle,
                                    height: circle,
                                    decoration: BoxDecoration(
                                      color: selesai
                                          ? const Color(0xFF287D37)
                                          : const Color(0xFFEDF0EE),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: selesai
                                          ? Icon(
                                              Icons.check,
                                              color: Colors.white,
                                              size: 20 * tl,
                                            )
                                          : Text(
                                              '${index + 1}',
                                              style: TextStyle(
                                                color: Colors.grey,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14 * tl,
                                              ),
                                            ),
                                    ),
                                  ),
                                  if (index != 4)
                                    Expanded(
                                      child: Container(
                                        width: 2 * tl,
                                        color: selesai
                                            ? const Color(0xFF287D37)
                                            : const Color(0xFFE0E5E0),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            SizedBox(width: 13 * tl),
                            Expanded(
                              child: large
                                  ? SizedBox(
                                      height: circle,
                                      child: teks,
                                    )
                                  : teks,
                            ),
                            if (selesai)
                              large
                                  ? SizedBox(
                                      height: circle,
                                      child: Center(
                                        child: Icon(
                                          Icons.check_circle,
                                          color: const Color(0xFF287D37),
                                          size: 18 * tl,
                                        ),
                                      ),
                                    )
                                  : Icon(
                                      Icons.check_circle,
                                      color: const Color(0xFF287D37),
                                      size: 18 * tl,
                                    ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            SizedBox(
              width: double.infinity,
              height: 50 * bs,
              child: ElevatedButton.icon(
                onPressed:
                    sedangMenyimpan ? null : tandai,
                icon: Icon(
                  Icons.location_on_outlined,
                  size: large ? 18 * b : null,
                ),
                label: Text(
                  sedangMenyimpan
                      ? 'Menyimpan...'
                      : 'Tandai Checkpoint',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14 * bs,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
