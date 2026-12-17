import 'dart:convert';

import 'package:elearning_qc_app/services/certificate_pdf.dart';
import 'package:elearning_qc_app/utils/tanggal.dart';
import 'package:elearning_qc_app/widgets/certificate_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _sertifikat = {
  'kode': 'QC-2026-0A1B2C3D4E',
  'nama_penerima': 'Muhammad Abdurrahman Al-Farisi Kusumawardhana',
  'judul_kursus': 'Quantum Optimization & QAOA',
  'skor_quiz': 80,
  'diterbitkan_pada': '2026-12-23 05:02:10',
};

void main() {
  test('tanggal ditulis dalam bahasa Indonesia', () {
    expect(formatTanggal('2026-12-23 05:02:10'), '23 Desember 2026');
    expect(formatTanggal(null), '-');
  });

  test('PDF dibuat satu halaman, dengan atau tanpa skor quiz', () async {
    for (final data in [
      _sertifikat,
      {..._sertifikat, 'skor_quiz': null},
    ]) {
      final isi = latin1.decode(await buatPdfSertifikat(data));
      expect(isi.startsWith('%PDF'), isTrue);
      expect(RegExp(r'/Type\s*/Page\b').allMatches(isi).length, 1);
    }
  });

  testWidgets('nama panjang dan huruf besar tidak membuat pratinjau meluap',
      (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const MaterialApp(
      home: Center(
        child: SizedBox(
          width: 340,
          child: CertificateCard(sertifikat: _sertifikat),
        ),
      ),
    ));
    expect(tester.takeException(), isNull);
    expect(find.text('23 Desember 2026'), findsOneWidget);
  });
}
