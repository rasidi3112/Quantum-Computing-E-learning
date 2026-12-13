import 'dart:math';
import 'quantum_state.dart';

enum GateType {
  h('H', 'Hadamard', 'Membuat superposisi seimbang dari |0⟩ atau |1⟩.'),
  x('X', 'Pauli-X', 'Membalik |0⟩ menjadi |1⟩ dan sebaliknya, seperti NOT.'),
  y('Y', 'Pauli-Y', 'Membalik nilai sekaligus fase qubit.'),
  z('Z', 'Pauli-Z', 'Membalik fase |1⟩ tanpa mengubah peluangnya.'),
  s('S', 'Gate S', 'Menambah fase 90° pada |1⟩.'),
  t('T', 'Gate T', 'Menambah fase 45° pada |1⟩.'),
  rx('Rx', 'Rotasi X', 'Memutar qubit terhadap sumbu X Bloch sphere.'),
  ry('Ry', 'Rotasi Y', 'Memutar qubit terhadap sumbu Y Bloch sphere.'),
  rz('Rz', 'Rotasi Z', 'Memutar qubit terhadap sumbu Z Bloch sphere.'),
  cnot('CX', 'CNOT', 'Membalik qubit target jika qubit control bernilai |1⟩.'),
  cz('CZ', 'Controlled-Z', 'Membalik fase jika kedua qubit bernilai |1⟩.'),
  swap('SW', 'SWAP', 'Menukar state dua qubit.');

  final String simbol;
  final String nama;
  final String keterangan;
  const GateType(this.simbol, this.nama, this.keterangan);

  bool get duaQubit => this == cnot || this == cz || this == swap;
  bool get punyaSudut => this == rx || this == ry || this == rz;
}

class CircuitOperation {
  final GateType gate;
  final int target;

  /// Qubit control untuk CNOT dan CZ, atau pasangan tukar untuk SWAP.
  final int? pasangan;
  final double sudut;

  const CircuitOperation(this.gate, this.target,
      {this.pasangan, this.sudut = pi / 2});

  int get qubitAtas => pasangan == null ? target : min(target, pasangan!);
  int get qubitBawah => pasangan == null ? target : max(target, pasangan!);

  CircuitOperation denganSudut(double nilai) =>
      CircuitOperation(gate, target, pasangan: pasangan, sudut: nilai);

  void terapkanPada(QuantumState state) {
    switch (gate) {
      case GateType.h:
        return state.terapkan(Matriks2.h, target);
      case GateType.x:
        return state.terapkan(Matriks2.x, target);
      case GateType.y:
        return state.terapkan(Matriks2.y, target);
      case GateType.z:
        return state.terapkan(Matriks2.z, target);
      case GateType.s:
        return state.terapkan(Matriks2.s, target);
      case GateType.t:
        return state.terapkan(Matriks2.t, target);
      case GateType.rx:
        return state.terapkan(Matriks2.rx(sudut), target);
      case GateType.ry:
        return state.terapkan(Matriks2.ry(sudut), target);
      case GateType.rz:
        return state.terapkan(Matriks2.rz(sudut), target);
      case GateType.cnot:
        return state.terapkan(Matriks2.x, target, kontrol: pasangan);
      case GateType.cz:
        return state.terapkan(Matriks2.z, target, kontrol: pasangan);
      case GateType.swap:
        return state.tukar(target, pasangan!);
    }
  }
}

class QuantumCircuit {
  static const minQubit = 1;
  static const maksQubit = 4;
  static const maksOperasi = 40;

  final int jumlahQubit;
  final List<CircuitOperation> operasi;

  const QuantumCircuit(this.jumlahQubit, [this.operasi = const []]);

  bool get penuh => operasi.length >= maksOperasi;

  QuantumCircuit tambah(CircuitOperation op) =>
      QuantumCircuit(jumlahQubit, [...operasi, op]);

  QuantumCircuit hapus(int indeks) =>
      QuantumCircuit(jumlahQubit, [...operasi]..removeAt(indeks));

  QuantumCircuit ganti(int indeks, CircuitOperation op) =>
      QuantumCircuit(jumlahQubit, [...operasi]..[indeks] = op);

  /// Ubah jumlah qubit. Gate pada qubit yang hilang ikut dihapus.
  QuantumCircuit ubahQubit(int jumlah) => QuantumCircuit(
      jumlah, operasi.where((op) => op.qubitBawah < jumlah).toList());

  QuantumState jalankan() {
    final state = QuantumState(jumlahQubit);
    for (final op in operasi) {
      op.terapkanPada(state);
    }
    return state;
  }

  /// Nomor kolom tiap operasi. Gate digeser ke kiri sejauh mungkin tanpa
  /// menabrak gate lain pada qubit yang dilaluinya.
  List<int> susunKolom() {
    final kolomBerikut = List.filled(jumlahQubit, 0);
    return operasi.map((op) {
      var kolom = 0;
      for (var q = op.qubitAtas; q <= op.qubitBawah; q++) {
        kolom = max(kolom, kolomBerikut[q]);
      }
      for (var q = op.qubitAtas; q <= op.qubitBawah; q++) {
        kolomBerikut[q] = kolom + 1;
      }
      return kolom;
    }).toList();
  }
}

class CircuitPreset {
  final String nama;
  final String penjelasan;
  final QuantumCircuit circuit;
  const CircuitPreset(this.nama, this.penjelasan, this.circuit);

  static const semua = [
    CircuitPreset(
      'Superposisi',
      'Satu Hadamard membuat hasil 0 dan 1 sama-sama berpeluang 50%.',
      QuantumCircuit(1, [CircuitOperation(GateType.h, 0)]),
    ),
    CircuitPreset(
      'Interferensi',
      'Z hanya mengubah fase, tetapi Hadamard kedua mengubah beda fase itu '
          'menjadi hasil yang pasti 1.',
      QuantumCircuit(1, [
        CircuitOperation(GateType.h, 0),
        CircuitOperation(GateType.z, 0),
        CircuitOperation(GateType.h, 0),
      ]),
    ),
    CircuitPreset(
      'Bell State',
      'Dua qubit entangled: hasilnya selalu sama, 00 atau 11.',
      QuantumCircuit(2, [
        CircuitOperation(GateType.h, 0),
        CircuitOperation(GateType.cnot, 1, pasangan: 0),
      ]),
    ),
    CircuitPreset(
      'GHZ',
      'Entanglement tiga qubit: hanya 000 dan 111 yang muncul.',
      QuantumCircuit(3, [
        CircuitOperation(GateType.h, 0),
        CircuitOperation(GateType.cnot, 1, pasangan: 0),
        CircuitOperation(GateType.cnot, 2, pasangan: 1),
      ]),
    ),
    CircuitPreset(
      'Grover 2 Qubit',
      'Algoritma pencarian menemukan 11 dengan satu iterasi. CZ pertama '
          'menandai jawaban, sisanya memperkuat peluangnya.',
      QuantumCircuit(2, [
        CircuitOperation(GateType.h, 0),
        CircuitOperation(GateType.h, 1),
        CircuitOperation(GateType.cz, 1, pasangan: 0),
        CircuitOperation(GateType.h, 0),
        CircuitOperation(GateType.h, 1),
        CircuitOperation(GateType.x, 0),
        CircuitOperation(GateType.x, 1),
        CircuitOperation(GateType.cz, 1, pasangan: 0),
        CircuitOperation(GateType.x, 0),
        CircuitOperation(GateType.x, 1),
        CircuitOperation(GateType.h, 0),
        CircuitOperation(GateType.h, 1),
      ]),
    ),
  ];
}
