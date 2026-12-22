import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import '../utils/tanggal.dart';
import '../widgets/state_view.dart';

class QuizHistoryScreen extends StatefulWidget {
  final int idPengguna;
  const QuizHistoryScreen({super.key, required this.idPengguna});

  @override
  State<QuizHistoryScreen> createState() => _QuizHistoryScreenState();
}

class _QuizHistoryScreenState extends State<QuizHistoryScreen> {
  List<Map<String, dynamic>>? _riwayat;
  String? _pesanGagal;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() => _pesanGagal = null);
    try {
      final data = await ApiService.getRiwayatQuiz(widget.idPengguna);
      if (mounted) setState(() => _riwayat = data);
    } on ApiException catch (e) {
      if (mounted) setState(() => _pesanGagal = e.pesan);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Riwayat Quiz'),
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
    final riwayat = _riwayat;
    if (riwayat == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (riwayat.isEmpty) {
      return const StateView(
        icon: Icons.quiz_outlined,
        judul: 'Belum ada riwayat',
        pesan: 'Hasil quiz yang Anda kerjakan akan muncul di sini.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: riwayat.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final h = riwayat[i];
        final lulus = parseId(h['lulus']) == 1;
        return AppCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: ListTile(
            leading: Icon(
              lulus ? Icons.check_circle_rounded : Icons.replay_rounded,
              color: lulus ? AppColors.success : AppColors.warning,
            ),
            title: Text('${h['judul_kursus']}',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(
                '${lulus ? 'Lulus' : 'Belum lulus'}, ${h['jumlah_benar']} dari '
                '${h['jumlah_soal']} benar\n${formatTanggal(h['dikerjakan_pada'])}'),
            isThreeLine: true,
            trailing: Text(
              '${h['skor']}',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
          ),
        );
      },
    );
  }
}
