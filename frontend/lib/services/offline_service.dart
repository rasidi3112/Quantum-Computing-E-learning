import 'package:flutter/foundation.dart';
import 'local_store.dart';

/// Data yang disimpan di perangkat supaya kursus bisa dipelajari tanpa koneksi.
///
/// Daftar kursus dan progres disimpan otomatis setiap kali berhasil dimuat.
/// Isi pelajaran hanya disimpan untuk kursus yang diunduh pengguna.
class OfflineService {
  static const _unduhan = 'unduhan';
  static const _antrean = 'antrean_progres';

  /// Bernilai true setelah permintaan ke server gagal karena koneksi.
  static final ValueNotifier<bool> sedangOffline = ValueNotifier(false);

  static String _kunciPelajaran(int idKursus) => 'pelajaran_$idKursus';

  // --- Unduhan kursus ---

  static Future<List<Map<String, dynamic>>> daftarUnduhan() async {
    final data = await LocalStore.baca(_unduhan) as List<dynamic>? ?? [];
    return data.cast<Map<String, dynamic>>();
  }

  static Future<bool> sudahDiunduh(int idKursus) =>
      LocalStore.ada(_kunciPelajaran(idKursus));

  static Future<void> simpanKursus(
      Map<String, dynamic> kursus, List<dynamic> pelajaran) async {
    final id = kursus['id'].toString();
    final daftar = await daftarUnduhan();
    daftar.removeWhere((k) => k['id'].toString() == id);
    await LocalStore.simpan(_kunciPelajaran(int.parse(id)), pelajaran);
    await LocalStore.simpan(_unduhan, [kursus, ...daftar]);
  }

  static Future<void> hapusKursus(int idKursus) async {
    final daftar = await daftarUnduhan();
    daftar.removeWhere((k) => k['id'].toString() == '$idKursus');
    await LocalStore.simpan(_unduhan, daftar);
    await LocalStore.hapus(_kunciPelajaran(idKursus));
  }

  static Future<List<dynamic>> bacaPelajaran(int idKursus) async =>
      await LocalStore.baca(_kunciPelajaran(idKursus)) as List<dynamic>? ?? [];

  /// Perbarui salinan materi jika kursusnya memang diunduh.
  static Future<void> perbaruiPelajaran(
      int idKursus, List<dynamic> pelajaran) async {
    if (pelajaran.isNotEmpty && await sudahDiunduh(idKursus)) {
      await LocalStore.simpan(_kunciPelajaran(idKursus), pelajaran);
    }
  }

  // --- Antrean progres ---

  static Future<List<Map<String, dynamic>>> bacaAntrean() async {
    final data = await LocalStore.baca(_antrean) as List<dynamic>? ?? [];
    return data.cast<Map<String, dynamic>>();
  }

  static Future<void> antrekanProgres(
      int idPendaftaran, int idPelajaran, String status) async {
    final antrean = await bacaAntrean();
    final lama = antrean.indexWhere((p) =>
        p['id_pendaftaran'] == idPendaftaran &&
        p['id_pelajaran'] == idPelajaran);
    if (lama >= 0) {
      // Membuka ulang pelajaran tidak membatalkan status selesai
      if (antrean[lama]['status'] == 'selesai') return;
      antrean.removeAt(lama);
    }
    antrean.add({
      'id_pendaftaran': idPendaftaran,
      'id_pelajaran': idPelajaran,
      'status': status,
    });
    await LocalStore.simpan(_antrean, antrean);
  }

  static Future<void> hapusDariAntrean(
      bool Function(Map<String, dynamic>) cocok) async {
    final antrean = await bacaAntrean();
    antrean.removeWhere(cocok);
    await LocalStore.simpan(_antrean, antrean);
  }

  /// Gabungkan progres tersimpan dengan perubahan yang belum terkirim.
  static Future<List<dynamic>> gabungkanAntrean(
      int idPendaftaran, List<dynamic> progres) async {
    final hasil = {
      for (final p in progres)
        p['id_pelajaran'].toString(): Map<String, dynamic>.from(p)
    };
    for (final p in await bacaAntrean()) {
      if (p['id_pendaftaran'] != idPendaftaran) continue;
      final id = p['id_pelajaran'].toString();
      if (hasil[id]?['status'] == 'selesai') continue;
      hasil[id] = {...?hasil[id], ...p};
    }
    return hasil.values.toList();
  }
}
