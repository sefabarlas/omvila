import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

import '../helpers/golden.dart';

// Kural: components/OtpInput — 6 hane, SMS'ten otomatik doldurma
// (oneTimeCode), kod tamamlanınca kendiliğinden doğrulanır.
void main() {
  testWidgets('yalnız rakam, altı hanede tamamlanır', (tester) async {
    final completed = <String>[];
    await tester.pumpWidget(
      omvilaApp(
        SizedBox(width: 358, child: OtpGirisi(onTamamlandi: completed.add)),
      ),
    );
    await tester.enterText(find.byType(TextField), '48a21');
    await tester.pump();
    expect(find.text('4'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(completed, isEmpty);

    await tester.enterText(find.byType(TextField), '4821073');
    await tester.pump();
    expect(completed, ['482107']);
  });

  testWidgets('otomatik doldurma ipucu ve ekran okuyucu etiketi', (
    tester,
  ) async {
    await tester.pumpWidget(
      omvilaApp(const SizedBox(width: 358, child: OtpGirisi())),
    );
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.autofillHints, [AutofillHints.oneTimeCode]);
    expect(field.keyboardType, TextInputType.number);
    expect(find.bySemanticsLabel('Doğrulama kodu'), findsOneWidget);
  });

  // T-177: kod WhatsApp'tan gelince otomatik doldurma yoktur; kullanıcı
  // panodaki kodu alana uzun basıp yapıştırır.
  group('yapıştırma', () {
    void setClipboard(WidgetTester tester, String text, {List<String>? log}) {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method.startsWith('Clipboard.')) {
            log?.add(call.method);
          }
          return switch (call.method) {
            'Clipboard.getData' => <String, dynamic>{'text': text},
            'Clipboard.hasStrings' => <String, dynamic>{
              'value': text.isNotEmpty,
            },
            _ => null,
          };
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
    }

    Future<void> pumpField(
      WidgetTester tester, {
      TextEditingController? controller,
      ValueChanged<String>? onCompleted,
    }) async {
      await tester.pumpWidget(
        omvilaApp(
          Center(
            child: SizedBox(
              width: 358,
              child: OtpGirisi(
                controller: controller,
                onTamamlandi: onCompleted,
              ),
            ),
          ),
        ),
      );
    }

    Future<void> longPressAndPaste(WidgetTester tester) async {
      await tester.longPress(find.byType(OtpGirisi));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Paste'));
      await tester.pumpAndSettle();
    }

    final mobile = TargetPlatformVariant.only(TargetPlatform.android);
    const both = TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    });

    for (final (text, reason) in [
      ('482193', 'bitişik'),
      ('482 193', 'boşluklu'),
      ('OMVILA kodunuz: 482-193.', 'metin içinde'),
      ('48219307', 'fazla haneli'),
    ]) {
      testWidgets('uzun basıp yapıştırınca kod dolar: $reason', (tester) async {
        final completed = <String>[];
        final controller = TextEditingController();
        addTearDown(controller.dispose);
        setClipboard(tester, text);
        await pumpField(
          tester,
          controller: controller,
          onCompleted: completed.add,
        );

        await longPressAndPaste(tester);

        expect(controller.text, '482193');
        expect(completed, ['482193']);
      }, variant: both);
    }

    testWidgets('dolu alana yapıştırılan yeni kod eskisinin yerine geçer', (
      tester,
    ) async {
      final completed = <String>[];
      final controller = TextEditingController(text: '111111');
      addTearDown(controller.dispose);
      setClipboard(tester, '482 193');
      await pumpField(
        tester,
        controller: controller,
        onCompleted: completed.add,
      );

      await longPressAndPaste(tester);

      expect(controller.text, '482193');
      expect(completed, ['482193']);
    }, variant: both);

    testWidgets('eksik kod yazılanın sonuna eklenir', (tester) async {
      final completed = <String>[];
      final controller = TextEditingController(text: '482');
      addTearDown(controller.dispose);
      setClipboard(tester, '19');
      await pumpField(
        tester,
        controller: controller,
        onCompleted: completed.add,
      );

      await longPressAndPaste(tester);

      expect(controller.text, '48219');
      expect(completed, isEmpty);
    }, variant: both);

    testWidgets('menüde yalnız yapıştırma vardır', (tester) async {
      final controller = TextEditingController(text: '4821');
      addTearDown(controller.dispose);
      setClipboard(tester, '482193');
      await pumpField(tester, controller: controller);

      await tester.longPress(find.byType(OtpGirisi));
      await tester.pumpAndSettle();

      expect(find.text('Paste'), findsOneWidget);
      expect(find.text('Copy'), findsNothing);
      expect(find.text('Cut'), findsNothing);
      expect(find.text('Select all'), findsNothing);
    }, variant: mobile);

    testWidgets('iOS 16+ sistem menüsünü kullanır, yalnız yapıştırma', (
      tester,
    ) async {
      setClipboard(tester, '482193');
      tester.platformDispatcher.supportsShowingSystemContextMenu = true;
      // Kök MediaQuery test başlamadan kurulur; değeri yeniden okusun.
      tester.binding.handleMetricsChanged();
      addTearDown(() {
        tester.platformDispatcher.resetSupportsShowingSystemContextMenu();
        tester.binding.handleMetricsChanged();
      });
      await pumpField(tester);

      await tester.longPress(find.byType(OtpGirisi));
      await tester.pumpAndSettle();

      final menu = tester.widget<SystemContextMenu>(
        find.byType(SystemContextMenu),
      );
      expect(menu.items, const [IOSSystemContextMenuItemPaste()]);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('pano, kullanıcı yapıştırmadan okunmaz', (tester) async {
      final log = <String>[];
      setClipboard(tester, '482193', log: log);
      await pumpField(tester);

      await tester.tap(find.byType(OtpGirisi));
      await tester.pumpAndSettle();
      await tester.longPress(find.byType(OtpGirisi));
      await tester.pumpAndSettle();
      expect(log, isNot(contains('Clipboard.getData')));

      await tester.tap(find.text('Paste'));
      await tester.pumpAndSettle();
      expect(log, contains('Clipboard.getData'));
    }, variant: both);

    testWidgets('dokunma ve uzun basma imleci sondan ayırmaz', (tester) async {
      final controller = TextEditingController(text: '4821');
      addTearDown(controller.dispose);
      setClipboard(tester, '');
      await pumpField(tester, controller: controller);
      final firstBox =
          tester.getTopLeft(find.byType(OtpGirisi)) + const Offset(1, 28);

      await tester.tapAt(firstBox);
      await tester.pumpAndSettle();
      expect(controller.selection.isCollapsed, isTrue);
      expect(controller.selection.baseOffset, 4);

      await tester.longPressAt(firstBox);
      await tester.pumpAndSettle();
      expect(controller.selection.isCollapsed, isTrue);
      expect(controller.selection.baseOffset, 4);
    }, variant: both);
  });

  omvilaGoldenTest(
    'OtpGirisi',
    fileName: 'otp_girisi',
    builder: (_) => Column(
      spacing: OmvilaBosluk.bosluk4,
      children: [
        OtpGirisi(controller: TextEditingController(text: '4821')),
        OtpGirisi(
          controller: TextEditingController(text: '482107'),
          hatali: true,
        ),
      ],
    ),
  );
}
