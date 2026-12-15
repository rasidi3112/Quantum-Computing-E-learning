const _bulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// Ubah tanggal dari server ("2026-12-23 05:02:10") menjadi "23 Desember 2026".
String formatTanggal(dynamic nilai) {
  final tanggal = DateTime.tryParse(nilai?.toString() ?? '');
  if (tanggal == null) return '-';
  return '${tanggal.day} ${_bulan[tanggal.month - 1]} ${tanggal.year}';
}
