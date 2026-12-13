import 'dart:math';
import 'dart:typed_data';

/// State vector dari [jumlahQubit] qubit, dimulai dari |0...0⟩.
///
/// Label dibaca dari kiri ke kanan: |q0 q1 q2⟩, jadi q0 adalah bit paling kiri.
class QuantumState {
  final int jumlahQubit;
  final Float64List _re;
  final Float64List _im;

  QuantumState(this.jumlahQubit)
      : _re = Float64List(1 << jumlahQubit),
        _im = Float64List(1 << jumlahQubit) {
    _re[0] = 1;
  }

  int get dimensi => _re.length;

  double re(int indeks) => _re[indeks];
  double im(int indeks) => _im[indeks];

  int _mask(int qubit) => 1 << (jumlahQubit - 1 - qubit);

  String label(int indeks) => indeks.toRadixString(2).padLeft(jumlahQubit, '0');

  /// Terapkan matriks 2x2 pada [target]. Jika [kontrol] diisi, matriks hanya
  /// berlaku saat qubit kontrol bernilai 1.
  void terapkan(Matriks2 m, int target, {int? kontrol}) {
    final maskTarget = _mask(target);
    final maskKontrol = kontrol == null ? 0 : _mask(kontrol);

    for (var i = 0; i < dimensi; i++) {
      if (i & maskTarget != 0) continue;
      if (i & maskKontrol != maskKontrol) continue;
      final j = i | maskTarget;

      final aRe = _re[i], aIm = _im[i];
      final bRe = _re[j], bIm = _im[j];
      _re[i] = m.aRe * aRe - m.aIm * aIm + m.bRe * bRe - m.bIm * bIm;
      _im[i] = m.aRe * aIm + m.aIm * aRe + m.bRe * bIm + m.bIm * bRe;
      _re[j] = m.cRe * aRe - m.cIm * aIm + m.dRe * bRe - m.dIm * bIm;
      _im[j] = m.cRe * aIm + m.cIm * aRe + m.dRe * bIm + m.dIm * bRe;
    }
  }

  void tukar(int qubitA, int qubitB) {
    final maskA = _mask(qubitA);
    final maskB = _mask(qubitB);
    for (var i = 0; i < dimensi; i++) {
      if (i & maskA == 0 || i & maskB != 0) continue;
      final j = i ^ maskA ^ maskB;
      final re = _re[i], im = _im[i];
      _re[i] = _re[j];
      _im[i] = _im[j];
      _re[j] = re;
      _im[j] = im;
    }
  }

  List<double> get peluang =>
      List.generate(dimensi, (i) => _re[i] * _re[i] + _im[i] * _im[i]);

  /// Vektor Bloch sebuah qubit. Panjangnya kurang dari 1 jika qubit itu
  /// entangled dengan qubit lain.
  BlochVector bloch(int qubit) {
    final mask = _mask(qubit);
    var x = 0.0, y = 0.0, z = 0.0;
    for (var i = 0; i < dimensi; i++) {
      if (i & mask != 0) continue;
      final j = i | mask;
      x += 2 * (_re[i] * _re[j] + _im[i] * _im[j]);
      y += 2 * (_re[i] * _im[j] - _im[i] * _re[j]);
      z +=
          _re[i] * _re[i] + _im[i] * _im[i] - _re[j] * _re[j] - _im[j] * _im[j];
    }
    return BlochVector(x, y, z);
  }

  /// Ukur semua qubit sebanyak [shots] kali dan hitung kemunculan tiap hasil.
  List<int> ukur(int shots, {Random? acak}) {
    final sumber = acak ?? Random();
    final p = peluang;
    final hitungan = List.filled(dimensi, 0);
    for (var s = 0; s < shots; s++) {
      var sisa = sumber.nextDouble();
      // Default ke hasil terakhir yang mungkin, untuk menampung galat pembulatan
      var hasil = p.lastIndexWhere((nilai) => nilai > 1e-12);
      for (var i = 0; i < dimensi; i++) {
        sisa -= p[i];
        if (sisa < 0) {
          hasil = i;
          break;
        }
      }
      hitungan[hasil]++;
    }
    return hitungan;
  }
}

class BlochVector {
  final double x, y, z;
  const BlochVector(this.x, this.y, this.z);

  double get panjang => sqrt(x * x + y * y + z * z);
}

/// Matriks kompleks 2x2: [[a, b], [c, d]].
class Matriks2 {
  final double aRe, aIm, bRe, bIm, cRe, cIm, dRe, dIm;
  const Matriks2(this.aRe, this.aIm, this.bRe, this.bIm, this.cRe, this.cIm,
      this.dRe, this.dIm);

  static const h = Matriks2(sqrt1_2, 0, sqrt1_2, 0, sqrt1_2, 0, -sqrt1_2, 0);
  static const x = Matriks2(0, 0, 1, 0, 1, 0, 0, 0);
  static const y = Matriks2(0, 0, 0, -1, 0, 1, 0, 0);
  static const z = Matriks2(1, 0, 0, 0, 0, 0, -1, 0);
  static const s = Matriks2(1, 0, 0, 0, 0, 0, 0, 1);
  static const t = Matriks2(1, 0, 0, 0, 0, 0, sqrt1_2, sqrt1_2);

  factory Matriks2.rx(double sudut) {
    final c = cos(sudut / 2), s = sin(sudut / 2);
    return Matriks2(c, 0, 0, -s, 0, -s, c, 0);
  }

  factory Matriks2.ry(double sudut) {
    final c = cos(sudut / 2), s = sin(sudut / 2);
    return Matriks2(c, 0, -s, 0, s, 0, c, 0);
  }

  factory Matriks2.rz(double sudut) {
    final c = cos(sudut / 2), s = sin(sudut / 2);
    return Matriks2(c, -s, 0, 0, 0, 0, c, s);
  }
}
