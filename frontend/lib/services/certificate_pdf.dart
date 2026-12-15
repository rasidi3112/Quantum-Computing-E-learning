import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../utils/tanggal.dart';

/// Buat sertifikat ukuran A4 mendatar. Tata letaknya mengikuti CertificateCard.
Future<Uint8List> buatPdfSertifikat(Map<String, dynamic> sertifikat) {
  final ungu = PdfColor.fromHex('#4A00E0');
  final teks = PdfColor.fromHex('#1E293B');
  final redup = PdfColor.fromHex('#64748B');
  final skor = sertifikat['skor_quiz'];

  final dokumen = pw.Document(
    title: 'Sertifikat ${sertifikat['judul_kursus']}',
    author: 'E-Learning Quantum Computing',
  );

  dokumen.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4.landscape,
      margin: const pw.EdgeInsets.all(28),
      build: (context) => pw.Container(
        width: double.infinity,
        height: double.infinity,
        padding: const pw.EdgeInsets.symmetric(horizontal: 56, vertical: 36),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: ungu, width: 3),
        ),
        child: pw.Column(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('E-Learning Quantum Computing',
                style: pw.TextStyle(color: ungu, fontSize: 16)),
            pw.Text(
              'Sertifikat Penyelesaian',
              style: pw.TextStyle(
                  color: teks, fontSize: 38, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text('Diberikan kepada',
                style: pw.TextStyle(color: redup, fontSize: 14)),
            pw.Text(
              '${sertifikat['nama_penerima']}',
              textAlign: pw.TextAlign.center,
              maxLines: 2,
              style: pw.TextStyle(
                  color: ungu, fontSize: 32, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text('atas penyelesaian kursus',
                style: pw.TextStyle(color: redup, fontSize: 14)),
            pw.Text(
              '${sertifikat['judul_kursus']}',
              textAlign: pw.TextAlign.center,
              maxLines: 2,
              style: pw.TextStyle(
                  color: teks, fontSize: 22, fontWeight: pw.FontWeight.bold),
            ),
            pw.Divider(color: PdfColor.fromHex('#E2E8F0')),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                _keterangan('Tanggal terbit',
                    formatTanggal(sertifikat['diterbitkan_pada']), redup, teks),
                if (skor != null)
                  _keterangan('Skor quiz', '$skor', redup, teks),
                _keterangan(
                    'Kode verifikasi', '${sertifikat['kode']}', redup, teks),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return dokumen.save();
}

pw.Widget _keterangan(
    String label, String nilai, PdfColor redup, PdfColor teks) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(label, style: pw.TextStyle(color: redup, fontSize: 11)),
      pw.SizedBox(height: 3),
      pw.Text(
        nilai,
        style: pw.TextStyle(
            color: teks, fontSize: 13, fontWeight: pw.FontWeight.bold),
      ),
    ],
  );
}
