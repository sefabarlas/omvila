import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omvila_ui/omvila_ui.dart';

// Kural: sistem açılış ekranı amblemi ekranın ortasında çizer; Flutter açılışı
// aynı yerden başlar, amblem tasarımdaki yerine kayar, gerisi belirir.
// Azaltılmış harekette kayma yok (motion.dart).
void main() {
  const amblemKey = Key('amblem');

  Widget ekran({VoidCallback? onBitti, bool azaltilmis = false}) => MaterialApp(
    theme: OmvilaTema.acik(),
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(disableAnimations: azaltilmis),
        child: AcilisGirisi(
          onBitti: onBitti,
          child: const Scaffold(
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 100),
                AcilisAmblemi(
                  child: SizedBox(key: amblemKey, width: 58, height: 58),
                ),
                AcilisBelirme(child: Text('OMVILA')),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Offset cizilenMerkez(WidgetTester tester) {
    final box = tester.renderObject<RenderBox>(find.byKey(amblemKey));
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  double opaklik(WidgetTester tester) => tester
      .widget<FadeTransition>(
        find
            .ancestor(
              of: find.text('OMVILA'),
              matching: find.byType(FadeTransition),
            )
            .first,
      )
      .opacity
      .value;

  testWidgets('ilk karede amblem ekranın ortasında, yazı görünmez', (
    tester,
  ) async {
    await tester.pumpWidget(ekran());
    final ekranOrtasi = tester.view.physicalSize / tester.view.devicePixelRatio;
    expect(cizilenMerkez(tester), ekranOrtasi.center(Offset.zero));
    expect(opaklik(tester), 0);
  });

  testWidgets('hareket bitince amblem yerinde, yazı görünür, onBitti', (
    tester,
  ) async {
    var bitti = 0;
    await tester.pumpWidget(ekran(onBitti: () => bitti++));
    await tester.pumpAndSettle();
    expect(cizilenMerkez(tester), const Offset(29, 100 + 29));
    expect(opaklik(tester), 1);
    expect(bitti, 1);
  });

  testWidgets('azaltılmış harekette amblem kaymaz', (tester) async {
    await tester.pumpWidget(ekran(azaltilmis: true));
    expect(cizilenMerkez(tester), const Offset(29, 100 + 29));
    await tester.pumpAndSettle();
  });

  testWidgets('AcilisGirisi dışında amblem ve yazı olduğu gibi', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Column(
          children: [
            AcilisAmblemi(child: SizedBox(key: amblemKey, width: 58)),
            AcilisBelirme(child: Text('OMVILA')),
          ],
        ),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(Column),
        matching: find.byType(FadeTransition),
      ),
      findsNothing,
    );
  });

  testWidgets('OnYukluCizim ilk karede verilen kenarda çizilir', (
    tester,
  ) async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawRect(
      const Rect.fromLTWH(0, 0, 200, 200),
      Paint(),
    );
    final resim = recorder.endRecording();
    addTearDown(resim.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: OnYukluCizim(
            resim: resim,
            cizimBoyutu: const Size(200, 200),
            boyut: 58,
            etiket: 'OMVILA',
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(OnYukluCizim)), const Size(58, 58));
    expect(find.bySemanticsLabel('OMVILA'), findsOneWidget);
  });
}
