import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../simulator/quantum_circuit.dart';
import '../simulator/quantum_state.dart';
import '../theme/app_colors.dart';
import '../widgets/simulator/bloch_sphere.dart';
import '../widgets/simulator/circuit_view.dart';
import '../widgets/simulator/format.dart';
import '../widgets/simulator/outcome_bars.dart';
import '../widgets/state_view.dart';

enum _Hasil {
  peluang('Peluang'),
  ukur('Pengukuran'),
  bloch('Bloch Sphere'),
  amplitudo('Amplitudo');

  final String label;
  const _Hasil(this.label);
}

class SimulatorScreen extends StatefulWidget {
  const SimulatorScreen({super.key});

  @override
  State<SimulatorScreen> createState() => _SimulatorScreenState();
}

class _SimulatorScreenState extends State<SimulatorScreen> {
  static const _pilihanShots = [100, 1000, 10000];

  QuantumCircuit _circuit = const QuantumCircuit(2);
  late QuantumState _state = _circuit.jalankan();
  final List<QuantumCircuit> _riwayat = [];
  CircuitPreset? _preset;

  GateType _gate = GateType.h;
  int? _qubitPertama;

  _Hasil _hasil = _Hasil.peluang;
  int _shots = 1000;
  List<int>? _hitungan;

  void _terapkan(QuantumCircuit baru, {CircuitPreset? preset}) {
    setState(() {
      _circuit = baru;
      _state = baru.jalankan();
      _preset = preset;
      _qubitPertama = null;
      _hitungan = null;
    });
  }

  void _ubah(QuantumCircuit baru, {CircuitPreset? preset}) {
    _riwayat.add(_circuit);
    _terapkan(baru, preset: preset);
  }

  void _urungkan() => _terapkan(_riwayat.removeLast());

  void _pilihGate(GateType gate) {
    setState(() {
      _gate = gate;
      _qubitPertama = null;
    });
  }

