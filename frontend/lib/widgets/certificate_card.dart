import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../utils/tanggal.dart';

/// Pratinjau sertifikat dengan proporsi A4 mendatar. Isinya diskalakan
/// mengikuti lebar layar. Versi PDF ada di services/certificate_pdf.dart.
class CertificateCard extends StatelessWidget {
  static const _ukuran = Size(842, 595);
  static const _ungu = Color(0xFF4A00E0);

  final Map<String, dynamic> sertifikat;
  const CertificateCard({super.key, required this.sertifikat});

  @override
  Widget build(BuildContext context) {
    final skor = sertifikat['skor_quiz'];

    // Kartu ini berukuran tetap seperti gambar, jadi teksnya tidak mengikuti
    // pengaturan ukuran huruf perangkat
    return MediaQuery.withNoTextScaling(
      child: AspectRatio(
        aspectRatio: _ukuran.aspectRatio,
        child: FittedBox(
          child: Container(
            width: _ukuran.width,
            height: _ukuran.height,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppColors.border, width: 2),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 56, vertical: 36),
              decoration:
                  BoxDecoration(border: Border.all(color: _ungu, width: 3)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('E-Learning Quantum Computing',
                      style: TextStyle(color: _ungu, fontSize: 18)),
                  const Text(
                    'Sertifikat Penyelesaian',
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text('Diberikan kepada',
                      style:
                          TextStyle(color: AppColors.textMuted, fontSize: 17)),
                  Text(
                    '${sertifikat['nama_penerima']}',
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _ungu,
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text('atas penyelesaian kursus',
                      style:
                          TextStyle(color: AppColors.textMuted, fontSize: 17)),
                  Text(
                    '${sertifikat['judul_kursus']}',
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.text,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Divider(color: AppColors.border),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _keterangan('Tanggal terbit',
                          formatTanggal(sertifikat['diterbitkan_pada'])),
                      if (skor != null) _keterangan('Skor quiz', '$skor'),
                      _keterangan('Kode verifikasi', '${sertifikat['kode']}'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _keterangan(String label, String nilai) {
    return Flexible(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 14)),
          Text(
            nilai,
            style: const TextStyle(
              color: AppColors.text,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
