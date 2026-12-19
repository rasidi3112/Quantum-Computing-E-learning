import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'custom_notification.dart';
import 'state_view.dart';

/// Tombol bookmark untuk kursus, atau untuk pelajaran jika [idPelajaran] diisi.
class BookmarkButton extends StatefulWidget {
  final int idPengguna;
  final int idKursus;
  final int? idPelajaran;

  const BookmarkButton({
    super.key,
    required this.idPengguna,
    required this.idKursus,
    this.idPelajaran,
  });

  @override
  State<BookmarkButton> createState() => _BookmarkButtonState();
}

class _BookmarkButtonState extends State<BookmarkButton> {
  bool _ditandai = false;
  bool _memproses = false;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final bookmark = await ApiService.getBookmark(widget.idPengguna);
      if (!mounted) return;
      setState(() {
        _ditandai = bookmark.any((b) =>
            parseId(b['id_kursus']) == widget.idKursus &&
            parseId(b['id_pelajaran']) == (widget.idPelajaran ?? 0));
      });
    } on ApiException {
      // Tombol tetap bisa dipakai; statusnya diperbarui setelah ditekan
    }
  }

  Future<void> _toggle() async {
    setState(() => _memproses = true);
    final respons = await ApiService.toggleBookmark(
        widget.idPengguna, widget.idKursus,
        idPelajaran: widget.idPelajaran);
    if (!mounted) return;
    final sukses = respons['status'] == 'sukses';
    setState(() {
      _memproses = false;
      if (sukses) _ditandai = respons['data']['ditandai'] == true;
    });
    CustomNotification.show(context, respons['pesan'] ?? '', isError: !sukses);
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: _ditandai ? 'Hapus bookmark' : 'Simpan ke bookmark',
      icon: Icon(
        _ditandai ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
        color: Colors.white,
        size: 22,
      ),
      onPressed: _memproses ? null : _toggle,
    );
  }
}
