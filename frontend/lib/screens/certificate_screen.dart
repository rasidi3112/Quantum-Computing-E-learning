import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';
import '../services/api_service.dart';
import '../services/certificate_pdf.dart';
import '../theme/app_colors.dart';
import '../widgets/certificate_card.dart';
import '../widgets/custom_notification.dart';
import '../widgets/state_view.dart';

/// Sertifikat sebuah kursus: daftar syarat jika belum terbit, atau
/// sertifikatnya jika sudah.
class CertificateScreen extends StatefulWidget {
  final int idKursus;
  final int idPengguna;

  /// Diisi jika sertifikat sudah dimuat sebelumnya, misalnya dari daftar.
  final Map<String, dynamic>? sertifikat;

  const CertificateScreen({
    super.key,
    required this.idKursus,
    required this.idPengguna,
    this.sertifikat,
  });

  @override
  State<CertificateScreen> createState() => _CertificateScreenState();
}

class _CertificateScreenState extends State<CertificateScreen> {
  late Map<String, dynamic>? _sertifikat = widget.sertifikat;
  Map<String, dynamic>? _syarat;
  String? _pesanGagal;
  bool _memproses = false;

  @override
  void initState() {
    super.initState();
    if (_sertifikat == null) _muat();
  }

  Future<void> _muat() async {
    setState(() {
      _pesanGagal = null;
      _syarat = null;
    });
    try {
      final data = await ApiService.getStatusSertifikat(
          widget.idKursus, widget.idPengguna);
      if (!mounted) return;
      setState(() {
        _syarat = data?['syarat'] as Map<String, dynamic>?;
        _sertifikat = data?['sertifikat'] as Map<String, dynamic>?;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _pesanGagal = e.pesan);
    }
  }

  Future<void> _klaim() async {
    setState(() => _memproses = true);
    final respons =
        await ApiService.klaimSertifikat(widget.idKursus, widget.idPengguna);
    if (!mounted) return;
    setState(() {
      _memproses = false;
      if (respons['status'] == 'sukses') {
        _sertifikat = respons['data'] as Map<String, dynamic>;
      }
    });
    CustomNotification.show(context, respons['pesan'] ?? '',
        isError: respons['status'] != 'sukses');
  }

  Future<void> _bagikan() async {
    setState(() => _memproses = true);
    try {
      final pdf = await buatPdfSertifikat(_sertifikat!);
      await Printing.sharePdf(
          bytes: pdf, filename: 'sertifikat-${_sertifikat!['kode']}.pdf');
    } catch (e) {
      if (mounted) {
        CustomNotification.show(context, 'PDF gagal dibuat', isError: true);
      }
    } finally {
      if (mounted) setState(() => _memproses = false);
    }
  }

  Future<void> _salinKode() async {
    await Clipboard.setData(ClipboardData(text: '${_sertifikat!['kode']}'));
    if (mounted) CustomNotification.show(context, 'Kode verifikasi disalin');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Sertifikat'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(child: _buildIsi()),
    );
  }

  Widget _buildIsi() {
    if (_pesanGagal != null) {
      return StateView.gagal(pesan: _pesanGagal!, onAksi: _muat);
    }
    if (_sertifikat != null) return _buildSertifikat();
    if (_syarat != null) return _buildSyarat(_syarat!);
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildSertifikat() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        CertificateCard(sertifikat: _sertifikat!),
        const SizedBox(height: 24),
        PrimaryButton(
          label: 'Simpan atau Bagikan PDF',
          icon: Icons.ios_share_rounded,
          loading: _memproses,
          onPressed: _bagikan,
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: _salinKode,
          icon: const Icon(Icons.copy_rounded, size: 18),
          label: const Text('Salin kode verifikasi'),
        ),
      ],
    );
  }

  Widget _buildSyarat(Map<String, dynamic> syarat) {
    final total = parseId(syarat['total_pelajaran']);
    final selesai = parseId(syarat['pelajaran_selesai']);
    final adaQuiz = syarat['ada_quiz'] == true;
    final skor = syarat['skor_quiz'];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Syarat sertifikat',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 16),
              _buildButir(
                terpenuhi: total > 0 && selesai >= total,
                judul: 'Selesaikan semua pelajaran',
                keterangan: '$selesai dari $total selesai',
              ),
              if (adaQuiz)
                _buildButir(
                  terpenuhi: syarat['quiz_lulus'] == true,
                  judul: 'Lulus quiz dengan nilai minimal '
                      '${syarat['nilai_lulus']}',
                  keterangan: skor == null
                      ? 'Belum dikerjakan'
                      : 'Skor terbaik Anda $skor',
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          label: 'Terbitkan Sertifikat',
          loading: _memproses,
          onPressed: syarat['layak'] == true ? _klaim : null,
        ),
        const SizedBox(height: 12),
        const Text(
          'Nama pada sertifikat diambil dari profil Anda dan tidak bisa diubah '
          'setelah diterbitkan.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildButir({
    required bool terpenuhi,
    required String judul,
    required String keterangan,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            terpenuhi
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked,
            color: terpenuhi ? AppColors.success : AppColors.textMuted,
            semanticLabel: terpenuhi ? 'Terpenuhi' : 'Belum terpenuhi',
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(judul,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, color: AppColors.text)),
                const SizedBox(height: 2),
                Text(keterangan,
                    style: const TextStyle(color: AppColors.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
