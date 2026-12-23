import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/app.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/app_update/app_update_controller.dart';
import 'package:omvila_isletme/features/owner/data/subscription_repository.dart';
import 'package:omvila_isletme/features/push/data/push_service.dart';
import 'package:omvila_isletme/features/setup/data/share_images.dart';
import 'package:omvila_isletme/main.dart';
import 'package:omvila_isletme/shared/external_launcher.dart';
import 'package:omvila_isletme/shared/image_crop.dart';
import 'package:omvila_isletme/shared/image_upload.dart';
import 'package:omvila_isletme/shared/key_value_store.dart';
import 'package:omvila_isletme/shared/pickers.dart';
import 'package:omvila_ui/omvila_ui.dart';

import 'fake_cropper.dart';
import 'fake_pickers.dart';
import 'fixtures.dart';

/// Sahte yanıt.
class FakeResponse {
  /// Yanıt.
  const new(this.status, [this.body]);

  /// HTTP durumu.
  final int status;

  /// JSON gövde.
  final Object? body;
}

/// Kayıtlı istek.
class RecordedRequest {
  /// İstek.
  new(this.options, this.body);

  /// Dio seçenekleri.
  final RequestOptions options;

  /// Çözülmüş JSON gövde.
  final Object? body;

  /// Başlık.
  String? header(String name) => options.headers[name]?.toString();
}

/// Sözleşme uçlarını taklit eden HTTP bağdaştırıcısı: üretilmiş istemci
/// gerçek seri hâle getirmeyle çalışır, yalnız ağ sahtedir.
class FakeApi implements HttpClientAdapter {
  final _handlers =
      <String, FutureOr<FakeResponse> Function(RecordedRequest)>{};

  /// Gelen istekler.
  final requests = <RecordedRequest>[];

  /// `on('GET', '/api/v1/manage/today', ...)`.
  void on(
    String method,
    String path,
    FutureOr<FakeResponse> Function(RecordedRequest request) handler,
  ) => _handlers['$method $path'] = handler;

  /// Sabit JSON yanıt.
  void reply(String method, String path, Object? body, {int status = 200}) =>
      on(method, path, (_) => FakeResponse(status, body));

  /// Yola giden istekler.
  List<RecordedRequest> to(String method, String path) => [
    for (final r in requests)
      if (r.options.method == method && r.options.path == path) r,
  ];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    Object? body;
    if (requestStream != null) {
      final bytes = await requestStream.expand((c) => c).toList();
      final multipart = options.contentType?.startsWith('multipart/') ?? false;
      // Çok parçalı gövde (görsel yükleme) ham metin olarak kaydedilir.
      body = bytes.isEmpty
          ? null
          : multipart
          ? latin1.decode(bytes)
          : jsonDecode(utf8.decode(bytes));
    }

    final request = RecordedRequest(options, body);
    requests.add(request);
    final handler = _handlers['${options.method} ${options.path}'];
    final response = handler == null
        ? const FakeResponse(404, {'code': 'not_found'})
        : await handler(request);
    return ResponseBody.fromString(
      response.body == null ? '' : jsonEncode(response.body),
      response.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Bellekte anahtar-değer deposu.
class MemoryKeyValueStore implements KeyValueStore {
  /// Değerler.
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String? value) async =>
      value == null ? values.remove(key) : values[key] = value;
}

/// Açılan dış bağlantıları kaydeder (tel:, sms:).
class FakeLauncher implements ExternalLauncher {
  /// Açılan bağlantılar.
  final opened = <Uri>[];

  @override
  Future<bool> open(Uri url) async {
    opened.add(url);
    return true;
  }
}

/// Uygulamanın tamamını sahte API, depo, push ve sabit saatle kurar.
class Harness {
  /// Sahte API.
  final api = FakeApi();

  /// Depo.
  final store = MemoryKeyValueStore();

  /// Push (varsayılan izin verilmiş; şerit testleri değiştirir).
  FakePushService push = FakePushService(initial: PushPermission.granted);

