import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:omvila_isletme/features/push/data/push_service.dart';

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
class FirebasePushService implements PushService {
  /// Firebase açıldıktan sonra `FirebaseMessaging.instance` ile.
  FirebasePushService(this._messaging);

  final FirebaseMessaging _messaging;

  @override
  Future<PushPermission> permission() async =>
      _map((await _messaging.getNotificationSettings()).authorizationStatus);

  @override
  Future<PushPermission> requestPermission() async =>
      _map((await _messaging.requestPermission()).authorizationStatus);

  @override
  Future<String?> token() async {
    try {
      // Sunucu FCM v1 `message.token` ile gönderir (FcmPushSender); FID
      // tabanlı register()/onRegistered o gönderimle uyumlu değil.
      // ignore: deprecated_member_use
      return await _messaging.getToken();
    } on Exception {
      // Çevrimdışı veya Play hizmetleri yok: kayıt jeton yenilenince yapılır.
      return null;
    }
  }

  @override
  // ignore: deprecated_member_use, kayıt jetonu (token() notu).
  Stream<String> get tokenRefreshes => _messaging.onTokenRefresh;

  @override
  Future<void> deleteToken() async {
    try {
      // ignore: deprecated_member_use, kayıt jetonu (token() notu).
      await _messaging.deleteToken();
    } on Exception {
      // Silinemeyen jeton sunucuda başka kullanıcıya geçince pasifleşir.
    }
  }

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

  static PushPermission _map(AuthorizationStatus status) => switch (status) {
    AuthorizationStatus.authorized ||
    AuthorizationStatus.provisional => PushPermission.granted,
    AuthorizationStatus.denied ||
    AuthorizationStatus.deniedPermanently => PushPermission.denied,
    AuthorizationStatus.notDetermined => PushPermission.notDetermined,
  };
}
