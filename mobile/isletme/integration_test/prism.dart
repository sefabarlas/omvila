import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/app_update/app_update_controller.dart';
import 'package:omvila_isletme/shared/external_launcher.dart';
import 'package:omvila_isletme/shared/key_value_store.dart';
import 'package:omvila_ui/omvila_ui.dart';

// Prism mock'a karşı uçtan uca akışın bağımlılıkları
// (docs/standartlar/test-stratejisi.md § Flutter entegrasyon). İstekler gerçek
// HTTP ile `--dart-define=API_URL` adresindeki Prism'e gider (masaüstünde ve
// flutter_tester'da http://127.0.0.1:4010; Prism yalnız IPv4 dinler). Yalnız
// cihaza bağlı katmanlar (güvenli depo, tel:/sms:) ve saat değiştirilir; push
// zaten sahte (K4).

/// Sözleşme örnekleriyle uyumlu sabit saat: 25 Kasım 2026 Çarşamba 12:10
/// İstanbul (Bugün örneğinde sıradaki randevu 13:00).
final prismClock = FixedClock.parse('2026-11-25T09:10:00Z');

/// Bellekte depo (flutter_secure_storage yerine).
final class MemoryStore implements KeyValueStore {
  final _values = <String, String>{};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String? value) async {
    if (value == null) {
      _values.remove(key);
    } else {
      _values[key] = value;
    }
  }
}

/// tel:/sms: açmaz.
final class NoLauncher implements ExternalLauncher {
  @override
  Future<bool> open(Uri url) async => false;
}

/// Belirli yollara Prism'in adlı örneğini istetir (`Prefer: example=…`);
/// öteki istekler olduğu gibi gider. Örnek: kayıtlı olmayan numarada
/// manageVerifyOtp `kayitGerekli` (SignupRequired) döner.
final class PreferExampleAdapter implements HttpClientAdapter {
  new(this.examples);

  /// Yol (`/api/v1/...`) → örnek adı.
  final Map<String, String> examples;
  final _inner = IOHttpClientAdapter();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    final name = examples[options.uri.path];
    if (name != null) {
      options.headers['Prefer'] = 'example=$name';
    }

    return _inner.fetch(options, requestStream, cancelFuture);
  }

  @override
  void close({bool force = false}) => _inner.close(force: force);
}

/// Uygulamanın Prism için sağlayıcı değişiklikleri; [examples] verilirse
/// o yollar adlı örnekle yanıtlanır.
List<Override> prismOverrides({Map<String, String> examples = const {}}) => [
  keyValueStoreProvider.overrideWithValue(MemoryStore()),
  clockProvider.overrideWithValue(prismClock),
  // Prism'in sürüm kuralı örneği (en düşük 1.0.0, önerilen 1.1.0);
  // `APP_VERSION` verilmeyen derleme 0.1.0 sayılıp güncelleme ekranına
  // takılmasın (T-183).
  installedVersionProvider.overrideWithValue('1.1.0'),
  externalLauncherProvider.overrideWithValue(NoLauncher()),
  if (examples.isNotEmpty)
    httpAdapterProvider.overrideWithValue(PreferExampleAdapter(examples)),
];

/// [until] görünene kadar (gerçek HTTP; pumpAndSettle ağ beklemez) en çok
/// 5 sn bekler, sonra ekran oturur.
Future<void> settleNetwork(WidgetTester tester, {required Finder until}) async {
  for (var i = 0; i < 100 && until.evaluate().isEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }

  await tester.pumpAndSettle();
}

/// Metne dokunur (görünür değilse kaydırır) ve [expect] metnini bekler.
Future<void> tapText(
  WidgetTester tester,
  String text, {
  required String expect,
}) async {
  final finder = find.text(text).last;
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await settleNetwork(tester, until: find.text(expect));
}

/// Telefon ekranı (390×844).
void usePhone(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
