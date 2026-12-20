import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

import '../helpers/golden.dart';

// Kural: T-182; design/ekranlar/*/GuncellemeZorunlu ve MainGuncellemeVar.
const _aciklama =
    'Kullandığınız sürüm artık desteklenmiyor. Randevularınız yerinde; '
    'güncelledikten sonra kaldığınız yerden devam edersiniz.';

GuncellemeZorunluEkrani _ekran({
  VoidCallback? onGuncelle,
  VoidCallback? onIkincil,
  bool ikincil = false,
}) => GuncellemeZorunluEkrani(
  aciklama: _aciklama,
  magazaEtiketi: "App Store'da güncelle",
  yukluSurum: '1.0.0',
  gerekenSurum: '1.1.0',
  onGuncelle: onGuncelle ?? () {},
  ikon: Icons.refresh,
  guncelleIkonu: Icons.arrow_forward,
  ikincilEtiket: ikincil ? 'Salon panelini aç' : null,
  ikincilIkon: ikincil ? Icons.language : null,
  onIkincil: onIkincil,
);

void main() {
  testWidgets('zorunlu ekran: metinler ve eylemler', (tester) async {
    var store = 0;
    var panel = 0;
    await tester.pumpWidget(
      omvilaApp(
        _ekran(
          onGuncelle: () => store++,
          onIkincil: () => panel++,
          ikincil: true,
        ),
      ),
    );
    expect(find.text('Uygulamayı güncelleyin'), findsOneWidget);
    expect(
      find.text('Yüklü sürüm 1.0.0 · Gereken en az 1.1.0'),
      findsOneWidget,
    );
    await tester.tap(find.text("App Store'da güncelle"));
    await tester.tap(find.text('Salon panelini aç'));
    expect((store, panel), (1, 1));
  });

  testWidgets('ikincil eylem verilmezse tek buton', (tester) async {
    await tester.pumpWidget(omvilaApp(_ekran()));
    expect(find.byType(OmvilaButon), findsOneWidget);
  });

  testWidgets('şerit: Güncelle ve kapat', (tester) async {
    var update = 0;
    var close = 0;
    await tester.pumpWidget(
      omvilaApp(
        GuncellemeSeridi(
          metin: 'Mağazadan güncelleyebilirsiniz.',
          onGuncelle: () => update++,
          onKapat: () => close++,
          ikon: Icons.auto_awesome,
          kapatIkonu: Icons.close,
        ),
      ),
    );
    await tester.tap(find.text('Güncelle'));
    await tester.tap(find.byTooltip('Şeridi kapat'));
    expect((update, close), (1, 1));
  });

  omvilaGoldenTest(
    'GuncellemeZorunluEkrani',
    fileName: 'guncelleme_zorunlu',
    builder: (_) => SizedBox(height: 560, child: _ekran(ikincil: true)),
  );

  omvilaGoldenTest(
    'GuncellemeSeridi',
    fileName: 'guncelleme_seridi',
    builder: (_) => GuncellemeSeridi(
      metin: 'Gün sonunda güncelleyebilirsiniz.',
      onGuncelle: () {},
      onKapat: () {},
      ikon: Icons.auto_awesome,
      kapatIkonu: Icons.close,
    ),
  );
}
