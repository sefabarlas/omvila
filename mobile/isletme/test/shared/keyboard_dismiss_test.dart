import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/shared/keyboard_dismiss.dart';

// Kural (#480, #530): alanın dışına basmak klavyeyi kapatır; alanın
// "Yapıştır" menüsü ve seçim tutamaçları alanın parçasıdır, onlara basmak
// odağı bırakmaz (yoksa menü parmak kalkmadan kapanır, yapıştırma olmaz).
void main() {
  Future<TextEditingController> pumpField(WidgetTester tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => switch (call.method) {
        'Clipboard.getData' => {'text': 'TR29 0006 4000 0011 2345 6789 01'},
        'Clipboard.hasStrings' => {'value': true},
        _ => null,
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => KeyboardDismiss(child: child!),
        home: Scaffold(
          body: Column(
            children: [
              const SizedBox(height: 200),
              TextField(controller: controller),
              const SizedBox(height: 200, child: Text('Boşluk')),
            ],
          ),
        ),
      ),
    );
    return controller;
  }

  bool focused() =>
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<EditableText>() !=
      null;

  testWidgets('dışarı basınca odak bırakılır', (tester) async {
    await pumpField(tester);
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(focused(), isTrue);
    await tester.tap(find.text('Boşluk'));
    await tester.pumpAndSettle();
    expect(focused(), isFalse);
  });

  testWidgets('Yapıştır menüsüne basmak odağı bırakmaz, yapıştırır', (
    tester,
  ) async {
    final controller = await pumpField(tester);
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    await tester.longPress(find.byType(TextField));
    await tester.pumpAndSettle();
    final paste = find.text('Paste');
    expect(paste, findsOneWidget);

    // Gerçek parmak: basma ile kaldırma arasında kareler çizilir.
    final gesture = await tester.startGesture(tester.getCenter(paste));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(controller.text, 'TR29 0006 4000 0011 2345 6789 01');
    expect(focused(), isTrue);
  });
}
