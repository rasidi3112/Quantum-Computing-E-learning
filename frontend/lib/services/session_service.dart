import 'local_store.dart';

/// Menyimpan profil pengguna yang sedang masuk agar tidak perlu login ulang.
/// Kata sandi tidak pernah disimpan.
class SessionService {
  static const _kunci = 'sesi_pengguna';

  static Future<void> simpan(Map<String, dynamic> pengguna) =>
      LocalStore.simpan(_kunci, {...pengguna}..remove('kata_sandi'));

  static Future<Map<String, dynamic>?> baca() async =>
      await LocalStore.baca(_kunci) as Map<String, dynamic>?;

  static Future<void> hapus() => LocalStore.hapus(_kunci);
}
