import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_ui/omvila_ui.dart';

// Kural: T-183, docs/sozlesme/api-kurallari.md § Mobil sürüm denetimi;
// sunucudaki AppVersion (api/.../Domain/AppVersion.cs) ile aynı biçim ve
// sayısal karşılaştırma.
class _Adapter implements HttpClientAdapter {
  new(this.status, this.body);

  final int status;
  final Object body;
  final headers = <Map<String, dynamic>>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    headers.add(Map.of(options.headers));
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/problem+json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _Store implements DismissedUpdateStore {
  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String version) async => value = version;
}

AppVersionPolicy _policy(String min, String rec) => AppVersionPolicy(
  app: MobileApp.customer,
  platform: DevicePlatform.iOS,
  minimumVersion: min,
  recommendedVersion: rec,
  storeUrl: 'https://apps.apple.com/tr/search?term=OMVILA',
);

void main() {
  group('AppVersionNumber', () {
    test('üç sayı, 0–9999, başta sıfır yok', () {
      expect(
        AppVersionNumber.tryParse('1.2.3'),
        const AppVersionNumber(1, 2, 3),
      );
      expect(AppVersionNumber.tryParse('9999.0.0'), isNotNull);
      for (final bad in [
        '1.2',
        '1.2.3.4',
        '01.2.3',
        '10000.0.0',
        'v1.2.3',
        '',
        null,
      ]) {
        expect(AppVersionNumber.tryParse(bad), isNull, reason: '$bad');
      }
    });

    test('yapı eki atılır', () {
      expect(
        AppVersionNumber.tryParse('1.2.3+105'),
        const AppVersionNumber(1, 2, 3),
      );
    });

    test('sayısal karşılaştırma', () {
      expect(
        AppVersionNumber.tryParse('1.9.0')! <
            AppVersionNumber.tryParse('1.10.0')!,
        isTrue,
      );
      expect(
        AppVersionNumber.tryParse('2.0.0')! <
            AppVersionNumber.tryParse('1.99.99')!,
        isFalse,
      );
    });
  });

  test('gerek: en düşüğün altı zorunlu, önerilenin altı şerit', () {
    UpdateNeed need(String installed) => updateNeedFor(
      installed: installed,
      minimum: '1.1.0',
      recommended: '1.2.0',
    );
    expect(need('1.0.9'), UpdateNeed.required);
    expect(need('1.1.0'), UpdateNeed.recommended);
    expect(need('1.2.0'), UpdateNeed.none);
    expect(need('geliştirme'), UpdateNeed.none);
  });

  test('platform başlığı yalnız iOS ve Android', () {
    expect(devicePlatformOf(TargetPlatform.iOS), DevicePlatform.iOS);
    expect(devicePlatformOf(TargetPlatform.android), DevicePlatform.android);
    expect(devicePlatformOf(TargetPlatform.macOS), isNull);
    expect(storeUpdateLabel(DevicePlatform.android), "Google Play'de güncelle");
    expect(storeUpdateLabel(DevicePlatform.iOS), "App Store'da güncelle");
  });

  group('AppUpdateGate', () {
    test(
      'kurala göre şerit; kapatılan sürümde gizli, yenisinde görünür',
      () async {
        final store = _Store();
        var policy = _policy('1.0.0', '1.2.0');
        final gate = AppUpdateGate(
          installed: '1.1.0',
          fetch: () async => policy,
          dismissed: store,
        );
        await gate.check();
        expect(gate.state.showBanner, isTrue);
        expect(gate.state.blocks, isFalse);

        await gate.dismissBanner();
        expect(gate.state.showBanner, isFalse);
        expect(store.value, '1.2.0');
        await gate.check();
        expect(gate.state.showBanner, isFalse);

        policy = _policy('1.0.0', '1.3.0');
        await gate.check();
        expect(gate.state.showBanner, isTrue);
      },
    );

    test('en düşüğün altı engeller', () async {
      final gate = AppUpdateGate(
        installed: '1.0.0',
        fetch: () async => _policy('1.1.0', '1.1.0'),
        dismissed: _Store(),
      );
      await gate.check();
      expect(gate.state.blocks, isTrue);
      expect(gate.state.minimum, '1.1.0');
    });

    test('denetim yapılamazsa engellemez', () async {
      final gate = AppUpdateGate(
        installed: '1.0.0',
        fetch: () async => throw DioException.connectionError(
          requestOptions: RequestOptions(),
          reason: 'çevrimdışı',
        ),
        dismissed: _Store(),
      );
      await gate.check();
      expect(gate.state.need, UpdateNeed.none);
    });

    test('426 meta bilgisiyle engeller', () {
      final gate =
          AppUpdateGate(
            installed: '1.0.0',
            fetch: () async => null,
            dismissed: _Store(),
          )..requireUpdate(
            const ApiProblem(
              status: 426,
              code: 'app_update_required',
              meta: {
                'minimumVersion': '1.1.0',
                'storeUrl': 'https://play.google.com/x',
              },
            ),
          );
      expect(gate.state.blocks, isTrue);
      expect(gate.state.minimum, '1.1.0');
      expect(gate.state.storeUrl, 'https://play.google.com/x');
    });
  });

  group('AppVersionInterceptor', () {
    test('başlıkları ekler, 426 app_update_required bildirir', () async {
      final adapter = _Adapter(426, {
        'code': 'app_update_required',
        'meta': {'minimumVersion': '1.1.0', 'storeUrl': 'https://x'},
      });
      ApiProblem? seen;
      final dio = createOmvilaDio(
        baseUrl: 'http://api.test',
        httpClientAdapter: adapter,
        appVersion: AppVersionInterceptor(
          version: '1.0.0',
          platform: DevicePlatform.android,
          onUpgradeRequired: (p) => seen = p,
        ),
      );
      await expectLater(
        dio.get<Object?>('/api/v1/me/profile'),
        throwsA(isA<DioException>()),
      );
      expect(adapter.headers.single['X-App-Version'], '1.0.0');
      expect(adapter.headers.single['X-App-Platform'], 'Android');
      expect(seen?.meta['minimumVersion'], '1.1.0');
    });

    test('platform yoksa başlık yok; başka 4xx bildirilmez', () async {
      final adapter = _Adapter(400, {'code': 'validation_failed'});
      var calls = 0;
      final dio = createOmvilaDio(
        baseUrl: 'http://api.test',
        httpClientAdapter: adapter,
        appVersion: AppVersionInterceptor(
          version: '1.0.0',
          platform: null,
          onUpgradeRequired: (_) => calls++,
        ),
      );
      await expectLater(dio.get<Object?>('/x'), throwsA(isA<DioException>()));
      expect(adapter.headers.single.containsKey('X-App-Version'), isFalse);
      expect(calls, 0);
    });
  });
}
