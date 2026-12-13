import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

/// Batang horizontal untuk tiap hasil pengukuran, dengan nilai di ujungnya.
///
/// Jika [acuan] diisi, garis tegak menandai peluang teoretis.
class OutcomeBars extends StatelessWidget {
  final List<String> label;
  final List<double> nilai;
  final List<double>? acuan;
  final String Function(int indeks) teksNilai;

  const OutcomeBars({
    super.key,
    required this.label,
    required this.nilai,
    required this.teksNilai,
    this.acuan,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [for (var i = 0; i < label.length; i++) _buildBaris(i)],
    );
  }

  Widget _buildBaris(int i) {
    return Semantics(
      label: 'Hasil ${label[i]}: ${teksNilai(i)}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            SizedBox(
              width: 58,
              child: Text(
                '|${label[i]}⟩',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
            ),
            Expanded(
              child: SizedBox(
                height: 20,
                child: LayoutBuilder(
                  builder: (context, constraints) =>
                      _buildBatang(i, constraints.maxWidth),
                ),
              ),
            ),
            SizedBox(
              width: 64,
              child: Text(
                teksNilai(i),
                textAlign: TextAlign.right,
                style: const TextStyle(color: AppColors.text, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBatang(int i, double lebar) {
    return Stack(
      alignment: Alignment.centerLeft,
      children: [
        Container(width: 1, color: const Color(0xFFCBD5E1)),
        TweenAnimationBuilder<double>(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          tween: Tween(end: nilai[i].clamp(0.0, 1.0)),
          builder: (context, v, _) => Container(
            width: lebar * v,
            height: 14,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.horizontal(right: Radius.circular(4)),
            ),
          ),
        ),
        if (acuan != null)
          Positioned(
            left: ((lebar - 2) * acuan![i]).clamp(0.0, lebar - 2),
            child: Container(width: 2, height: 20, color: AppColors.text),
          ),
      ],
    );
  }
}
