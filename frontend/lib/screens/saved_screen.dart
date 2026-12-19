import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import '../widgets/state_view.dart';
import 'course_detail_screen.dart';
import 'lesson_screen.dart';

/// Bookmark dan catatan pengguna dari semua kursus.
class SavedScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  const SavedScreen({super.key, required this.userData});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  List<Map<String, dynamic>>? _bookmark;
  List<Map<String, dynamic>>? _catatan;
  String? _pesanGagal;
  bool _membuka = false;

  int get _idPengguna => parseId(widget.userData['id']);

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() => _pesanGagal = null);
    try {
      final hasil = await Future.wait([
        ApiService.getBookmark(_idPengguna),
        ApiService.getCatatan(_idPengguna),
      ]);
      if (!mounted) return;
      setState(() {
        _bookmark = hasil[0];
        _catatan = hasil[1];
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _pesanGagal = e.pesan);
    }
  }

  /// Buka pelajaran, atau halaman kursusnya jika pengguna tidak terdaftar.
  Future<void> _buka(Map<String, dynamic> item) async {
    if (_membuka) return;
    _membuka = true;

    final idKursus = parseId(item['id_kursus']);
    final idPelajaran = parseId(item['id_pelajaran']);
    final kursus = {
      'id': idKursus,
      'judul': item['judul_kursus'],
      'deskripsi': item['deskripsi'],
      'tingkat': item['tingkat'],
      'warna_tema': item['warna_tema'],
      'gambar_thumbnail': item['gambar_thumbnail'],
    };
    Widget layar =
        CourseDetailScreen(kursus: kursus, userData: widget.userData);

    if (idPelajaran > 0) {
      final status =
          await ApiService.cekStatusPendaftaran(_idPengguna, idKursus);
      final daftar = await ApiService.getPelajaran(idKursus);
      final cocok = daftar.where((p) => parseId(p['id']) == idPelajaran);
      if (status['status'] == 'terdaftar' && cocok.isNotEmpty) {
        layar = LessonScreen(
          pelajaran: cocok.first,
          kursus: kursus,
          userData: widget.userData,
          idPendaftaran: parseId(status['data']['id']),
        );
      }
    }

    _membuka = false;
    if (!mounted) return;
    await Navigator.push(
        context, MaterialPageRoute(builder: (context) => layar));
    _muat();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Tersimpan'),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [Tab(text: 'Bookmark'), Tab(text: 'Catatan')],
          ),
        ),
        body: SafeArea(child: _buildIsi()),
      ),
    );
  }

  Widget _buildIsi() {
    if (_pesanGagal != null) {
      return StateView.gagal(pesan: _pesanGagal!, onAksi: _muat);
    }
    if (_bookmark == null || _catatan == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return TabBarView(
      children: [
        _buildDaftar(
          _bookmark!,
          kosong: const StateView(
            icon: Icons.bookmark_border_rounded,
            judul: 'Belum ada bookmark',
            pesan: 'Ketuk ikon bookmark di halaman kursus atau pelajaran '
                'untuk menyimpannya di sini.',
          ),
          bangun: (b) => ListTile(
            leading: Icon(
              b['id_pelajaran'] == null
                  ? Icons.school_rounded
                  : Icons.menu_book_rounded,
              color: AppColors.primary,
            ),
            title: Text('${b['judul_pelajaran'] ?? b['judul_kursus']}',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(
                b['id_pelajaran'] == null ? 'Kursus' : '${b['judul_kursus']}'),
            onTap: () => _buka(b),
          ),
        ),
        _buildDaftar(
          _catatan!,
          kosong: const StateView(
            icon: Icons.sticky_note_2_outlined,
            judul: 'Belum ada catatan',
            pesan: 'Ketuk ikon catatan saat membaca pelajaran untuk '
                'menulis catatan.',
          ),
          bangun: (c) => ListTile(
            title: Text('${c['isi']}',
                maxLines: 4, overflow: TextOverflow.ellipsis),
            subtitle: Text('${c['judul_pelajaran']}, ${c['judul_kursus']}'),
            onTap: () => _buka(c),
          ),
        ),
      ],
    );
  }

  Widget _buildDaftar(
    List<Map<String, dynamic>> daftar, {
    required Widget kosong,
    required Widget Function(Map<String, dynamic>) bangun,
  }) {
    if (daftar.isEmpty) return kosong;
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: daftar.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) => AppCard(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: bangun(daftar[i]),
      ),
    );
  }
}
