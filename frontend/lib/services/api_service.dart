import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'local_store.dart';
import 'offline_service.dart';

// Kegagalan memuat data, agar layar bisa membedakannya dari data kosong
class ApiException implements Exception {
  final String pesan;
  const ApiException(this.pesan);

  @override
  String toString() => pesan;
}

class ApiService {
  // Alamat server bisa diganti tanpa mengubah kode:
  // flutter run --dart-define=API_BASE_URL=http://192.168.1.5/elearning_qc_api/backend
  static const String _baseUrlKustom = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_baseUrlKustom.isNotEmpty) return _baseUrlKustom;
    if (!kIsWeb && Platform.isAndroid) {
      return 'http://10.0.2.2/elearning_qc_api/backend';
    } else {
      return 'http://127.0.0.1/elearning_qc_api/backend';
    }
  }

  static dynamic _safeJsonDecode(String body, {bool isList = false}) {
    if (body.isEmpty) {
      return isList
          ? []
          : {"status": "gagal", "pesan": "Response kosong dari server"};
    }
    try {
      return jsonDecode(body);
    } catch (e) {
      print('JSON DECODE ERROR: $e');
      print('BODY: $body');
      return isList
          ? []
          : {"status": "gagal", "pesan": "Format response tidak valid"};
    }
  }

  static const Duration _batasWaktu = Duration(seconds: 30);

  static Future<Map<String, dynamic>> _post(
      String path, Map<String, String> body) async {
    try {
      final response = await http
          .post(Uri.parse('$baseUrl/$path'), body: body)
          .timeout(_batasWaktu);
      return _safeJsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      print('POST $path ERROR: $e');
      return {"status": "gagal", "pesan": "Gagal terhubung ke server"};
    }
  }

  static Future<dynamic> _get(String path, Map<String, String> query) async {
    try {
      final uri = Uri.parse('$baseUrl/$path').replace(queryParameters: query);
      final response = await http.get(uri).timeout(_batasWaktu);
      return jsonDecode(response.body);
    } catch (e) {
      print('GET $path ERROR: $e');
      throw const ApiException('Gagal terhubung ke server');
    }
  }

  // Untuk endpoint yang membungkus hasilnya dalam {status, pesan, data}
  static Future<Map<String, dynamic>?> _getData(
      String path, Map<String, String> query) async {
    final hasil = await _get(path, query);
    if (hasil is Map<String, dynamic> && hasil['status'] == 'sukses') {
      return hasil['data'] as Map<String, dynamic>?;
    }
    throw ApiException(_pesanGagal(hasil));
  }

  static Future<List<Map<String, dynamic>>> _getDaftar(
      String path, Map<String, String> query) async {
    final hasil = await _get(path, query);
    if (hasil is List) return hasil.cast<Map<String, dynamic>>();
    throw ApiException(_pesanGagal(hasil));
  }

  static String _pesanGagal(dynamic hasil) =>
      (hasil is Map ? hasil['pesan']?.toString() : null) ?? 'Gagal memuat data';

  /// Muat dari server dan simpan salinannya. Saat koneksi gagal, kembalikan
  /// salinan terakhir, atau null jika belum ada.
  static Future<dynamic> _getDenganSalinan(
      String path, Map<String, String> query, String kunci,
      {bool Function(dynamic)? layakDisimpan}) async {
    try {
      final hasil = await _get(path, query);
      OfflineService.sedangOffline.value = false;
      if (layakDisimpan == null || layakDisimpan(hasil)) {
        await LocalStore.simpan(kunci, hasil);
      }
      return hasil;
    } on ApiException {
      OfflineService.sedangOffline.value = true;
      return LocalStore.baca(kunci);
    }
  }

  // Server mengirim daftar kosong saat databasenya bermasalah, jadi daftar
  // kosong tidak boleh menimpa salinan yang masih berisi
  static bool _berisi(dynamic hasil) => hasil is List && hasil.isNotEmpty;

  static List<dynamic> _sebagaiDaftar(dynamic hasil) =>
      hasil is List ? hasil : [];

  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    try {
      final uri = Uri.parse('$baseUrl/auth/login.php');
      final response = await http.post(uri, body: {
        'email': email,
        'kata_sandi': password,
      }).timeout(const Duration(seconds: 30));
      print('DEBUG LOGIN: ${response.body}');
      return _safeJsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      print('LOGIN ERROR: $e');
      return {"status": "gagal", "pesan": "Gagal terhubung ke server: $e"};
    }
  }

  static Future<Map<String, dynamic>> register(
      String nama, String email, String password) async {
    try {
      final uri = Uri.parse('$baseUrl/auth/register.php');
      final response = await http.post(uri, body: {
        'nama': nama,
        'email': email,
        'kata_sandi': password,
      }).timeout(const Duration(seconds: 30));
      print('DEBUG REGISTER: ${response.body}');
      return _safeJsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      print('REGISTER ERROR: $e');
      return {"status": "gagal", "pesan": "Gagal terhubung ke server: $e"};
    }
  }

  static Future<List<dynamic>> getKategori() async {
    return _sebagaiDaftar(await _getDenganSalinan(
        'kategori/get_kategori.php', {}, 'kategori',
        layakDisimpan: _berisi));
  }

  static Future<Map<String, dynamic>> tambahKategori(String nama) async {
    try {
      final uri = Uri.parse('$baseUrl/kategori/tambah_kategori.php');
      final response = await http.post(uri, body: {
        'nama_kategori': nama,
      }).timeout(const Duration(seconds: 30));
      print('DEBUG TAMBAH KATEGORI: ${response.body}');
      return _safeJsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      print('TAMBAH KATEGORI ERROR: $e');
      return {"status": "gagal", "pesan": "Gagal terhubung ke server: $e"};
    }
  }

  static Future<Map<String, dynamic>> updateKategori(
      int id, String nama) async {
    try {
      final uri = Uri.parse('$baseUrl/kategori/update_kategori.php');
      final response = await http.post(uri, body: {
        'id': id.toString(),
        'nama_kategori': nama,
      }).timeout(const Duration(seconds: 30));
      print('DEBUG UPDATE KATEGORI: ${response.body}');
      return _safeJsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      print('UPDATE KATEGORI ERROR: $e');
      return {"status": "gagal", "pesan": "Gagal terhubung ke server: $e"};
    }
  }

  static Future<Map<String, dynamic>> hapusKategori(int id) async {
    try {
      final uri = Uri.parse('$baseUrl/kategori/hapus_kategori.php');
      final response = await http.post(uri, body: {
        'id': id.toString(),
      }).timeout(const Duration(seconds: 30));
      print('DEBUG HAPUS KATEGORI: ${response.body}');
      return _safeJsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      print('HAPUS KATEGORI ERROR: $e');
      return {"status": "gagal", "pesan": "Gagal terhubung ke server: $e"};
    }
  }

  static Future<List<dynamic>> getKursus() async {
    return _sebagaiDaftar(await _getDenganSalinan(
        'kursus/get_kursus.php', {}, 'kursus',
        layakDisimpan: _berisi));
  }

  static Future<Map<String, dynamic>> getDetailKursus(int id) async {
    try {
      final uri = Uri.parse('$baseUrl/kursus/get_detail_kursus.php?id=$id');
      final response = await http.get(uri).timeout(const Duration(seconds: 30));
      print('DEBUG DETAIL KURSUS: ${response.body}');
      return _safeJsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      print('GET DETAIL KURSUS ERROR: $e');
      return {"status": "gagal", "pesan": "Gagal terhubung ke server: $e"};
    }
  }

  static Future<List<dynamic>> getKursusByKategori(int idKategori) async {
    try {
      final uri = Uri.parse(
          '$baseUrl/kursus/get_kursus_by_kategori.php?id_kategori=$idKategori');
      final response = await http.get(uri).timeout(const Duration(seconds: 30));
      print('DEBUG KURSUS BY KATEGORI: ${response.body}');
      return _safeJsonDecode(response.body, isList: true) as List<dynamic>;
    } catch (e) {
      print('GET KURSUS BY KATEGORI ERROR: $e');
      return [];
    }
  }

  static Future<List<dynamic>> getKategoriKursus(int idKursus) async {
    try {
      final uri = Uri.parse(
          '$baseUrl/kursus/get_kategori_kursus.php?id_kursus=$idKursus');
      final response = await http.get(uri).timeout(const Duration(seconds: 30));
      print('DEBUG KATEGORI KURSUS: ${response.body}');
      return _safeJsonDecode(response.body, isList: true) as List<dynamic>;
    } catch (e) {
      print('GET KATEGORI KURSUS ERROR: $e');
      return [];
    }
  }

  static Future<Map<String, dynamic>> tambahKursus({
    required String judul,
    required String deskripsi,
    required String tingkat,
    String? gambarUrl,
    String? warnaTema,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/kursus/tambah_kursus.php');
      final body = {
        'judul': judul,
        'deskripsi': deskripsi,
        'tingkat': tingkat,
      };
      if (gambarUrl != null) body['gambar_thumbnail'] = gambarUrl;
      if (warnaTema != null) body['warna_tema'] = warnaTema;

      final response =
          await http.post(uri, body: body).timeout(const Duration(seconds: 30));
      print('DEBUG TAMBAH KURSUS: ${response.body}');
      return _safeJsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      print('TAMBAH KURSUS ERROR: $e');
      return {"status": "gagal", "pesan": "Gagal terhubung ke server: $e"};
    }
  }

  static Future<Map<String, dynamic>> updateKursus({
    required int id,
    required String judul,
    required String deskripsi,
    required String tingkat,
    String? gambarUrl,
    String? warnaTema,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/kursus/update_kursus.php');
      final body = {
        'id': id.toString(),
        'judul': judul,
        'deskripsi': deskripsi,
        'tingkat': tingkat,
      };
      if (gambarUrl != null) body['gambar_thumbnail'] = gambarUrl;
      if (warnaTema != null) body['warna_tema'] = warnaTema;

      final response =
          await http.post(uri, body: body).timeout(const Duration(seconds: 30));
      print('DEBUG UPDATE KURSUS: ${response.body}');
      return _safeJsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      print('UPDATE KURSUS ERROR: $e');
      return {"status": "gagal", "pesan": "Gagal terhubung ke server: $e"};
    }
  }

  static Future<Map<String, dynamic>> hapusKursus(int id) async {
    try {
      final uri = Uri.parse('$baseUrl/kursus/hapus_kursus.php');
      final response = await http.post(uri, body: {
        'id': id.toString(),
      }).timeout(const Duration(seconds: 30));
      print('DEBUG HAPUS KURSUS: ${response.body}');
      return _safeJsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      print('HAPUS KURSUS ERROR: $e');
      return {"status": "gagal", "pesan": "Gagal terhubung ke server: $e"};
    }
  }

  static Future<Map<String, dynamic>> tambahKursusKategori(
      int idKursus, int idKategori) async {
    try {
      final uri = Uri.parse('$baseUrl/kursus/tambah_kursus_kategori.php');
      final response = await http.post(uri, body: {
        'id_kursus': idKursus.toString(),
        'id_kategori': idKategori.toString(),
      }).timeout(const Duration(seconds: 30));
      print('DEBUG TAMBAH KURSUS KATEGORI: ${response.body}');
      return _safeJsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      print('TAMBAH KURSUS KATEGORI ERROR: $e');
      return {"status": "gagal", "pesan": "Gagal terhubung ke server: $e"};
    }
  }

  static Future<Map<String, dynamic>> hapusKursusKategori(
      int idKursus, int idKategori) async {
    try {
      final uri = Uri.parse('$baseUrl/kursus/hapus_kursus_kategori.php');
      final response = await http.post(uri, body: {
        'id_kursus': idKursus.toString(),
        'id_kategori': idKategori.toString(),
      }).timeout(const Duration(seconds: 30));
      print('DEBUG HAPUS KURSUS KATEGORI: ${response.body}');
      return _safeJsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      print('HAPUS KURSUS KATEGORI ERROR: $e');
      return {"status": "gagal", "pesan": "Gagal terhubung ke server: $e"};
    }
  }

  static Future<List<dynamic>> getPelajaran(int idKursus) async {
    try {
      final hasil = _sebagaiDaftar(await _get(
          'pelajaran/get_pelajaran.php', {'id_kursus': '$idKursus'}));
      OfflineService.sedangOffline.value = false;
      await OfflineService.perbaruiPelajaran(idKursus, hasil);
      return hasil;
    } on ApiException {
      OfflineService.sedangOffline.value = true;
      return OfflineService.bacaPelajaran(idKursus);
    }
  }

  static Future<Map<String, dynamic>> getDetailPelajaran(int id) async {
    try {
      final uri =
          Uri.parse('$baseUrl/pelajaran/get_detail_pelajaran.php?id=$id');
      final response = await http.get(uri).timeout(const Duration(seconds: 30));
      print('DEBUG DETAIL PELAJARAN: ${response.body}');
      return _safeJsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      print('GET DETAIL PELAJARAN ERROR: $e');
      return {"status": "gagal", "pesan": "Gagal terhubung ke server: $e"};
    }
  }

  static Future<Map<String, dynamic>> tambahPelajaran({
    required int idKursus,
    required String judul,
    required String konten,
    required int urutan,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/pelajaran/tambah_pelajaran.php');
      final response = await http.post(uri, body: {
        'id_kursus': idKursus.toString(),
        'judul': judul,
        'konten': konten,
        'urutan': urutan.toString(),
      }).timeout(const Duration(seconds: 30));
      print('DEBUG TAMBAH PELAJARAN: ${response.body}');
      return _safeJsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      print('TAMBAH PELAJARAN ERROR: $e');
      return {"status": "gagal", "pesan": "Gagal terhubung ke server: $e"};
    }
  }

  static Future<Map<String, dynamic>> updatePelajaran({
    required int id,
    required String judul,
    required String konten,
    required int urutan,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/pelajaran/update_pelajaran.php');
      final response = await http.post(uri, body: {
        'id': id.toString(),
        'judul': judul,
        'konten': konten,
        'urutan': urutan.toString(),
      }).timeout(const Duration(seconds: 30));
      print('DEBUG UPDATE PELAJARAN: ${response.body}');
      return _safeJsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      print('UPDATE PELAJARAN ERROR: $e');
      return {"status": "gagal", "pesan": "Gagal terhubung ke server: $e"};
    }
  }

  static Future<Map<String, dynamic>> hapusPelajaran(int id) async {
    try {
      final uri = Uri.parse('$baseUrl/pelajaran/hapus_pelajaran.php');
      final response = await http.post(uri, body: {
        'id': id.toString(),
      }).timeout(const Duration(seconds: 30));
      print('DEBUG HAPUS PELAJARAN: ${response.body}');
      return _safeJsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      print('HAPUS PELAJARAN ERROR: $e');
      return {"status": "gagal", "pesan": "Gagal terhubung ke server: $e"};
    }
  }

  static Future<Map<String, dynamic>> daftarKursus(
      int idPengguna, int idKursus) async {
    try {
      final uri = Uri.parse('$baseUrl/pendaftaran/daftar.php');
      final response = await http.post(uri, body: {
        'id_pengguna': idPengguna.toString(),
        'id_kursus': idKursus.toString(),
      }).timeout(const Duration(seconds: 30));
      print('DEBUG DAFTAR KURSUS: ${response.body}');
      return _safeJsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      print('DAFTAR KURSUS ERROR: $e');
      return {"status": "gagal", "pesan": "Gagal terhubung ke server: $e"};
    }
  }

  static Future<Map<String, dynamic>> cekStatusPendaftaran(
      int idPengguna, int idKursus) async {
    final hasil = await _getDenganSalinan(
      'pendaftaran/cek_status.php',
      {'id_pengguna': '$idPengguna', 'id_kursus': '$idKursus'},
      'status_${idPengguna}_$idKursus',
    );
    return hasil is Map<String, dynamic>
        ? hasil
        : {"status": "gagal", "pesan": "Gagal terhubung ke server"};
  }

  static Future<List<dynamic>> getPendaftaran(int idPengguna) async {
    return _sebagaiDaftar(await _getDenganSalinan(
        'pendaftaran/get_pendaftaran.php',
        {'id_pengguna': '$idPengguna'},
        'pendaftaran_$idPengguna'));
  }

  static Future<Map<String, dynamic>> batalDaftar(int idPendaftaran) async {
    final respons =
        await _post('pendaftaran/batal_daftar.php', {'id': '$idPendaftaran'});
    if (respons['status'] == 'sukses') {
      await OfflineService.hapusDariAntrean(
          (p) => p['id_pendaftaran'] == idPendaftaran);
    }
    return respons;
  }

  static Future<Map<String, dynamic>> updateProfil(
      int id, String nama, String email, String? password) async {
    try {
      final uri = Uri.parse('$baseUrl/pengguna/update_profil.php');
      final body = {
        'id': id.toString(),
        'nama': nama,
        'email': email,
      };
      if (password != null && password.isNotEmpty) {
        body['password'] = password;
      }
      final response =
          await http.post(uri, body: body).timeout(const Duration(seconds: 30));
      print('DEBUG UPDATE PROFIL: ${response.body}');
      return _safeJsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      print('UPDATE PROFIL ERROR: $e');
      return {"status": "gagal", "pesan": "Gagal terhubung ke server: $e"};
    }
  }

  static Future<Map<String, dynamic>> getStatistik(int idPengguna) async {
    try {
      final uri = Uri.parse(
          '$baseUrl/pengguna/get_statistik.php?id_pengguna=$idPengguna');
      final response = await http.get(uri).timeout(const Duration(seconds: 30));
      print('DEBUG STATISTIK: ${response.body}');
      return _safeJsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      print('GET STATISTIK ERROR: $e');
      return {"status": "gagal", "kursus": 0, "selesai": 0, "ulasan": 0};
    }
  }

  static Future<Map<String, dynamic>> hapusAkun(int id) async {
    try {
      final uri = Uri.parse('$baseUrl/pengguna/hapus_akun.php');
      final response = await http.post(uri, body: {
        'id': id.toString(),
      }).timeout(const Duration(seconds: 30));
      print('DEBUG HAPUS AKUN: ${response.body}');
      return _safeJsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      print('HAPUS AKUN ERROR: $e');
      return {"status": "gagal", "pesan": "Gagal terhubung ke server: $e"};
    }
  }

  static Future<Map<String, dynamic>> uploadFoto(
      int idPengguna, File foto) async {
    try {
      final uri = Uri.parse('$baseUrl/pengguna/upload_foto.php');
      var request = http.MultipartRequest('POST', uri);
      request.fields['id'] = idPengguna.toString();
      request.files.add(await http.MultipartFile.fromPath('foto', foto.path));

      final streamedResponse =
          await request.send().timeout(const Duration(seconds: 60));
      final response = await http.Response.fromStream(streamedResponse);
      print('DEBUG UPLOAD FOTO: ${response.body}');
      return _safeJsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      print('UPLOAD FOTO ERROR: $e');
      return {"status": "gagal", "pesan": "Gagal upload foto: $e"};
    }
  }

  /// Kirim progres ke server. Tanpa koneksi, progres disimpan di perangkat dan
  /// dikirim lewat [kirimAntreanProgres].
  static Future<Map<String, dynamic>> updateProgres(
      int idPendaftaran, int idPelajaran, String status) async {
    if (await _kirimProgres(idPendaftaran, idPelajaran, status)) {
      return {"status": "sukses", "pesan": "Progres diperbarui"};
    }
    await OfflineService.antrekanProgres(idPendaftaran, idPelajaran, status);
    return {"status": "sukses", "pesan": "Progres disimpan di perangkat"};
  }

  static Future<bool> _kirimProgres(
      int idPendaftaran, int idPelajaran, String status) async {
    final respons = await _post('progres/update_progres.php', {
      'id_pendaftaran': '$idPendaftaran',
      'id_pelajaran': '$idPelajaran',
      'status': status,
    });
    return respons['status'] == 'sukses';
  }

  static Future<void> kirimAntreanProgres() async {
    for (final p in await OfflineService.bacaAntrean()) {
      final terkirim = await _kirimProgres(
          p['id_pendaftaran'], p['id_pelajaran'], p['status']);
      if (!terkirim) return;
      await OfflineService.hapusDariAntrean((a) =>
          a['id_pendaftaran'] == p['id_pendaftaran'] &&
          a['id_pelajaran'] == p['id_pelajaran'] &&
          a['status'] == p['status']);
    }
  }

  static Future<List<dynamic>> getProgres(int idPendaftaran) async {
    await kirimAntreanProgres();
    final hasil = _sebagaiDaftar(await _getDenganSalinan(
        'progres/get_progres.php',
        {'id_pendaftaran': '$idPendaftaran'},
        'progres_$idPendaftaran'));
    return OfflineService.gabungkanAntrean(idPendaftaran, hasil);
  }

  static Future<Map<String, dynamic>> hapusProgres(int id) async {
    try {
      final uri = Uri.parse('$baseUrl/progres/hapus_progres.php');
      final response = await http.post(uri, body: {
        'id': id.toString(),
      }).timeout(const Duration(seconds: 30));
      print('DEBUG HAPUS PROGRES: ${response.body}');
      return _safeJsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      print('HAPUS PROGRES ERROR: $e');
      return {"status": "gagal", "pesan": "Gagal terhubung ke server: $e"};
    }
  }

  static Future<Map<String, dynamic>> resetProgres(int idPendaftaran) async {
    final respons = await _post(
        'progres/reset_progres.php', {'id_pendaftaran': '$idPendaftaran'});
    if (respons['status'] == 'sukses') {
      await OfflineService.hapusDariAntrean(
          (p) => p['id_pendaftaran'] == idPendaftaran);
    }
    return respons;
  }

  static Future<Map<String, dynamic>> tambahUlasan(
      int idPengguna, int idKursus, int rating, String komentar) async {
    try {
      final uri = Uri.parse('$baseUrl/ulasan/tambah_ulasan.php');
      final response = await http.post(uri, body: {
        'id_pengguna': idPengguna.toString(),
        'id_kursus': idKursus.toString(),
        'rating': rating.toString(),
        'komentar': komentar,
      }).timeout(const Duration(seconds: 30));
      print('DEBUG TAMBAH ULASAN: ${response.body}');
      return _safeJsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      print('TAMBAH ULASAN ERROR: $e');
      return {"status": "gagal", "pesan": "Gagal terhubung ke server: $e"};
    }
  }

  static Future<List<dynamic>> getUlasan(int idKursus) async {
    try {
      final uri =
          Uri.parse('$baseUrl/ulasan/get_ulasan.php?id_kursus=$idKursus');
      final response = await http.get(uri).timeout(const Duration(seconds: 30));
      print('DEBUG GET ULASAN: ${response.body}');
      return _safeJsonDecode(response.body, isList: true) as List<dynamic>;
    } catch (e) {
      print('GET ULASAN ERROR: $e');
      return [];
    }
  }

  static Future<Map<String, dynamic>> updateUlasan(
      int id, int rating, String komentar) async {
    try {
      final uri = Uri.parse('$baseUrl/ulasan/update_ulasan.php');
      final response = await http.post(uri, body: {
        'id': id.toString(),
        'rating': rating.toString(),
        'komentar': komentar,
      }).timeout(const Duration(seconds: 30));
      print('DEBUG UPDATE ULASAN: ${response.body}');
      return _safeJsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      print('UPDATE ULASAN ERROR: $e');
      return {"status": "gagal", "pesan": "Gagal terhubung ke server: $e"};
    }
  }

  static Future<Map<String, dynamic>> hapusUlasan(int id) async {
    try {
      final uri = Uri.parse('$baseUrl/ulasan/hapus_ulasan.php');
      final response = await http.post(uri, body: {
        'id': id.toString(),
      }).timeout(const Duration(seconds: 30));
      print('DEBUG HAPUS ULASAN: ${response.body}');
      return _safeJsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      print('HAPUS ULASAN ERROR: $e');
      return {"status": "gagal", "pesan": "Gagal terhubung ke server: $e"};
    }
  }

  // Bernilai null jika kursus belum memiliki quiz
  static Future<Map<String, dynamic>?> getQuiz(int idKursus, int idPengguna) {
    return _getData('quiz/get_quiz.php', {
      'id_kursus': '$idKursus',
      'id_pengguna': '$idPengguna',
    });
  }

  static Future<Map<String, dynamic>> submitQuiz(
      int idQuiz, int idPengguna, Map<int, String> jawaban) {
    return _post('quiz/submit_quiz.php', {
      'id_quiz': '$idQuiz',
      'id_pengguna': '$idPengguna',
      'jawaban': jsonEncode(jawaban.map((id, opsi) => MapEntry('$id', opsi))),
    });
  }

  static Future<List<Map<String, dynamic>>> getRiwayatQuiz(int idPengguna) {
    return _getDaftar('quiz/get_riwayat.php', {'id_pengguna': '$idPengguna'});
  }

  // Berisi 'syarat' dan 'sertifikat' (null jika belum diterbitkan)
  static Future<Map<String, dynamic>?> getStatusSertifikat(
      int idKursus, int idPengguna) {
    return _getData('sertifikat/cek_sertifikat.php', {
      'id_kursus': '$idKursus',
      'id_pengguna': '$idPengguna',
    });
  }

  static Future<Map<String, dynamic>> klaimSertifikat(
      int idKursus, int idPengguna) {
    return _post('sertifikat/klaim_sertifikat.php', {
      'id_kursus': '$idKursus',
      'id_pengguna': '$idPengguna',
    });
  }

  static Future<List<Map<String, dynamic>>> getSertifikat(int idPengguna) {
    return _getDaftar(
        'sertifikat/get_sertifikat.php', {'id_pengguna': '$idPengguna'});
  }

  static Future<Map<String, dynamic>?> verifikasiSertifikat(String kode) {
    return _getData('sertifikat/verifikasi.php', {'kode': kode});
  }

  static Future<List<Map<String, dynamic>>> getBookmark(int idPengguna) {
    return _getDaftar(
        'bookmark/get_bookmark.php', {'id_pengguna': '$idPengguna'});
  }

  // Tanpa idPelajaran, yang ditandai adalah kursusnya
  static Future<Map<String, dynamic>> toggleBookmark(
      int idPengguna, int idKursus,
      {int? idPelajaran}) {
    return _post('bookmark/toggle_bookmark.php', {
      'id_pengguna': '$idPengguna',
      'id_kursus': '$idKursus',
      if (idPelajaran != null) 'id_pelajaran': '$idPelajaran',
    });
  }

  static Future<List<Map<String, dynamic>>> getCatatan(int idPengguna,
      {int? idPelajaran}) {
    return _getDaftar('catatan/get_catatan.php', {
      'id_pengguna': '$idPengguna',
      if (idPelajaran != null) 'id_pelajaran': '$idPelajaran',
    });
  }

  static Future<Map<String, dynamic>> tambahCatatan(
      int idPengguna, int idPelajaran, String isi) {
    return _post('catatan/tambah_catatan.php', {
      'id_pengguna': '$idPengguna',
      'id_pelajaran': '$idPelajaran',
      'isi': isi,
    });
  }

  static Future<Map<String, dynamic>> updateCatatan(
      int id, int idPengguna, String isi) {
    return _post('catatan/update_catatan.php', {
      'id': '$id',
      'id_pengguna': '$idPengguna',
      'isi': isi,
    });
  }

  static Future<Map<String, dynamic>> hapusCatatan(int id, int idPengguna) {
    return _post('catatan/hapus_catatan.php', {
      'id': '$id',
      'id_pengguna': '$idPengguna',
    });
  }
}
