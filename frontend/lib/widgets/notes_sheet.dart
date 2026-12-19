import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import '../utils/tanggal.dart';
import 'state_view.dart';

/// Catatan pribadi untuk satu pelajaran.
class NotesSheet extends StatefulWidget {
  final int idPengguna;
  final int idPelajaran;

  const NotesSheet(
      {super.key, required this.idPengguna, required this.idPelajaran});

  static Future<void> buka(
      BuildContext context, int idPengguna, int idPelajaran) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) =>
          NotesSheet(idPengguna: idPengguna, idPelajaran: idPelajaran),
    );
  }

  @override
  State<NotesSheet> createState() => _NotesSheetState();
}

class _NotesSheetState extends State<NotesSheet> {
  final _isi = TextEditingController();
  List<Map<String, dynamic>>? _catatan;
  String? _pesanGagal;
  int? _idDiedit;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  @override
  void dispose() {
    _isi.dispose();
    super.dispose();
  }

  Future<void> _muat() async {
    try {
      final data = await ApiService.getCatatan(widget.idPengguna,
          idPelajaran: widget.idPelajaran);
      if (!mounted) return;
      setState(() {
        _catatan = data;
        _pesanGagal = null;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _pesanGagal = e.pesan);
    }
  }

  Future<void> _simpan() async {
    final isi = _isi.text.trim();
    if (isi.isEmpty) return;

    setState(() => _menyimpan = true);
    final id = _idDiedit;
    final respons = id == null
        ? await ApiService.tambahCatatan(
            widget.idPengguna, widget.idPelajaran, isi)
        : await ApiService.updateCatatan(id, widget.idPengguna, isi);
    if (!mounted) return;

    setState(() {
      _menyimpan = false;
      if (respons['status'] == 'sukses') {
        _isi.clear();
        _idDiedit = null;
        _pesanGagal = null;
      } else {
        _pesanGagal = respons['pesan'];
      }
    });
    if (respons['status'] == 'sukses') _muat();
  }

  Future<void> _hapus(int id) async {
    final respons = await ApiService.hapusCatatan(id, widget.idPengguna);
    if (!mounted) return;
    if (respons['status'] != 'sukses') {
      setState(() => _pesanGagal = respons['pesan']);
      return;
    }
    if (_idDiedit == id) _batalEdit();
    _muat();
  }

  void _batalEdit() {
    setState(() {
      _idDiedit = null;
      _isi.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.75),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Catatan Saya',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _isi,
              minLines: 2,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Tulis hal yang ingin Anda ingat…',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: _idDiedit == null
                        ? 'Simpan Catatan'
                        : 'Perbarui Catatan',
                    loading: _menyimpan,
                    onPressed: _simpan,
                  ),
                ),
                if (_idDiedit != null) ...[
                  const SizedBox(width: 8),
                  TextButton(onPressed: _batalEdit, child: const Text('Batal')),
                ],
              ],
            ),
            if (_pesanGagal != null) ...[
              const SizedBox(height: 12),
              Text(_pesanGagal!,
                  style: const TextStyle(color: AppColors.danger)),
            ],
            const SizedBox(height: 16),
            Flexible(child: _buildDaftar()),
          ],
        ),
      ),
    );
  }

  Widget _buildDaftar() {
    final catatan = _catatan;
    if (catatan == null) {
      return _pesanGagal == null
          ? const Center(child: CircularProgressIndicator())
          : const SizedBox.shrink();
    }
    if (catatan.isEmpty) {
      return const Text(
        'Belum ada catatan untuk pelajaran ini.',
        style: TextStyle(color: AppColors.textMuted),
      );
    }
    return ListView.separated(
      shrinkWrap: true,
      itemCount: catatan.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final c = catatan[i];
        final id = parseId(c['id']);
        return ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('${c['isi']}', style: const TextStyle(height: 1.4)),
          subtitle: Text(formatTanggal(c['diperbarui_pada'])),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Edit catatan',
                icon: const Icon(Icons.edit_outlined, size: 20),
                onPressed: () => setState(() {
                  _idDiedit = id;
                  _isi.text = '${c['isi']}';
                }),
              ),
              IconButton(
                tooltip: 'Hapus catatan',
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
                onPressed: () => _hapus(id),
              ),
            ],
          ),
        );
      },
    );
  }
}
