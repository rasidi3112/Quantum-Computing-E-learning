import 'dart:convert';

import 'package:elearning_qc_app/services/api_service.dart';
import 'package:elearning_qc_app/services/offline_service.dart';
import 'package:elearning_qc_app/services/session_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Server tiruan yang koneksinya bisa diputus.
class ServerTiruan {
  bool online = true;
  Map<String, dynamic> jawaban = {};
  final List<Map<String, String>> progresDiterima = [];

  Future<T> jalankan<T>(Future<T> Function() aksi) {
    return http.runWithClient(aksi, () {
      return MockClient((request) async {
        if (!online) throw http.ClientException('tidak ada koneksi');
        final nama = request.url.pathSegments.last;
        if (nama == 'update_progres.php') {
          progresDiterima.add(request.bodyFields);
          return http.Response('{"status":"sukses"}', 200);
        }
        return http.Response(jsonEncode(jawaban[nama] ?? []), 200);
      });
    });
  }
}

void main() {
  late ServerTiruan server;
  const kursus = {'id': 3, 'judul': 'Kursus Uji'};
  const materi = [
    {'id': 10, 'judul': 'Satu', 'konten_teks': 'isi'},
  ];

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    server = ServerTiruan();
    OfflineService.sedangOffline.value = false;
  });

  test('sesi disimpan tanpa kata sandi dan hilang setelah keluar', () async {
    await SessionService.simpan({'id': 1, 'nama': 'A', 'kata_sandi': 'x'});
    expect(await SessionService.baca(), {'id': 1, 'nama': 'A'});
    await SessionService.hapus();
    expect(await SessionService.baca(), isNull);
  });

  test('materi hanya tersedia offline jika diunduh', () async {
    server.jawaban['get_pelajaran.php'] = materi;
    await server.jalankan(() => ApiService.getPelajaran(3));
    server.online = false;
    expect(await server.jalankan(() => ApiService.getPelajaran(3)), isEmpty);
    expect(OfflineService.sedangOffline.value, isTrue);

    await OfflineService.simpanKursus(kursus, materi);
    expect(await server.jalankan(() => ApiService.getPelajaran(3)), materi);
    expect(
        (await OfflineService.daftarUnduhan()).single['judul'], 'Kursus Uji');

    await OfflineService.hapusKursus(3);
    expect(await server.jalankan(() => ApiService.getPelajaran(3)), isEmpty);
    expect(await OfflineService.daftarUnduhan(), isEmpty);
  });

  test('daftar kosong dari server tidak menimpa salinan kursus', () async {
    server.jawaban['get_kursus.php'] = [kursus];
    await server.jalankan(ApiService.getKursus);
    server.jawaban['get_kursus.php'] = [];
    await server.jalankan(ApiService.getKursus);
    server.online = false;
    expect(await server.jalankan(ApiService.getKursus), [kursus]);
  });

  test('progres offline tampil, lalu terkirim sekali saat online', () async {
    server.jawaban['get_progres.php'] = [
      {'id_pelajaran': 10, 'status': 'sedang_dipelajari'},
    ];
    await server.jalankan(() => ApiService.getProgres(7));

    server.online = false;
    await server.jalankan(() async {
      await ApiService.updateProgres(7, 10, 'selesai');
      // Membuka ulang pelajaran tidak boleh membatalkan status selesai
      await ApiService.updateProgres(7, 10, 'sedang_dipelajari');
      await ApiService.updateProgres(7, 11, 'sedang_dipelajari');
      final progres = await ApiService.getProgres(7);
      expect({for (final p in progres) p['id_pelajaran']: p['status']},
          {10: 'selesai', 11: 'sedang_dipelajari'});
    });
    expect(server.progresDiterima, isEmpty);

    server.online = true;
    await server.jalankan(ApiService.kirimAntreanProgres);
    await server.jalankan(ApiService.kirimAntreanProgres);
    expect(server.progresDiterima.map((p) => p['status']),
        ['selesai', 'sedang_dipelajari']);
    expect(await OfflineService.bacaAntrean(), isEmpty);
  });

  test('reset progres membuang antrean pendaftaran itu saja', () async {
    server.online = false;
    await server.jalankan(() async {
      await ApiService.updateProgres(7, 10, 'selesai');
      await ApiService.updateProgres(8, 20, 'selesai');
    });
    server.online = true;
    server.jawaban['reset_progres.php'] = {'status': 'sukses'};
    await server.jalankan(() => ApiService.resetProgres(7));
    expect((await OfflineService.bacaAntrean()).single['id_pendaftaran'], 8);
  });
}
