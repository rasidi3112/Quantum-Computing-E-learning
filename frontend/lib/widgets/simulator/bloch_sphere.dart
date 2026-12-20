import 'dart:math';
import 'package:flutter/material.dart';
import '../../simulator/quantum_state.dart';
import '../../theme/app_colors.dart';
import 'format.dart';

class BlochSphere extends StatelessWidget {
  final int qubit;
  final BlochVector vektor;

  const BlochSphere({super.key, required this.qubit, required this.vektor});

  @override
  Widget build(BuildContext context) {
    final campuran = vektor.panjang < 0.999;
    final koordinat = 'x ${formatAngka(vektor.x)}   '
        'y ${formatAngka(vektor.y)}   z ${formatAngka(vektor.z)}';

    return Semantics(
      label: 'Bloch sphere qubit $qubit, $koordinat',
      excludeSemantics: true,
      child: SizedBox(
        width: 150,
        child: Column(
          children: [
            Text(
              'q$qubit',
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: AppColors.text),
            ),
            SizedBox(
              width: 150,
              height: 150,
              child: CustomPaint(painter: _BlochPainter(vektor)),
            ),
            Text(
              koordinat,
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
            if (campuran)
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(
                  'Entangled',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BlochPainter extends CustomPainter {
  // Arah pandang kamera
  static const _azimut = pi / 6;
  static const _elevasi = pi / 9;

  final BlochVector vektor;
  const _BlochPainter(this.vektor);

  Offset _proyeksi(double x, double y, double z, Offset pusat, double r) {
    final kanan = -sin(_azimut) * x + cos(_azimut) * y;
    final atas = -sin(_elevasi) * cos(_azimut) * x -
        sin(_elevasi) * sin(_azimut) * y +
        cos(_elevasi) * z;
    return pusat + Offset(kanan * r, -atas * r);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final pusat = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 20;
    final garis = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawCircle(pusat, r, Paint()..color = const Color(0xFFF5F3FF));
    canvas.drawCircle(pusat, r, garis);

    final ekuator = Path();
    for (var i = 0; i <= 60; i++) {
      final sudut = 2 * pi * i / 60;
      final p = _proyeksi(cos(sudut), sin(sudut), 0, pusat, r);
      i == 0 ? ekuator.moveTo(p.dx, p.dy) : ekuator.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(ekuator, garis);

    const sumbu = [
      [1.0, 0.0, 0.0],
      [0.0, 1.0, 0.0],
      [0.0, 0.0, 1.0],
    ];
    const nama = ['x', 'y', '|0⟩'];
    for (var i = 0; i < 3; i++) {
      final s = sumbu[i];
      canvas.drawLine(_proyeksi(-s[0], -s[1], -s[2], pusat, r),
          _proyeksi(s[0], s[1], s[2], pusat, r), garis);
      _tulis(canvas, nama[i],
          _posisiLabel(_proyeksi(s[0], s[1], s[2], pusat, r), pusat));
    }
    _tulis(canvas, '|1⟩', _posisiLabel(_proyeksi(0, 0, -1, pusat, r), pusat));

    final ujung = _proyeksi(vektor.x, vektor.y, vektor.z, pusat, r);
    canvas.drawLine(
      pusat,
      ujung,
      Paint()
        ..color = AppColors.primary
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(ujung, 6, Paint()..color = Colors.white);
    canvas.drawCircle(ujung, 5, Paint()..color = AppColors.primary);
  }

  // Jarak tetap dari ujung sumbu agar label tidak tertutup ujung panah
  Offset _posisiLabel(Offset ujung, Offset pusat) {
    final arah = ujung - pusat;
    return ujung + arah / arah.distance * 15;
  }

  void _tulis(Canvas canvas, String teks, Offset posisi) {
    final painter = TextPainter(
      text: TextSpan(
        text: teks,
        style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
        canvas, posisi - Offset(painter.width / 2, painter.height / 2));
  }

  @override
  bool shouldRepaint(_BlochPainter lama) =>
      lama.vektor.x != vektor.x ||
      lama.vektor.y != vektor.y ||
      lama.vektor.z != vektor.z;
}
