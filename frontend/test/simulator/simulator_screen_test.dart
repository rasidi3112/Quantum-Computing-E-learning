import 'package:elearning_qc_app/screens/simulator_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> buka(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: SimulatorScreen()));
  }

  Future<void> ketuk(WidgetTester tester, String kunci) async {
    await tester.tap(find.byKey(ValueKey(kunci)));
    await tester.pumpAndSettle();
  }

  testWidgets('menyusun Bell state dengan mengetuk qubit', (tester) async {
    await buka(tester);
    expect(find.text('100,0%'), findsOneWidget);

    await ketuk(tester, 'palet-h');
    await ketuk(tester, 'qubit-0');
    await ketuk(tester, 'palet-cnot');
    await ketuk(tester, 'qubit-0');
    expect(find.textContaining('Control q0 dipilih'), findsOneWidget);
    await ketuk(tester, 'qubit-1');

    expect(find.text('50,0%'), findsNWidgets(2));
    expect(find.text('0,0%'), findsNWidgets(2));

    await tester.tap(find.byTooltip('Urungkan'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('gate-1-1')), findsNothing);
  });

  testWidgets('menghapus gate, lalu mengurungkannya', (tester) async {
    await buka(tester);
    await ketuk(tester, 'palet-x');
    await ketuk(tester, 'qubit-1');
    await ketuk(tester, 'gate-0-1');
    await tester.tap(find.text('Hapus gate'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('gate-0-1')), findsNothing);

    await tester.tap(find.byTooltip('Urungkan'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('gate-0-1')), findsOneWidget);
  });

  testWidgets('semua contoh dan tampilan hasil dapat dibuka', (tester) async {
    await buka(tester);
    for (final preset in ['GHZ', 'Grover 2 Qubit']) {
      await tester.ensureVisible(find.text(preset));
      await tester.tap(find.text(preset));
      await tester.pumpAndSettle();
      for (final hasil in ['Bloch Sphere', 'Amplitudo', 'Pengukuran']) {
        await tester.ensureVisible(find.text(hasil));
        await tester.tap(find.text(hasil));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Ukur Circuit'));
      await tester.pumpAndSettle();
      expect(find.text('Ukur Lagi'), findsOneWidget);
    }
    expect(find.text('1000'), findsOneWidget);
  });
}