  /// Dış bağlantılar.
  final launcher = FakeLauncher();

  /// Sistem paylaşımıyla gönderilen görseller (QR kartı, hikâye görseli).
  final sharedImages = <({Uint8List png, String fileName})>[];

  /// Sistem paylaşımıyla gönderilen dosyalar (fatura PDF'i).
  final sharedFiles = <({String fileName, String mimeType})>[];

  /// Galeriden görsel seçici (varsayılan vazgeçer).
  ImagePickerService imagePicker = () async => null;

  /// Saat ve tarih seçici.
  final pickers = FakePickers();

  /// Kırpıcı (çözülen boyut ve çizimler).
  final cropper = FakeImageCropper();

  /// OMVILA aydınlatma metni (`PRIVACY_NOTICE_URL`); varsayılan yok.
  Uri? privacyNoticeUrl;

  /// Kullanım koşulları (`TERMS_OF_USE_URL`); varsayılan yok.
  Uri? termsOfUseUrl;

  /// `X-App-Platform` (T-183); varsayılan yok: başlık ve sürüm denetimi
  /// gönderilmez, istek sayan testler etkilenmez.
  DevicePlatform? appPlatform;

  /// Yüklü sürüm.
  String installedVersion = '1.0.0';

  /// Sözleşme örneğindeki an (Bugün `generatedUtc`).
  Clock clock = FixedClock.parse('2026-11-25T09:10:00Z');

  /// Sağlayıcı ezmeleri.
  List<Override> get overrides => [
    httpAdapterProvider.overrideWithValue(api),
    appPlatformProvider.overrideWithValue(appPlatform),
    installedVersionProvider.overrideWithValue(installedVersion),
    keyValueStoreProvider.overrideWithValue(store),
    pushServiceProvider.overrideWithValue(push),
    clockProvider.overrideWithValue(clock),
    externalLauncherProvider.overrideWithValue(launcher),
    privacyNoticeUrlProvider.overrideWithValue(privacyNoticeUrl),
    termsOfUseUrlProvider.overrideWithValue(termsOfUseUrl),
    imagePickerProvider.overrideWithValue(() => imagePicker()),
    imageCropperProvider.overrideWithValue(cropper),
    shareImageProvider.overrideWithValue(
      (png, fileName) async => sharedImages.add((png: png, fileName: fileName)),
    ),
    pickersProvider.overrideWithValue(pickers),
    shareFileProvider.overrideWithValue(
      (bytes, fileName, mimeType) async =>
          sharedFiles.add((fileName: fileName, mimeType: mimeType)),
    ),
  ];

  /// Yenileme jetonu kayıtlı, oturum ve izin ekranı geçilmiş. İlk giriş
  /// ipuçları (T-184) varsayılan olarak görülmüştür; ekranların tasarım
  /// görüntüleri ipuçsuzdur. `showHints` ile oturumdaki `seenHints` olduğu
  /// gibi kalır (yoksa boş: bütün ipuçları görünür).
  void signIn({
    Map<String, Object?>? session,
    bool promptAsked = true,
    bool showHints = false,
  }) {
    store.values['auth.refreshToken'] = 'rt-1';
    if (promptAsked) {
      store.values['push.asked'] = '1';
    }

    final base = session ?? ownerSessionJson;
    api
      ..reply('POST', '/api/v1/manage/auth/refresh', tokenPairJson)
      ..reply(
        'GET',
        '/api/v1/manage/session',
        showHints ? base : withAllHintsSeen(base),
      );
    for (final hint in HintKey.values) {
      api.reply(
        'PUT',
        '/api/v1/manage/me/hints/${hint.value}',
        null,
        status: 204,
      );
    }
  }

  /// Uygulamayı açar ve yerleşmesini bekler.
  Future<void> pumpApp(WidgetTester tester, {bool settle = true}) async {
    // Tasarım referansı 390×844.
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        retry: noRetry,
        child: const IsletmeApp(),
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }
  }
}
