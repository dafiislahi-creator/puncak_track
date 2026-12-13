
import 'package:cloud_firestore/cloud_firestore.dart';

class MountainService {
  MountainService._internal();

  static final MountainService instance =
      MountainService._internal();

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // Referensi koleksi gunung
  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('mountains');

  // =========================
  // READ - MEMANTAU DATA GUNUNG
  // =========================

  Stream<QuerySnapshot<Map<String, dynamic>>> pantauGunung() {
    return _collection.orderBy('nama').snapshots();
  }

  // =========================
  // CREATE - TAMBAH GUNUNG
  // =========================

  Future<void> tambahGunung({
    required String nama,
    required String lokasi,
    required String ketinggian,
    required String rating,
    required bool isOpen,
    required String cuaca,
    required String updateCuaca,
    required List<Map<String, dynamic>> jalur,
  }) async {
    await _collection.add({
      'nama': nama,
      'lokasi': lokasi,
      'ketinggian': ketinggian,
      'rating': rating,
      'isOpen': isOpen,
      'cuaca': cuaca,
      'updateCuaca': updateCuaca,
      'jalur': jalur,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // =========================
  // UPDATE - EDIT GUNUNG
  // =========================

  Future<void> ubahGunung({
    required String id,
    required String nama,
    required String lokasi,
    required String ketinggian,
    required String rating,
    required bool isOpen,
    required String cuaca,
    required String updateCuaca,
    required List<Map<String, dynamic>> jalur,
  }) async {
    await _collection.doc(id).update({
      'nama': nama,
      'lokasi': lokasi,
      'ketinggian': ketinggian,
      'rating': rating,
      'isOpen': isOpen,
      'cuaca': cuaca,
      'updateCuaca': updateCuaca,
      'jalur': jalur,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // =========================
  // DELETE - HAPUS GUNUNG
  // =========================

  Future<void> hapusGunung(String id) async {
    await _collection.doc(id).delete();
  }
}
