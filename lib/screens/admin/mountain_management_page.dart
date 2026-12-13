
import 'package:flutter/material.dart';
import '../../services/mountain_service.dart';

class MountainManagementPage extends StatefulWidget {
  const MountainManagementPage({super.key});

  @override
  State<MountainManagementPage> createState() =>
      _MountainManagementPageState();
}

class _MountainManagementPageState
    extends State<MountainManagementPage> {
  final MountainService _service = MountainService.instance;

  static const Color primaryColor = Color(0xFF195C27);

  // =========================
  // FORM TAMBAH / EDIT GUNUNG
  // =========================

  Future<void> _tampilkanForm({
    String? id,
    Map<String, dynamic>? data,
  }) async {
    final namaController =
        TextEditingController(text: data?['nama'] ?? '');
    final lokasiController =
        TextEditingController(text: data?['lokasi'] ?? '');
    final ketinggianController =
        TextEditingController(text: data?['ketinggian'] ?? '');
    final ratingController =
        TextEditingController(text: data?['rating'] ?? '4.5');
    final cuacaController =
        TextEditingController(text: data?['cuaca'] ?? 'Cerah');
    final updateCuacaController =
        TextEditingController(text: data?['updateCuaca'] ?? 'Diperbarui hari ini');

    bool isOpen = data?['isOpen'] ?? true;
    bool sedangMenyimpan = false;

    final List<Map<String, TextEditingController>> daftarJalur = [];

    final jalurLama = data?['jalur'];

    if (jalurLama is List && jalurLama.isNotEmpty) {
      for (final item in jalurLama) {
        if (item is Map) {
          daftarJalur.add({
            'nama': TextEditingController(
                text: item['nama']?.toString() ?? ''),
            'jarak': TextEditingController(
                text: item['jarak']?.toString() ?? ''),
            'durasi': TextEditingController(
                text: item['durasi']?.toString() ?? ''),
            'kesulitan': TextEditingController(
                text: item['kesulitan']?.toString() ?? ''),
          });
        }
      }
    }

    if (daftarJalur.isEmpty) {
      daftarJalur.add(_buatFormJalur());
    }

    void tambahFormJalur() {
      daftarJalur.add(_buatFormJalur());
    }

    void hapusFormJalur(int index) {
      if (daftarJalur.length > 1) {
        final jalur = daftarJalur.removeAt(index);
        for (final controller in jalur.values) {
          controller.dispose();
        }
      }
    }

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                id == null ? 'Tambah Data Gunung' : 'Edit Data Gunung',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: 500,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _field(
                          namaController,
                          'Nama Gunung',
                          'Contoh: Gunung Papandayan',
                        ),
                        _field(
                          lokasiController,
                          'Lokasi',
                          'Contoh: Garut, Jawa Barat',
                        ),
                        _field(
                          ketinggianController,
                          'Ketinggian',
                          'Contoh: 2665 mdpl',
                        ),
                        _field(
                          ratingController,
                          'Rating',
                          'Contoh: 4.7',
                        ),
                        _field(
                          cuacaController,
                          'Cuaca',
                          'Contoh: Cerah',
                        ),
                        _field(
                          updateCuacaController,
                          'Informasi Pembaruan Cuaca',
                          'Contoh: Diperbarui hari ini',
                        ),

                        const SizedBox(height: 12),

                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Status Gunung'),
                          subtitle: Text(
                            isOpen ? 'Sedang dibuka' : 'Sedang ditutup',
                          ),
                          value: isOpen,
                          activeThumbColor: primaryColor,
                          onChanged: (value) {
                            setDialogState(() {
                              isOpen = value;
                            });
                          },
                        ),

                        const Divider(height: 28),

                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Daftar Jalur Pendakian',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () {
                                setDialogState(tambahFormJalur);
                              },
                              icon: const Icon(Icons.add),
                              label: const Text('Tambah Jalur'),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        ...List.generate(daftarJalur.length, (index) {
                          final jalur = daftarJalur[index];

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: Colors.grey.shade300,
                              ),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Jalur ${index + 1}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    if (daftarJalur.length > 1)
                                      IconButton(
                                        onPressed: () {
                                          setDialogState(() {
                                            hapusFormJalur(index);
                                          });
                                        },
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.red,
                                        ),
                                      ),
                                  ],
                                ),
                                _field(
                                  jalur['nama']!,
                                  'Nama Jalur',
                                  'Contoh: Jalur Camp David',
                                ),
                                _field(
                                  jalur['jarak']!,
                                  'Jarak',
                                  'Contoh: 4,5 km',
                                ),
                                _field(
                                  jalur['durasi']!,
                                  'Durasi',
                                  'Contoh: 3-4 jam',
                                ),
                                _field(
                                  jalur['kesulitan']!,
                                  'Tingkat Kesulitan',
                                  'Contoh: Sedang',
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: sedangMenyimpan
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: sedangMenyimpan
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) {
                            return;
                          }

                          setDialogState(() {
                            sedangMenyimpan = true;
                          });

                          try {
                            final jalurData = daftarJalur.map((jalur) {
                              return <String, dynamic>{
                                'nama': jalur['nama']!.text.trim(),
                                'jarak': jalur['jarak']!.text.trim(),
                                'durasi': jalur['durasi']!.text.trim(),
                                'kesulitan':
                                    jalur['kesulitan']!.text.trim(),
                              };
                            }).toList();

                            final parameter = {
                              'nama': namaController.text.trim(),
                              'lokasi': lokasiController.text.trim(),
                              'ketinggian':
                                  ketinggianController.text.trim(),
                              'rating': ratingController.text.trim(),
                              'isOpen': isOpen,
                              'cuaca': cuacaController.text.trim(),
                              'updateCuaca':
                                  updateCuacaController.text.trim(),
                              'jalur': jalurData,
                            };

                            if (id == null) {
                              await _service.tambahGunung(
                                nama: parameter['nama'] as String,
                                lokasi: parameter['lokasi'] as String,
                                ketinggian:
                                    parameter['ketinggian'] as String,
                                rating: parameter['rating'] as String,
                                isOpen: parameter['isOpen'] as bool,
                                cuaca: parameter['cuaca'] as String,
                                updateCuaca:
                                    parameter['updateCuaca'] as String,
                                jalur: jalurData,
                              );
                            } else {
                              await _service.ubahGunung(
                                id: id,
                                nama: parameter['nama'] as String,
                                lokasi: parameter['lokasi'] as String,
                                ketinggian:
                                    parameter['ketinggian'] as String,
                                rating: parameter['rating'] as String,
                                isOpen: parameter['isOpen'] as bool,
                                cuaca: parameter['cuaca'] as String,
                                updateCuaca:
                                    parameter['updateCuaca'] as String,
                                jalur: jalurData,
                              );
                            }

                            if (!dialogContext.mounted) return;

                            Navigator.pop(dialogContext);

                            if (!mounted) return;
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  id == null
                                      ? 'Data gunung berhasil ditambahkan.'
                                      : 'Data gunung berhasil diperbarui.',
                                ),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } catch (error) {
                            setDialogState(() {
                              sedangMenyimpan = false;
                            });

                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Gagal menyimpan data: $error',
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                  child: sedangMenyimpan
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(id == null ? 'Simpan' : 'Perbarui'),
                ),
              ],
            );
          },
        );
      },
    );

    // Membersihkan controller setelah dialog ditutup.
    namaController.dispose();
    lokasiController.dispose();
    ketinggianController.dispose();
    ratingController.dispose();
    cuacaController.dispose();
    updateCuacaController.dispose();

    for (final jalur in daftarJalur) {
      for (final controller in jalur.values) {
        controller.dispose();
      }
    }
  }

  Map<String, TextEditingController> _buatFormJalur() {
    return {
      'nama': TextEditingController(),
      'jarak': TextEditingController(),
      'durasi': TextEditingController(),
      'kesulitan': TextEditingController(),
    };
  }

  Widget _field(
    TextEditingController controller,
    String label,
    String hint,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 14,
          ),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return '$label harus diisi';
          }
          return null;
        },
      ),
    );
  }

  // =========================
  // HAPUS DATA GUNUNG
  // =========================

  Future<void> _konfirmasiHapus(
    String id,
    String nama,
  ) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Data Gunung?'),
          content: Text(
            'Apakah kamu yakin ingin menghapus data $nama?',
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
        );
      },
    );

    if (konfirmasi != true) return;

    try {
      await _service.hapusGunung(id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data gunung berhasil dihapus.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus data: $error'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // =========================
  // TAMPILAN HALAMAN
  // =========================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F5),
      appBar: AppBar(
        title: const Text(
          'Kelola Data Gunung',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        onPressed: () => _tampilkanForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Gunung'),
      ),
      body: StreamBuilder(
        stream: _service.pantauGunung(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Terjadi kesalahan: ${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: primaryColor,
              ),
            );
          }

          final daftarGunung = snapshot.data?.docs ?? [];

          if (daftarGunung.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.landscape_outlined,
                      size: 75,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Belum Ada Data Gunung',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Tekan tombol Tambah Gunung untuk memasukkan data baru.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: daftarGunung.length,
            itemBuilder: (context, index) {
              final document = daftarGunung[index];
              final data = document.data();

              final nama = data['nama']?.toString() ?? '-';
              final lokasi = data['lokasi']?.toString() ?? '-';
              final ketinggian =
                  data['ketinggian']?.toString() ?? '-';
              final rating = data['rating']?.toString() ?? '-';
              final isOpen = data['isOpen'] == true;

              final jalur = data['jalur'] is List
                  ? (data['jalur'] as List).length
                  : 0;

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 55,
                            height: 55,
                            decoration: BoxDecoration(
                              color: primaryColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.landscape,
                              color: primaryColor,
                              size: 32,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  nama,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  lokasi,
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isOpen
                                        ? Colors.green.shade50
                                        : Colors.red.shade50,
                                    borderRadius:
                                        BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    isOpen ? 'Dibuka' : 'Ditutup',
                                    style: TextStyle(
                                      color: isOpen
                                          ? Colors.green.shade700
                                          : Colors.red.shade700,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const Divider(height: 25),

                      Wrap(
                        spacing: 18,
                        runSpacing: 10,
                        children: [
                          _infoItem(
                            Icons.terrain,
                            ketinggian,
                          ),
                          _infoItem(
                            Icons.star,
                            rating,
                          ),
                          _infoItem(
                            Icons.route,
                            '$jalur jalur',
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => _tampilkanForm(
                              id: document.id,
                              data: data,
                            ),
                            icon: const Icon(Icons.edit_outlined),
                            label: const Text('Edit'),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(
                                color: Colors.red,
                              ),
                            ),
                            onPressed: () => _konfirmasiHapus(
                              document.id,
                              nama,
                            ),
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('Hapus'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _infoItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 17,
          color: primaryColor,
        ),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
