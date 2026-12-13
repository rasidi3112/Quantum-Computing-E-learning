import 'package:flutter/material.dart';
import '../../simulator/quantum_circuit.dart';
import '../../theme/app_colors.dart';
import 'format.dart';

/// Diagram circuit. Ketuk garis qubit untuk menambah gate, ketuk gate untuk
/// melihat atau mengubahnya.
class CircuitView extends StatelessWidget {
  static const double _lebarLabel = 44;
  static const double _lebarKolom = 56;
  static const double _tinggiBaris = 60;
  static const double _ukuranGate = 42;

  final QuantumCircuit circuit;
  final int? qubitTerpilih;
  final ValueChanged<int> onKetukQubit;
  final ValueChanged<int> onKetukGate;

  const CircuitView({
    super.key,
    required this.circuit,
    required this.onKetukQubit,
    required this.onKetukGate,
    this.qubitTerpilih,
  });

  double _x(int kolom) => _lebarLabel + _lebarKolom * (kolom + 0.5);
  static double _y(int qubit) => _tinggiBaris * (qubit + 0.5);

  @override
  Widget build(BuildContext context) {
    final kolom = circuit.susunKolom();
    final jumlahKolom = kolom.fold<int>(0, (m, k) => k + 1 > m ? k + 1 : m);
    final tinggi = _tinggiBaris * circuit.jumlahQubit;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Satu kolom kosong di ujung kanan memberi tempat untuk gate berikutnya
        final lebarIsi = _lebarLabel + _lebarKolom * (jumlahKolom + 1);
        final lebar =
            lebarIsi > constraints.maxWidth ? lebarIsi : constraints.maxWidth;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: lebar,
            height: tinggi,
            child: Stack(
              children: [
                for (var q = 0; q < circuit.jumlahQubit; q++)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: _tinggiBaris * q,
                    height: _tinggiBaris,
                    child: _buildBaris(q),
                  ),
                for (var i = 0; i < circuit.operasi.length; i++)
                  ..._buildOperasi(i, _x(kolom[i])),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBaris(int qubit) {
    final terpilih = qubitTerpilih == qubit;
    return Semantics(
      button: true,
      label: 'Tambah gate pada qubit $qubit',
      child: InkWell(
        key: ValueKey('qubit-$qubit'),
        onTap: () => onKetukQubit(qubit),
        child: Container(
          color: terpilih ? AppColors.primary.withOpacity(0.08) : null,
          child: Row(
            children: [
              SizedBox(
                width: _lebarLabel,
                child: Text(
                  'q$qubit',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: terpilih ? AppColors.primary : AppColors.textMuted,
                  ),
                ),
              ),
              Expanded(
                child: Container(height: 1.5, color: const Color(0xFFCBD5E1)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildOperasi(int indeks, double x) {
    final op = circuit.operasi[indeks];
    final pasangan = op.pasangan;
    return [
      if (pasangan != null)
        Positioned(
          left: x - 1,
          top: _y(op.qubitAtas),
          height: _y(op.qubitBawah) - _y(op.qubitAtas),
          width: 2,
          child: const ColoredBox(color: AppColors.primary),
        ),
      if (pasangan != null)
        _posisikan(
          indeks,
          x,
          pasangan,
          op.gate == GateType.swap ? _simbolSwap() : _titikKontrol(),
        ),
      _posisikan(indeks, x, op.target, _buildTarget(op)),
    ];
  }

  Widget _posisikan(int indeks, double x, int qubit, Widget child) {
    final gate = circuit.operasi[indeks].gate;
    return Positioned(
      left: x - _ukuranGate / 2,
      top: _y(qubit) - _ukuranGate / 2,
      width: _ukuranGate,
      height: _ukuranGate,
      child: Semantics(
        button: true,
        label: '${gate.nama} pada qubit $qubit',
        excludeSemantics: true,
        child: GestureDetector(
          key: ValueKey('gate-$indeks-$qubit'),
          behavior: HitTestBehavior.opaque,
          onTap: () => onKetukGate(indeks),
          child: Center(child: child),
        ),
      ),
    );
  }

  Widget _buildTarget(CircuitOperation op) {
    switch (op.gate) {
      case GateType.cnot:
        return Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
              color: AppColors.primary, shape: BoxShape.circle),
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
        );
      case GateType.cz:
        return _titikKontrol();
      case GateType.swap:
        return _simbolSwap();
      default:
        return GateBox(gate: op.gate, sudut: op.sudut);
    }
  }

  Widget _titikKontrol() => Container(
        width: 16,
        height: 16,
        decoration: const BoxDecoration(
            color: AppColors.primary, shape: BoxShape.circle),
      );

  Widget _simbolSwap() =>
      const Icon(Icons.close_rounded, color: AppColors.primary, size: 28);
}

class GateBox extends StatelessWidget {
  final GateType gate;
  final double? sudut;

  const GateBox({super.key, required this.gate, this.sudut});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: gate.punyaSudut ? AppColors.secondary : AppColors.primary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            gate.simbol,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
              height: 1.1,
            ),
          ),
          if (gate.punyaSudut && sudut != null)
            Text(
              formatDerajat(sudut!),
              style: const TextStyle(
                  color: Colors.white, fontSize: 10, height: 1.2),
            ),
        ],
      ),
    );
  }
}
