import 'dart:math';

import 'package:elearning_qc_app/simulator/quantum_circuit.dart';
import 'package:elearning_qc_app/simulator/quantum_state.dart';
import 'package:flutter_test/flutter_test.dart';

Matcher mendekati(double nilai) => closeTo(nilai, 1e-10);

void cekPeluang(QuantumCircuit circuit, Map<String, double> harapan) {
  final state = circuit.jalankan();
  final p = state.peluang;
  for (var i = 0; i < state.dimensi; i++) {
    final label = state.label(i);
    expect(p[i], mendekati(harapan[label] ?? 0), reason: 'peluang |$label⟩');
  }
}

void cekAmplitudo(QuantumState state, int i, double re, double im) {
  expect(state.re(i), mendekati(re), reason: 're[$i]');
  expect(state.im(i), mendekati(im), reason: 'im[$i]');
}

QuantumCircuit preset(String nama) =>
    CircuitPreset.semua.firstWhere((p) => p.nama == nama).circuit;

void main() {
  group('gate satu qubit', () {
    const q = 0;
    test('state awal adalah |0⟩', () {
      cekPeluang(const QuantumCircuit(2), {'00': 1});
    });

    test('Y|0⟩ = i|1⟩', () {
      final s =
          const QuantumCircuit(1, [CircuitOperation(GateType.y, q)]).jalankan();
      cekAmplitudo(s, 0, 0, 0);
      cekAmplitudo(s, 1, 0, 1);
    });

    test('S dan T menambah fase 90° dan 45° pada |1⟩', () {
      final s = const QuantumCircuit(1, [
        CircuitOperation(GateType.x, q),
        CircuitOperation(GateType.s, q)
      ]).jalankan();
      cekAmplitudo(s, 1, 0, 1);
      final t = const QuantumCircuit(1, [
        CircuitOperation(GateType.x, q),
        CircuitOperation(GateType.t, q)
      ]).jalankan();
      cekAmplitudo(t, 1, sqrt1_2, sqrt1_2);
    });

    test('Rx(π)|0⟩ = -i|1⟩ dan Ry(π)|0⟩ = |1⟩', () {
      final rx =
          const QuantumCircuit(1, [CircuitOperation(GateType.rx, q, sudut: pi)])
              .jalankan();
      cekAmplitudo(rx, 1, 0, -1);
      final ry =
          const QuantumCircuit(1, [CircuitOperation(GateType.ry, q, sudut: pi)])
              .jalankan();
      cekAmplitudo(ry, 1, 1, 0);
    });

    test('Rz(θ) memberi fase ∓θ/2', () {
      const sudut = pi / 3;
      final s = const QuantumCircuit(1, [
        CircuitOperation(GateType.h, q),
        CircuitOperation(GateType.rz, q, sudut: sudut),
      ]).jalankan();
      cekAmplitudo(s, 0, cos(sudut / 2) * sqrt1_2, -sin(sudut / 2) * sqrt1_2);
      cekAmplitudo(s, 1, cos(sudut / 2) * sqrt1_2, sin(sudut / 2) * sqrt1_2);
    });
  });

  group('gate dua qubit', () {
    test('q0 adalah bit paling kiri', () {
      cekPeluang(const QuantumCircuit(3, [CircuitOperation(GateType.x, 0)]),
          {'100': 1});
      cekPeluang(const QuantumCircuit(3, [CircuitOperation(GateType.x, 2)]),
          {'001': 1});
    });

    test('CNOT hanya membalik target saat control 1', () {
      const cx = CircuitOperation(GateType.cnot, 1, pasangan: 0);
      cekPeluang(const QuantumCircuit(2, [cx]), {'00': 1});
      cekPeluang(const QuantumCircuit(2, [CircuitOperation(GateType.x, 0), cx]),
          {'11': 1});
      cekPeluang(const QuantumCircuit(2, [CircuitOperation(GateType.x, 1), cx]),
          {'01': 1});
    });

    test('CNOT dengan control di bawah target', () {
      cekPeluang(
          const QuantumCircuit(3, [
            CircuitOperation(GateType.x, 2),
            CircuitOperation(GateType.cnot, 0, pasangan: 2),
          ]),
          {'101': 1});
    });

    test('CZ hanya membalik fase |11⟩', () {
      final s = const QuantumCircuit(2, [
        CircuitOperation(GateType.h, 0),
        CircuitOperation(GateType.h, 1),
        CircuitOperation(GateType.cz, 1, pasangan: 0),
      ]).jalankan();
      cekAmplitudo(s, 0, .5, 0);
      cekAmplitudo(s, 1, .5, 0);
      cekAmplitudo(s, 2, .5, 0);
      cekAmplitudo(s, 3, -.5, 0);
    });

    test('SWAP menukar dua qubit', () {
      cekPeluang(
          const QuantumCircuit(3, [
            CircuitOperation(GateType.x, 0),
            CircuitOperation(GateType.swap, 2, pasangan: 0),
          ]),
          {'001': 1});
    });
  });

  group('contoh circuit', () {
    test('hasilnya sesuai penjelasan', () {
      cekPeluang(preset('Superposisi'), {'0': .5, '1': .5});
      cekPeluang(preset('Interferensi'), {'1': 1});
      cekPeluang(preset('Bell State'), {'00': .5, '11': .5});
      cekPeluang(preset('GHZ'), {'000': .5, '111': .5});
      cekPeluang(preset('Grover 2 Qubit'), {'11': 1});
    });
  });

  test('total peluang tetap 1 untuk circuit acak', () {
    final acak = Random(7);
    for (var n = 1; n <= QuantumCircuit.maksQubit; n++) {
      var circuit = QuantumCircuit(n);
      for (var i = 0; i < 30; i++) {
        final gate = GateType.values[acak.nextInt(GateType.values.length)];
        if (gate.duaQubit && n == 1) continue;
        final target = acak.nextInt(n);
        circuit = circuit.tambah(CircuitOperation(
          gate,
          target,
          pasangan:
              gate.duaQubit ? (target + 1 + acak.nextInt(n - 1)) % n : null,
          sudut: acak.nextDouble() * 2 * pi,
        ));
      }
      final total = circuit.jalankan().peluang.reduce((a, b) => a + b);
      expect(total, mendekati(1));
    }
  });

  group('vektor Bloch', () {
    test('|0⟩, |+⟩, dan |+i⟩ berada di sumbu yang benar', () {
      final nol = const QuantumCircuit(1).jalankan().bloch(0);
      expect([nol.x, nol.y, nol.z], [0, 0, 1]);

      final plus = preset('Superposisi').jalankan().bloch(0);
      expect(plus.x, mendekati(1));
      expect(plus.z, mendekati(0));

      final plusI = const QuantumCircuit(1, [
        CircuitOperation(GateType.h, 0),
        CircuitOperation(GateType.s, 0),
      ]).jalankan().bloch(0);
      expect(plusI.y, mendekati(1));
      expect(plusI.x, mendekati(0));
    });

    test('panjangnya 0 untuk qubit pada Bell state', () {
      final state = preset('Bell State').jalankan();
      expect(state.bloch(0).panjang, mendekati(0));
      expect(state.bloch(1).panjang, mendekati(0));
    });
  });

  group('pengukuran', () {
    test('jumlahnya sama dengan shots dan hanya hasil yang mungkin muncul', () {
      final hitungan =
          preset('Bell State').jalankan().ukur(2000, acak: Random(1));
      expect(hitungan.reduce((a, b) => a + b), 2000);
      expect(hitungan[1], 0);
      expect(hitungan[2], 0);
      expect(hitungan[0], closeTo(1000, 120));
    });
  });

  group('susunan circuit', () {
    test('gate pada qubit berbeda berbagi kolom', () {
      expect(preset('GHZ').susunKolom(), [0, 1, 2]);
      expect(preset('Grover 2 Qubit').susunKolom(),
          [0, 0, 1, 2, 2, 3, 3, 4, 5, 5, 6, 6]);
    });

    test('gate dua qubit menutup qubit di antaranya', () {
      final circuit = const QuantumCircuit(3, [
        CircuitOperation(GateType.cnot, 2, pasangan: 0),
        CircuitOperation(GateType.h, 1),
      ]);
      expect(circuit.susunKolom(), [0, 1]);
    });

    test('mengurangi qubit menghapus gate yang tidak muat', () {
      final circuit = preset('GHZ').ubahQubit(2);
      expect(circuit.operasi.length, 2);
      expect(circuit.jalankan().dimensi, 4);
    });
  });
}
