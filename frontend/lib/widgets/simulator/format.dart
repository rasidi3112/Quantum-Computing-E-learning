import 'dart:math';

/// Format angka dengan koma desimal, tanpa "-0,00".
String formatAngka(double nilai, [int desimal = 2]) {
  final teks = nilai.toStringAsFixed(desimal);
  final nol = double.parse(teks) == 0;
  return (nol ? teks.replaceFirst('-', '') : teks).replaceAll('.', ',');
}

String formatPersen(double peluang) => '${formatAngka(peluang * 100, 1)}%';

String formatDerajat(double radian) => '${(radian * 180 / pi).round()}°';
