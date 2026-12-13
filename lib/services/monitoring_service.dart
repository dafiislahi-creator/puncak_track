
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../database/hive_database.dart';

class MonitoringService extends ChangeNotifier {
  static final MonitoringService instance =
      MonitoringService._internal();

  MonitoringService._internal() {
    _pantauLaporan();
  }

  // =========================
  // IDENTITAS PENGGUNA
  // =========================

  String get namaPendaki {
    final User? user = FirebaseAuth.instance.currentUser;
    final String? nama = user?.displayName;

    if (nama != null && nama.trim().isNotEmpty) {
      return nama.trim();
    }

    if (user?.email != null && user!.email!.isNotEmpty) {
      return user.email!.split('@').first;
    }

    return 'Pendaki';
  }

  String namaGunung = 'Gunung Gede';
  String namaJalur = 'Jalur Cibodas';

  // =========================
  // DATA SESI PENDAKIAN
  // =========================

  String? sesiId;

  bool sesiAktif = false;
  bool sesiSelesai = false;
  bool sesiDijeda = false;

  int checkpointSekarang = 2;
  int totalCheckpoint = 5;

  DateTime? waktuUpdateTerakhir;

  // =========================
  // PENYIMPANAN SESI HIVE
  // =========================

  Future<void> _simpanDataSesi() async {
    if (sesiId == null || !sesiAktif) return;

    await HiveDatabase.simpanSesiAktif({
      'sesiId': sesiId,
      'namaGunung': namaGunung,
      'namaJalur': namaJalur,
      'checkpoint': checkpointSekarang,
      'totalCheckpoint': totalCheckpoint,
      'sesiDijeda': sesiDijeda,
      'waktuUpdateTerakhir':
          waktuUpdateTerakhir?.toIso8601String(),
    });
  }

  // =========================
  // MEMULIHKAN SESI
  // =========================

  Future<bool> pulihkanSesi() async {
    try {
      final data = HiveDatabase.ambilSesiAktif();

      if (data == null) return false;

      final String? id = data['sesiId']?.toString();

      if (id == null || id.isEmpty) {
        return false;
      }

      sesiId = id;

      namaGunung =
          data['namaGunung']?.toString() ?? 'Gunung Gede';

      namaJalur =
          data['namaJalur']?.toString() ?? 'Jalur Cibodas';

      totalCheckpoint =
          (data['totalCheckpoint'] as num?)?.toInt() ?? 5;

      // Mengambil checkpoint terbaru dari Hive.
      final checkpointData =
          HiveDatabase.ambilCheckpoint(id);

      checkpointSekarang = checkpointData != null
          ? (checkpointData['checkpoint'] as num?)
                  ?.toInt() ??
              2
          : (data['checkpoint'] as num?)?.toInt() ?? 2;

      checkpointSekarang =
          checkpointSekarang.clamp(0, totalCheckpoint);

      sesiAktif = true;
      sesiSelesai = false;
      sesiDijeda = data['sesiDijeda'] == true;

      waktuUpdateTerakhir = DateTime.tryParse(
        data['waktuUpdateTerakhir']?.toString() ?? '',
      );

      notifyListeners();

      debugPrint('Sesi pendakian berhasil dipulihkan.');
      debugPrint('ID Sesi: $sesiId');
      debugPrint('Checkpoint: $checkpointSekarang');

      return true;
    } catch (e) {
      debugPrint('Gagal memulihkan sesi: $e');
      return false;
    }
  }

  // =========================
  // MEMULAI TRACKING BARU
  // =========================

  Future<void> mulaiTracking({
    int checkpointAwal = 2,
    int total = 5,
  }) async {
    sesiId = DateTime.now()
        .microsecondsSinceEpoch
        .toString();

    sesiAktif = true;
    sesiSelesai = false;
    sesiDijeda = false;

    totalCheckpoint = total;

    checkpointSekarang =
        checkpointAwal.clamp(0, total);

    waktuUpdateTerakhir = DateTime.now();

    // Menyimpan data sesi baru.
    await _simpanDataSesi();

    notifyListeners();
  }

  // =========================
  // UPDATE CHECKPOINT
  // =========================

  Future<void> updateCheckpoint(int checkpoint) async {
    checkpointSekarang =
        checkpoint.clamp(0, totalCheckpoint);

    waktuUpdateTerakhir = DateTime.now();

    await _simpanDataSesi();

    notifyListeners();
  }

  // =========================
  // JEDA DAN LANJUT TRACKING
  // =========================

  Future<void> ubahStatusJeda(bool dijeda) async {
    sesiDijeda = dijeda;
    waktuUpdateTerakhir = DateTime.now();

    await _simpanDataSesi();

    notifyListeners();
  }

  // =========================
  // MENGAKHIRI TRACKING
  // =========================

