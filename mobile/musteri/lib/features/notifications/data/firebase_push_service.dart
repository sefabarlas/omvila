import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:omvila_musteri/features/notifications/data/push_service.dart';
import 'package:url_launcher/url_launcher.dart';

/// Firebase'i açar ve FCM push katmanını döner. Firebase yapılandırması
/// yoksa (google-services.json'suz derleme, GoogleService-Info.plist'siz iOS)
/// başlatma hata verir; uygulama bugünkü gibi jetonsuz [FakePushService] ile
/// açılır (T-134 (6)).
Future<PushService> createPushService({
  Future<void> Function() initializeFirebase = _initializeFirebase,
  PushService Function()? firebase,
}) async {
  try {
    await initializeFirebase();
    return firebase?.call() ?? FirebasePushService(FirebaseMessaging.instance);
  } on Exception {
    return FakePushService();
  }
}

Future<void> _initializeFirebase() => Firebase.initializeApp();

/// FCM ile push: izin, jeton, jeton yenilenmesi ve bildirime dokunma
/// (soğuk açılış getInitialMessage, arka plan onMessageOpenedApp).
final class FirebasePushService implements PushService {
  /// Firebase açıldıktan sonra `FirebaseMessaging.instance` ile.
  new(this._messaging);

  final FirebaseMessaging _messaging;

  /// iOS'ta APNs jetonu izinden birkaç saniye sonra gelir; o gelmeden
  /// getToken `apns-token-not-set` hatası verir.
  static const _apnsWait = Duration(seconds: 10);
  static const _apnsPoll = Duration(milliseconds: 500);

  @override
  bool get supported => true;

  /// Android bildirim ayarı (MainActivity).
  static const _settings = MethodChannel('com.omvila.app/settings');

  @override
  Future<PushPermission> permission() async =>
      _map((await _messaging.getNotificationSettings()).authorizationStatus);

  @override
  Future<PushPermission> requestPermission() async =>
      _map((await _messaging.requestPermission()).authorizationStatus);

  @override
  Future<String?> token() async {
    try {
      if (defaultTargetPlatform == TargetPlatform.iOS &&
          !await _waitForApnsToken()) {
        return null;
      }

      // Sunucu FCM v1 `message.token` ile gönderir (FcmPushSender); FID
      // tabanlı register()/onRegistered o gönderimle uyumlu değil.
      // ignore: deprecated_member_use
      return await _messaging.getToken();
    } on Exception {
      // Çevrimdışı veya Play hizmetleri yok: kayıt jeton yenilenince yapılır.
      return null;
    }
  }

  Future<bool> _waitForApnsToken() async {
    for (var waited = Duration.zero; waited < _apnsWait; waited += _apnsPoll) {
      if (await _messaging.getAPNSToken() != null) {
        return true;
      }

      await Future<void>.delayed(_apnsPoll);
    }

    return await _messaging.getAPNSToken() != null;
  }

  @override
  // ignore: deprecated_member_use, kayıt jetonu (token() notu).
  Stream<String> get tokenRefreshes => _messaging.onTokenRefresh;

  @override
  Stream<PushTarget> get openedTargets async* {
    final initial = await _messaging.getInitialMessage();
    if (initial != null) {
      final target = pushTargetFromData(initial.data);
      if (target != null) {
        yield target;
      }
    }

    await for (final message in FirebaseMessaging.onMessageOpenedApp) {
      final target = pushTargetFromData(message.data);
      if (target != null) {
        yield target;
      }
    }
  }

  @override
  Future<void> openSystemSettings() async {
    try {
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        await launchUrl(Uri.parse('app-settings:'));
      } else {
        await _settings.invokeMethod<void>('openNotificationSettings');
      }
    } on Exception {
      // Ayar açılamazsa şerit yerinde kalır.
    }
  }

  static PushPermission _map(AuthorizationStatus status) => switch (status) {
    AuthorizationStatus.authorized ||
    AuthorizationStatus.provisional => PushPermission.granted,
    AuthorizationStatus.denied ||
    AuthorizationStatus.deniedPermanently => PushPermission.denied,
    AuthorizationStatus.notDetermined => PushPermission.notDetermined,
  };
}
