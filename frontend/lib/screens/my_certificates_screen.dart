import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import '../utils/tanggal.dart';
import '../widgets/state_view.dart';
import 'certificate_screen.dart';

class MyCertificatesScreen extends StatefulWidget {
  final int idPengguna;
  const MyCertificatesScreen({super.key, required this.idPengguna});

  @override
  State<MyCertificatesScreen> createState() => _MyCertificatesScreenState();
}

class _MyCertificatesScreenState extends State<MyCertificatesScreen> {
  List<Map<String, dynamic>>? _sertifikat;
  String? _pesanGagal;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() => _pesanGagal = null);
    try {
      final data = await ApiService.getSertifikat(widget.idPengguna);
      if (mounted) setState(() => _sertifikat = data);
    } on ApiException catch (e) {
      if (mounted) setState(() => _pesanGagal = e.pesan);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Sertifikat Saya'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Verifikasi kode sertifikat',
            icon: const Icon(Icons.verified_outlined),
            onPressed: () => showDialog(
              context: context,
              builder: (context) => const _VerifikasiDialog(),
            ),
          ),
        ],
      ),
      body: SafeArea(child: _buildIsi()),
    );
  }

  Widget _buildIsi() {
    if (_pesanGagal != null) {
      return StateView.gagal(pesan: _pesanGagal!, onAksi: _muat);
    }
    final daftar = _sertifikat;
    if (daftar == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (daftar.isEmpty) {
      return const StateView(
        icon: Icons.workspace_premium_outlined,
        judul: 'Belum ada sertifikat',
        pesan: 'Selesaikan semua pelajaran dan lulus quiz sebuah kursus untuk '
            'mendapatkan sertifikat.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: daftar.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final s = daftar[i];
        return AppCard(
          padding: EdgeInsets.zero,
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: const Icon(Icons.workspace_premium_rounded,
                color: AppColors.primary, size: 32),
            title: Text('${s['judul_kursus']}',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(
                'Terbit ${formatTanggal(s['diterbitkan_pada'])}\n${s['kode']}'),
            isThreeLine: true,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CertificateScreen(
                  idKursus: parseId(s['id_kursus']),
                  idPengguna: widget.idPengguna,
                  sertifikat: s,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _VerifikasiDialog extends StatefulWidget {
  const _VerifikasiDialog();

  @override
  State<_VerifikasiDialog> createState() => _VerifikasiDialogState();
}

class _VerifikasiDialogState extends State<_VerifikasiDialog> {
  final _kode = TextEditingController();
  bool _memuat = false;
  Map<String, dynamic>? _hasil;
  String? _pesanGagal;

  @override
  void dispose() {
    _kode.dispose();
    super.dispose();
  }

  Future<void> _periksa() async {
    setState(() {
      _memuat = true;
      _hasil = null;
      _pesanGagal = null;
    });
    try {
      final hasil = await ApiService.verifikasiSertifikat(_kode.text.trim());
      if (mounted) setState(() => _hasil = hasil);
    } on ApiException catch (e) {
      if (mounted) setState(() => _pesanGagal = e.pesan);
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasil = _hasil;
    return AlertDialog(
      title: const Text('Verifikasi sertifikat'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _kode,
              textCapitalization: TextCapitalization.characters,
              onSubmitted: (_) => _periksa(),
              decoration: InputDecoration(
                labelText: 'Kode verifikasi',
                hintText: 'QC-2026-…',
                errorText: _pesanGagal,
              ),
            ),
            if (hasil != null) ...[
              const SizedBox(height: 20),
              Row(
                children: const [
                  Icon(Icons.verified_rounded, color: AppColors.success),
                  SizedBox(width: 8),
                  Text('Sertifikat valid',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 8),
              Text('${hasil['nama_penerima']}'),
              Text('${hasil['judul_kursus']}'),
              Text('Terbit ${formatTanggal(hasil['diterbitkan_pada'])}'),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Tutup'),
        ),
        TextButton(
          onPressed: _memuat ? null : _periksa,
          child: Text(_memuat ? 'Memeriksa…' : 'Periksa'),
        ),
      ],
    );
  }
}
