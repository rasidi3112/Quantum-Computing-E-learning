import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import '../widgets/custom_notification.dart';
import '../widgets/state_view.dart';

enum _Tahap { memuat, gagal, pembuka, soal, hasil }

class QuizScreen extends StatefulWidget {
  final Map<String, dynamic> kursus;
  final int idPengguna;

  const QuizScreen({super.key, required this.kursus, required this.idPengguna});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const _opsi = ['a', 'b', 'c', 'd'];

  _Tahap _tahap = _Tahap.memuat;
  String _pesanGagal = '';
  Map<String, dynamic> _quiz = {};
  List<Map<String, dynamic>> _soal = [];
  Map<String, dynamic> _hasil = {};
  final Map<int, String> _jawaban = {};
  int _indeks = 0;
  bool _mengirim = false;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() => _tahap = _Tahap.memuat);
    try {
      final quiz = await ApiService.getQuiz(
          parseId(widget.kursus['id']), widget.idPengguna);
      if (!mounted) return;
      if (quiz == null) {
        setState(() {
          _pesanGagal = 'Kursus ini belum memiliki quiz';
          _tahap = _Tahap.gagal;
        });
        return;
      }
      setState(() {
        _quiz = quiz;
        _soal = List<Map<String, dynamic>>.from(quiz['soal']);
        _tahap = _Tahap.pembuka;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _pesanGagal = e.pesan;
        _tahap = _Tahap.gagal;
      });
    }
  }

  void _mulai() {
    setState(() {
      _jawaban.clear();
      _indeks = 0;
      _tahap = _Tahap.soal;
    });
  }

  Future<void> _kirim() async {
    setState(() => _mengirim = true);
    final respons = await ApiService.submitQuiz(
        parseId(_quiz['id']), widget.idPengguna, _jawaban);
    if (!mounted) return;
    setState(() => _mengirim = false);

    if (respons['status'] != 'sukses') {
      // Jawaban tetap tersimpan di layar sehingga bisa dikirim ulang
      CustomNotification.show(
          context, respons['pesan'] ?? 'Gagal mengirim jawaban',
          isError: true);
      return;
    }
    setState(() {
      _hasil = respons['data'] as Map<String, dynamic>;
      _tahap = _Tahap.hasil;
    });
  }

  Future<void> _konfirmasiKeluar() async {
    final keluar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari quiz?'),
        content: const Text('Jawaban yang belum dikirim akan hilang.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Lanjut Mengerjakan'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child:
                const Text('Keluar', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (keluar == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _tahap != _Tahap.soal || _jawaban.isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_mengirim) _konfirmasiKeluar();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Quiz'),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: SafeArea(child: _buildIsi()),
      ),
    );
  }

  Widget _buildIsi() {
    switch (_tahap) {
      case _Tahap.memuat:
        return const Center(child: CircularProgressIndicator());
      case _Tahap.gagal:
        return StateView.gagal(pesan: _pesanGagal, onAksi: _muat);
      case _Tahap.pembuka:
        return _buildPembuka();
      case _Tahap.soal:
        return _buildSoal();
      case _Tahap.hasil:
        return _buildHasil();
    }
  }

  Widget _buildPembuka() {
    final terbaik = _quiz['skor_terbaik'];
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _quiz['judul'] ?? 'Quiz',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _quiz['deskripsi'] ?? '',
                style: const TextStyle(color: AppColors.textMuted, height: 1.5),
              ),
              const Divider(height: 32),
              _buildInfo('Jumlah soal', '${_soal.length}'),
              _buildInfo('Nilai lulus', '${_quiz['nilai_lulus']}'),
              _buildInfo('Percobaan Anda', '${_quiz['percobaan']}'),
              if (terbaik != null) _buildInfo('Skor terbaik', '$terbaik'),
            ],
          ),
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          label: terbaik == null ? 'Mulai Quiz' : 'Kerjakan Lagi',
          onPressed: _mulai,
        ),
      ],
    );
  }

  Widget _buildInfo(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textMuted)),
          Text(
            nilai,
            style: const TextStyle(
                fontWeight: FontWeight.w600, color: AppColors.text),
          ),
        ],
      ),
    );
  }

  Widget _buildSoal() {
    final soal = _soal[_indeks];
    final idSoal = parseId(soal['id']);
    final terakhir = _indeks == _soal.length - 1;
    final sudahDijawab = _jawaban.containsKey(idSoal);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (_indeks + 1) / _soal.length,
              minHeight: 6,
              backgroundColor: AppColors.border,
              valueColor: const AlwaysStoppedAnimation(AppColors.primary),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            key: ValueKey(idSoal),
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Soal ${_indeks + 1} dari ${_soal.length}',
                style: const TextStyle(color: AppColors.textMuted),
              ),
              const SizedBox(height: 12),
              Text(
                soal['pertanyaan'] ?? '',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              for (final opsi in _opsi)
                _buildOpsi(
                  huruf: opsi,
                  teks: soal['opsi_$opsi'] ?? '',
                  dipilih: _jawaban[idSoal] == opsi,
                  onTap: _mengirim
                      ? null
                      : () => setState(() => _jawaban[idSoal] = opsi),
                ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              if (_indeks > 0) ...[
                OutlinedButton(
                  onPressed: _mengirim ? null : () => setState(() => _indeks--),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    minimumSize: const Size(0, 52),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Sebelumnya'),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: PrimaryButton(
                  label: terakhir ? 'Kirim Jawaban' : 'Berikutnya',
                  loading: _mengirim,
                  onPressed: !sudahDijawab
                      ? null
                      : terakhir
                          ? _kirim
                          : () => setState(() => _indeks++),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOpsi({
    required String huruf,
    required String teks,
    required bool dipilih,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: dipilih,
        child: Material(
          color: dipilih ? AppColors.primary.withOpacity(0.08) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: dipilih ? AppColors.primary : AppColors.border,
              width: dipilih ? 2 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Text(
                    huruf.toUpperCase(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: dipilih ? AppColors.primary : AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      teks,
                      style: const TextStyle(
                          fontSize: 15, color: AppColors.text, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHasil() {
    final lulus = _hasil['lulus'] == true;
    final pembahasan =
        List<Map<String, dynamic>>.from(_hasil['pembahasan'] ?? []);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        AppCard(
          child: Column(
            children: [
              Icon(
                lulus ? Icons.check_circle_rounded : Icons.replay_circle_filled,
                size: 56,
                color: lulus ? AppColors.success : AppColors.warning,
              ),
              const SizedBox(height: 12),
              Text(
                '${_hasil['skor']}',
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
              Text(
                lulus ? 'Anda lulus' : 'Belum lulus',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${_hasil['jumlah_benar']} dari ${_hasil['jumlah_soal']} jawaban benar. '
                'Nilai lulus ${_hasil['nilai_lulus']}.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textMuted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Pembahasan',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < pembahasan.length && i < _soal.length; i++) ...[
          _buildPembahasan(i, pembahasan[i]),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 8),
        PrimaryButton(
          label: 'Kembali ke Kursus',
          onPressed: () => Navigator.pop(context),
        ),
        const SizedBox(height: 8),
        TextButton(onPressed: _mulai, child: const Text('Kerjakan Lagi')),
      ],
    );
  }

  Widget _buildPembahasan(int indeks, Map<String, dynamic> data) {
    final soal = _soal[indeks];
    final benar = data['benar'] == true;
    final dipilih = data['dipilih'];

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            benar ? Icons.check_rounded : Icons.close_rounded,
            color: benar ? AppColors.success : AppColors.danger,
            semanticLabel: benar ? 'Benar' : 'Salah',
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${indeks + 1}. ${soal['pertanyaan']}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                if (!benar)
                  Text(
                    'Jawaban Anda: ${dipilih == null ? 'tidak dijawab' : soal['opsi_$dipilih']}',
                    style: const TextStyle(color: AppColors.danger),
                  ),
                Text(
                  'Jawaban benar: ${soal['opsi_${data['jawaban_benar']}']}',
                  style: const TextStyle(color: AppColors.success),
                ),
                if ((data['pembahasan'] ?? '').toString().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    data['pembahasan'],
                    style: const TextStyle(
                        color: AppColors.textMuted, height: 1.5),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
