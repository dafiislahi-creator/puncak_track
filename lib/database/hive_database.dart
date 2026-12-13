
import 'package:hive_flutter/hive_flutter.dart';

class HiveDatabase {
  static Box get trekHistoryBox => Hive.box('trek_history');
  static Box get checkpointsBox => Hive.box('checkpoints');
  static Box get sessionBox => Hive.box('active_session');

  // Riwayat pendakian
  static Future<void> simpanRiwayat(
    Map<String, dynamic> data,
  ) async {
    await trekHistoryBox.add(data);
  }

  static List<Map<String, dynamic>> ambilRiwayat() {
    return trekHistoryBox.values
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  // Checkpoint berdasarkan ID sesi
  static Future<void> simpanCheckpoint(
    String sesiId,
    Map<String, dynamic> data,
  ) async {
    await checkpointsBox.put(sesiId, data);
  }

  static Map<String, dynamic>? ambilCheckpoint(String sesiId) {
    final data = checkpointsBox.get(sesiId);
    if (data == null) return null;
    return Map<String, dynamic>.from(data);
  }

  // Menyimpan sesi pendakian aktif
  static Future<void> simpanSesiAktif(
    Map<String, dynamic> data,
  ) async {
    await sessionBox.put('current', data);
  }

  // Mengambil sesi pendakian aktif
  static Map<String, dynamic>? ambilSesiAktif() {
    final data = sessionBox.get('current');
    if (data == null) return null;
    return Map<String, dynamic>.from(data);
  }

  // Menghapus sesi aktif setelah pendakian diakhiri
  static Future<void> hapusSesiAktif() async {
    await sessionBox.delete('current');
  }
}
