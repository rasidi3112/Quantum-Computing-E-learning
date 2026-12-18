import 'package:flutter/material.dart';
import '../services/offline_service.dart';
import '../theme/app_colors.dart';
import '../widgets/custom_notification.dart';
import '../widgets/state_view.dart';
import 'course_detail_screen.dart';

class DownloadsScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  const DownloadsScreen({super.key, required this.userData});

  @override
  State<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends State<DownloadsScreen> {
  List<Map<String, dynamic>>? _kursus;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final data = await OfflineService.daftarUnduhan();
    if (mounted) setState(() => _kursus = data);
  }

  Future<void> _hapus(Map<String, dynamic> kursus) async {
    await OfflineService.hapusKursus(parseId(kursus['id']));
    await _muat();
    if (mounted) CustomNotification.show(context, 'Unduhan dihapus');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Materi Offline'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(child: _buildIsi()),
    );
  }

  Widget _buildIsi() {
    final daftar = _kursus;
    if (daftar == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (daftar.isEmpty) {
      return const StateView(
        icon: Icons.download_for_offline_outlined,
        judul: 'Belum ada unduhan',
        pesan: 'Buka kursus yang Anda ikuti, lalu ketuk ikon unduh untuk '
            'mempelajarinya tanpa internet.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: daftar.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final kursus = daftar[i];
        return AppCard(
          padding: EdgeInsets.zero,
          child: ListTile(
            contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            leading: const Icon(Icons.offline_pin_rounded,
                color: AppColors.primary, size: 28),
            title: Text('${kursus['judul']}',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('${kursus['tingkat'] ?? 'Kursus'}'),
            trailing: IconButton(
              tooltip: 'Hapus unduhan',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => _hapus(kursus),
            ),
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CourseDetailScreen(
                      kursus: kursus, userData: widget.userData),
                ),
              );
              _muat();
            },
          ),
        );
      },
    );
  }
}
