import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omvila_ui/omvila_ui.dart';

import '../helpers/golden.dart';

// Kural: tasarım ProfilTema / Ayarlar — Açık, Koyu, Sistem sırasıyla;
// kayıt yoksa Sistem; seçim anında bildirilir.
void main() {
  test('depo değeri tercihe döner; bilinmeyen değer Sistem', () {
    expect(OmvilaTemaTercihi.fromKod('acik'), OmvilaTemaTercihi.acik);
    expect(OmvilaTemaTercihi.fromKod('koyu'), OmvilaTemaTercihi.koyu);
    expect(OmvilaTemaTercihi.fromKod('sistem'), OmvilaTemaTercihi.sistem);
    expect(OmvilaTemaTercihi.fromKod(null), OmvilaTemaTercihi.sistem);
    expect(OmvilaTemaTercihi.fromKod('mavi'), OmvilaTemaTercihi.sistem);
  });

  test('ThemeMode karşılıkları', () {
    expect(OmvilaTemaTercihi.acik.themeMode, ThemeMode.light);
    expect(OmvilaTemaTercihi.koyu.themeMode, ThemeMode.dark);
    expect(OmvilaTemaTercihi.sistem.themeMode, ThemeMode.system);
  });

  testWidgets('seçenekler sırayla; dokununca bildirir', (tester) async {
    OmvilaTemaTercihi? secilen;
    await tester.pumpWidget(
      omvilaApp(
        OmvilaTemaSecici(
          secili: OmvilaTemaTercihi.sistem,
          onSecildi: (t) => secilen = t,
        ),
      ),
    );
    final xs = [
      for (final e in ['Açık', 'Koyu', 'Sistem'])
        tester.getCenter(find.text(e)).dx,
    ];
    expect(xs, orderedEquals([...xs]..sort()));
    expect(find.text(OmvilaTemaTercihi.aciklama), findsOneWidget);
    expect(
      tester.getSemantics(find.text('Sistem')),
      isSemantics(isSelected: true, isButton: true),
    );
    await tester.tap(find.text('Koyu'));
    expect(secilen, OmvilaTemaTercihi.koyu);
  });

  testWidgets('açıklama istenirse segmentin üstünde', (tester) async {
    Future<bool> ustte({required bool aciklamaUstte}) async {
      await tester.pumpWidget(
        omvilaApp(
          OmvilaTemaSecici(
            aciklamaUstte: aciklamaUstte,
            secili: OmvilaTemaTercihi.sistem,
            onSecildi: (_) {},
          ),
        ),
      );
      return tester.getTopLeft(find.text(OmvilaTemaTercihi.aciklama)).dy <
          tester.getTopLeft(find.text('Açık')).dy;
    }

    expect(await ustte(aciklamaUstte: false), isFalse);
    expect(await ustte(aciklamaUstte: true), isTrue);
  });

  omvilaGoldenTest(
    'OmvilaTemaSecici',
    fileName: 'tema_secici',
    builder: (_) => OmvilaTemaSecici(
      secili: OmvilaTemaTercihi.sistem,
      onSecildi: (_) {},
    ),
  );
}