  void _ketukQubit(int qubit) {
    if (_circuit.penuh) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(
            content: Text(
                'Circuit sudah mencapai ${QuantumCircuit.maksOperasi} gate')));
      return;
    }
    HapticFeedback.selectionClick();

    if (!_gate.duaQubit) {
      _ubah(_circuit.tambah(CircuitOperation(_gate, qubit)));
      return;
    }
    final pertama = _qubitPertama;
    if (pertama == null) {
      setState(() => _qubitPertama = qubit);
    } else if (pertama == qubit) {
      setState(() => _qubitPertama = null);
    } else {
      _ubah(_circuit.tambah(CircuitOperation(_gate, qubit, pasangan: pertama)));
    }
  }

  void _ketukGate(int indeks) {
    final awal = _circuit;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => _GateSheet(
        operasi: _circuit.operasi[indeks],
        onSudut: (sudut) => _terapkan(
            awal.ganti(indeks, awal.operasi[indeks].denganSudut(sudut))),
        onHapus: () {
          Navigator.pop(sheetContext);
          _terapkan(awal.hapus(indeks));
        },
      ),
    ).whenComplete(() {
      // Seluruh geseran sudut dicatat sebagai satu langkah urungkan
      if (!identical(awal, _circuit)) setState(() => _riwayat.add(awal));
    });
  }

  void _ukur() => setState(() => _hitungan = _state.ukur(_shots));

  String get _petunjuk {
    if (!_gate.duaQubit)
      return 'Ketuk garis qubit untuk memasang ${_gate.nama}.';
    if (_gate == GateType.swap) {
      return _qubitPertama == null
          ? 'Ketuk qubit pertama yang akan ditukar.'
          : 'Ketuk qubit kedua.';
    }
    return _qubitPertama == null
        ? 'Ketuk qubit control untuk ${_gate.nama}.'
        : 'Control q$_qubitPertama dipilih. Ketuk qubit target.';
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                children: [
                  _buildPreset(),
                  const SizedBox(height: 16),
                  _buildCircuit(),
                  const SizedBox(height: 16),
                  _buildHasil(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
      decoration: const BoxDecoration(
        gradient: AppColors.headerGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quantum Simulator',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Susun circuit dan lihat hasilnya langsung',
            style: TextStyle(color: Colors.white.withOpacity(0.9)),
          ),
        ],
      ),
    );
  }

  Widget _judul(String teks) => Text(
        teks,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: AppColors.text,
        ),
      );

  Widget _buildPreset() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _judul('Contoh circuit'),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final preset in CircuitPreset.semua)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _PilihanChip(
                    label: preset.nama,
                    terpilih: _preset == preset,
                    onPilih: () => _ubah(preset.circuit, preset: preset),
                  ),
                ),
            ],
          ),
        ),
        if (_preset != null) ...[
          const SizedBox(height: 8),
          Text(
            _preset!.penjelasan,
            style: const TextStyle(color: AppColors.textMuted, height: 1.5),
          ),
        ],
      ],
    );
  }

  Widget _buildCircuit() {
    final n = _circuit.jumlahQubit;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Kurangi qubit',
                onPressed: n > QuantumCircuit.minQubit
                    ? () => _ubah(_circuit.ubahQubit(n - 1))
                    : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text('$n qubit',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              IconButton(
                tooltip: 'Tambah qubit',
                onPressed: n < QuantumCircuit.maksQubit
                    ? () => _ubah(_circuit.ubahQubit(n + 1))
                    : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Urungkan',
                onPressed: _riwayat.isEmpty ? null : _urungkan,
                icon: const Icon(Icons.undo_rounded),
              ),
              IconButton(
                tooltip: 'Kosongkan circuit',
                onPressed: _circuit.operasi.isEmpty
                    ? null
                    : () => _ubah(QuantumCircuit(n)),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
          CircuitView(
            circuit: _circuit,
            qubitTerpilih: _qubitPertama,
            onKetukQubit: _ketukQubit,
            onKetukGate: _ketukGate,
          ),
          const Divider(height: 24),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final gate in GateType.values)
                if (!gate.duaQubit || n > 1) _buildTombolGate(gate),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _petunjuk,
            style: const TextStyle(
                color: AppColors.primary, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            _gate.keterangan,
            style: const TextStyle(
                color: AppColors.textMuted, fontSize: 13, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildTombolGate(GateType gate) {
    final terpilih = _gate == gate;
    return Tooltip(
      message: gate.nama,
      child: Semantics(
        selected: terpilih,
        child: Material(
          color: terpilih ? AppColors.primary : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(
                color: terpilih ? AppColors.primary : AppColors.border),
          ),
          child: InkWell(
            key: ValueKey('palet-${gate.name}'),
            borderRadius: BorderRadius.circular(8),
            onTap: () => _pilihGate(gate),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(
                child: Text(
                  gate.simbol,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: terpilih ? Colors.white : AppColors.text,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHasil() {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final hasil in _Hasil.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _PilihanChip(
                      label: hasil.label,
                      terpilih: _hasil == hasil,
                      onPilih: () => setState(() => _hasil = hasil),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildIsiHasil(),
        ],
      ),
    );
  }

  Widget _buildIsiHasil() {
    final label = List.generate(_state.dimensi, _state.label);
    final peluang = _state.peluang;

    switch (_hasil) {
      case _Hasil.peluang:
        return OutcomeBars(
          label: label,
          nilai: peluang,
          teksNilai: (i) => formatPersen(peluang[i]),
        );
      case _Hasil.ukur:
        return _buildPengukuran(label, peluang);
      case _Hasil.bloch:
        return Center(
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 20,
            children: [
              for (var q = 0; q < _circuit.jumlahQubit; q++)
                BlochSphere(qubit: q, vektor: _state.bloch(q)),
            ],
          ),
        );
      case _Hasil.amplitudo:
        return _buildAmplitudo(label, peluang);
    }
  }

  Widget _buildPengukuran(List<String> label, List<double> peluang) {
    final hitungan = _hitungan;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final shots in _pilihanShots)
              _PilihanChip(
                label: '$shots kali',
                terpilih: _shots == shots,
                onPilih: () => setState(() {
                  _shots = shots;
                  _hitungan = null;
                }),
              ),
          ],
        ),
        const SizedBox(height: 12),
        PrimaryButton(
          label: hitungan == null ? 'Ukur Circuit' : 'Ukur Lagi',
          icon: Icons.play_arrow_rounded,
          onPressed: _ukur,
        ),
        const SizedBox(height: 16),
        if (hitungan == null)
          const Text(
            'Setiap pengukuran memberi satu hasil acak. Ulangi berkali-kali '
            'untuk melihat polanya mendekati peluang teoretis.',
            style: TextStyle(color: AppColors.textMuted, height: 1.5),
          )
        else ...[
          OutcomeBars(
            label: label,
            nilai: hitungan.map((h) => h / _shots).toList(),
            acuan: peluang,
            teksNilai: (i) => '${hitungan[i]}',
          ),
          const SizedBox(height: 8),
          const Text(
            'Batang: jumlah hasil pengukuran. Garis tegak: peluang teoretis.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      ],
    );
  }

  Widget _buildAmplitudo(List<String> label, List<double> peluang) {
    return Column(
      children: [
        for (var i = 0; i < label.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 58,
                  child: Text(
                    '|${label[i]}⟩',
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, color: AppColors.text),
                  ),
                ),
                Expanded(
                  child: Text(
                    '${formatAngka(_state.re(i), 3)} '
                    '${_state.im(i) < -0.0005 ? '−' : '+'} '
                    '${formatAngka(_state.im(i).abs(), 3)}i',
                    style: const TextStyle(color: AppColors.text),
                  ),
                ),
                Text(
                  peluang[i] < 1e-9
                      ? 'fase –'
                      : 'fase ${formatDerajat(atan2(_state.im(i), _state.re(i)))}',
                  style:
                      const TextStyle(color: AppColors.textMuted, fontSize: 13),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PilihanChip extends StatelessWidget {
  final String label;
  final bool terpilih;
  final VoidCallback onPilih;

  const _PilihanChip({
    required this.label,
    required this.terpilih,
    required this.onPilih,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: terpilih,
      onSelected: (_) => onPilih(),
      showCheckmark: false,
      backgroundColor: Colors.white,
      selectedColor: AppColors.primary,
      side: BorderSide(color: terpilih ? AppColors.primary : AppColors.border),
      labelStyle: TextStyle(
        color: terpilih ? Colors.white : AppColors.text,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

/// Detail gate yang sudah terpasang, dengan pengatur sudut untuk gate rotasi.
class _GateSheet extends StatefulWidget {
  final CircuitOperation operasi;
  final ValueChanged<double> onSudut;
  final VoidCallback onHapus;

  const _GateSheet({
    required this.operasi,
    required this.onSudut,
    required this.onHapus,
  });

  @override
  State<_GateSheet> createState() => _GateSheetState();
}

class _GateSheetState extends State<_GateSheet> {
  // Kelipatan 15° agar sudut umum seperti 45° dan 90° mudah dipilih
  static const _langkah = 24;
  late double _sudut = widget.operasi.sudut;

  @override
  Widget build(BuildContext context) {
    final op = widget.operasi;
    final posisi = op.pasangan == null
        ? 'Qubit q${op.target}'
        : op.gate == GateType.swap
            ? 'Qubit q${op.pasangan} dan q${op.target}'
            : 'Control q${op.pasangan}, target q${op.target}';

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              op.gate.nama,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 4),
            Text(posisi, style: const TextStyle(color: AppColors.textMuted)),
            const SizedBox(height: 12),
            Text(op.gate.keterangan, style: const TextStyle(height: 1.5)),
            if (op.gate.punyaSudut) ...[
              const SizedBox(height: 16),
              Text('Sudut ${formatDerajat(_sudut)}',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              Slider(
                value: _sudut,
                max: 2 * pi,
                divisions: _langkah,
                activeColor: AppColors.primary,
                label: formatDerajat(_sudut),
                onChanged: (nilai) {
                  setState(() => _sudut = nilai);
                  widget.onSudut(nilai);
                },
              ),
            ],
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: widget.onHapus,
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Hapus gate'),
            ),
          ],
        ),
      ),
    );
  }
}