  Future<void> akhiriTracking() async {
    sesiAktif = false;
    sesiSelesai = true;
    sesiDijeda = false;

    waktuUpdateTerakhir = DateTime.now();

    // Menghapus data sesi aktif.
    await HiveDatabase.hapusSesiAktif();

    // ID sesi lama tidak digunakan lagi.
    sesiId = null;

    notifyListeners();
  }

  // =========================
  // SOS
  // =========================

  final List<SosReport> daftarSOS = [];

  void kirimSOS() {
    final laporan = SosReport(
      id: DateTime.now()
          .microsecondsSinceEpoch
          .toString(),
      namaPendaki: namaPendaki,
      gunung: namaGunung,
      jalur: namaJalur,
      checkpoint: checkpointSekarang,
      waktu: DateTime.now(),
      status: 'Menunggu',
    );

    daftarSOS.insert(0, laporan);

    notifyListeners();
  }

  void tinjauSOS(String id) {
    final index = daftarSOS.indexWhere(
      (item) => item.id == id,
    );

    if (index != -1) {
      daftarSOS[index].status = 'Ditinjau';
      notifyListeners();
    }
  }

  int get jumlahSOSMenunggu {
    return daftarSOS
        .where((item) => item.status == 'Menunggu')
        .length;
  }

  // =========================
  // LAPORAN JALUR - FIRESTORE
  // =========================

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final List<TrailReport> daftarLaporan = [];

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
      _laporanSubscription;

  void _pantauLaporan() {
    _laporanSubscription = _firestore
        .collection('trail_reports')
        .orderBy('waktu', descending: true)
        .snapshots()
        .listen(
      (snapshot) {
        daftarLaporan.clear();

        for (final doc in snapshot.docs) {
          final data = doc.data();

          daftarLaporan.add(
            TrailReport(
              id: doc.id,
              namaPendaki:
                  data['namaPendaki']?.toString() ?? 'Pendaki',
              gunung: data['gunung']?.toString() ?? '',
              jalur: data['jalur']?.toString() ?? '',
              checkpoint:
                  (data['checkpoint'] as num?)?.toInt() ?? 0,
              jenis: data['jenis']?.toString() ?? '',
              deskripsi: data['deskripsi']?.toString() ?? '',
              waktu: data['waktu'] is Timestamp
                  ? (data['waktu'] as Timestamp).toDate()
                  : DateTime.now(),
              status: data['status']?.toString() ?? 'Menunggu',
            ),
          );
        }

        notifyListeners();
      },
      onError: (error) {
        debugPrint(
          'Gagal mengambil laporan Firestore: $error',
        );
      },
    );
  }

  // =========================
  // MENGIRIM LAPORAN JALUR
  // =========================

  Future<void> kirimLaporan({
    required String jenis,
    required String deskripsi,
  }) async {
    final User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Silakan login terlebih dahulu.');
    }

    final String namaUser = namaPendaki;

    final document =
        _firestore.collection('trail_reports').doc();

    await document.set({
      'namaPendaki': namaUser,
      'gunung': namaGunung,
      'jalur': namaJalur,
      'checkpoint': checkpointSekarang,
      'jenis': jenis,
      'deskripsi': deskripsi,
      'waktu': FieldValue.serverTimestamp(),
      'status': 'Menunggu',
      'userId': user.uid,
      'email': user.email ?? '',
    });
  }

  // =========================
  // MENGELOLA LAPORAN JALUR
  // =========================

  Future<void> tinjauLaporan(String id) async {
    await _firestore
        .collection('trail_reports')
        .doc(id)
        .update({
      'status': 'Ditinjau',
    });
  }

  Future<void> hapusLaporan(String id) async {
    await _firestore
        .collection('trail_reports')
        .doc(id)
        .delete();
  }

  int get jumlahLaporanMenunggu {
    return daftarLaporan
        .where((item) => item.status == 'Menunggu')
        .length;
  }

  @override
  void dispose() {
    _laporanSubscription?.cancel();
    super.dispose();
  }
}

// =========================
// MODEL SOS REPORT
// =========================

class SosReport {
  final String id;
  final String namaPendaki;
  final String gunung;
  final String jalur;
  final int checkpoint;
  final DateTime waktu;
  String status;

  SosReport({
    required this.id,
    required this.namaPendaki,
    required this.gunung,
    required this.jalur,
    required this.checkpoint,
    required this.waktu,
    required this.status,
  });
}

// =========================
// MODEL TRAIL REPORT
// =========================

class TrailReport {
  final String id;
  final String namaPendaki;
  final String gunung;
  final String jalur;
  final int checkpoint;
  final String jenis;
  final String deskripsi;
  final DateTime waktu;
  final String status;

  TrailReport({
    required this.id,
    required this.namaPendaki,
    required this.gunung,
    required this.jalur,
    required this.checkpoint,
    required this.jenis,
    required this.deskripsi,
    required this.waktu,
    required this.status,
  });
}
