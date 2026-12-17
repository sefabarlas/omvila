import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

// Kural: tasarım UrunDetay — büyük başlık sağdaki yuvarlak eylem düğmesine
// değmez; uzun çok sözcüklü başlık (ürün adı) okunamayacak kadar küçülmez,
// alt satıra sarar.
void main() {
  const trailingKey = Key('trailing');
  const short = 'Nem maskesi 200 ml';
  const long =
      'Onarıcı keratin bakım maskesi kuru ve yıpranmış saçlar için 500 ml';

  Future<void> pump(
    WidgetTester tester,
    String title, {
    required double width,
    double textScale = 1,
  }) async {
    tester.view
      ..physicalSize = Size(width, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: OmvilaTema.acik(),
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(width, 844),
            textScaler: TextScaler.linear(textScale),
          ),
          child: Scaffold(
            body: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: OmvilaBosluk.bosluk4,
              ),
              child: ScreenTitle(
                title: title,
                eyebrow: 'Lumen · barkod 8680001234574',
                trailing: const SizedBox(
                  key: trailingKey,
                  width: 44,
                  height: 44,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  for (final width in [320.0, 390.0]) {
    for (final scale in [1.0, 1.3]) {
      for (final title in [short, long]) {
        testWidgets(
          'başlık düğmeye değmez ($width pt, $scale×, ${title.length} harf)',
          (tester) async {
            await pump(tester, title, width: width, textScale: scale);

            final titleRect = tester.getRect(find.text(title));
            final buttonRect = tester.getRect(find.byKey(trailingKey));
            expect(
              titleRect.right + OmvilaBosluk.bosluk2,
              lessThanOrEqualTo(buttonRect.left),
            );
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }

  testWidgets('uzun ürün adı küçülmek yerine alt satıra sarar', (tester) async {
    await pump(tester, long, width: 390);

    final height = tester.getSize(find.text(long)).height;
    final lineHeight =
        OmvilaYazi.buyukBaslik.fontSize! * OmvilaYazi.buyukBaslik.height!;
    expect(height, greaterThan(lineHeight * 1.5));
  });
}
