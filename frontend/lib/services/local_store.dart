import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Penyimpanan JSON sederhana di perangkat.
class LocalStore {
  static Future<void> simpan(String kunci, Object nilai) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(kunci, jsonEncode(nilai));
  }

  static Future<dynamic> baca(String kunci) async {
    final prefs = await SharedPreferences.getInstance();
    final isi = prefs.getString(kunci);
    return isi == null ? null : jsonDecode(isi);
  }

  static Future<bool> ada(String kunci) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(kunci);
  }

  static Future<void> hapus(String kunci) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(kunci);
  }
}
