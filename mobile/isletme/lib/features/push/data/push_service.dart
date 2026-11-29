import 'dart:async';

/// Bildirim izni durumu.
enum PushPermission {
  /// Henüz sorulmadı.
  notDetermined,

  /// İzin verildi.
  granted,

  /// Reddedildi.
  denied,
}

/// Bildirime dokununca açılacak ekran.
sealed class PushTarget {
  const PushTarget();
}

/// Randevu ayrıntısı (yeni randevu, onay bekliyor, kapora).
final class AppointmentTarget extends PushTarget {
  /// Randevu hedefi.
  const AppointmentTarget(this.appointmentId);

  /// Randevu kimliği.
  final String appointmentId;
}

/// Bildirim verisindeki kayıt türü (api NotificationReference.Appointment).
const appointmentReferenceType = 'Appointment';

/// FCM `data` alanından hedef: `referenceType` + `referenceId`
/// (api DispatchNotifications.PushData). Tanınmayan bildirim yalnız
/// uygulamayı açar (null).
PushTarget? pushTargetFromData(Map<String, dynamic> data) {
  final id = data['referenceId'];
  if (data['referenceType'] == appointmentReferenceType &&
      id is String &&
      id.isNotEmpty) {
    return AppointmentTarget(id);
  }

  return null;
}

/// Push katmanı. Üretimde `FirebasePushService` (FCM); Firebase
/// yapılandırması yoksa (google-services.json'suz derleme, iOS) ve testte
/// [FakePushService] (T-134 (6)).
abstract interface class PushService {
  /// Geçerli izin.
  Future<PushPermission> permission();

  /// Sistem izin istemini açar (yalnız "Bildirimlere izin ver"e basınca).
  Future<PushPermission> requestPermission();

  /// Cihazın push jetonu; yoksa null (kayıt yapılmaz).
  Future<String?> token();

  /// Jeton yenilendi (yeniden kaydedilir).
  Stream<String> get tokenRefreshes;

  /// Çıkışta cihazdaki jetonu siler (sözleşme manageRegisterDevice).
  Future<void> deleteToken();

  /// Kullanıcının dokunduğu bildirimlerin hedefi.
  Stream<PushTarget> get openedTargets;
}

/// Firebase olmadan çalışan sahte push: izin bellekte tutulur, jeton
/// yoktur (testte [pushToken] verilebilir). [simulateOpen] ve
/// [simulateTokenRefresh] bildirime dokunmayı ve jeton yenilenmesini taklit
/// eder.
class FakePushService implements PushService {
  /// Sahte push.
  FakePushService({
    PushPermission initial = PushPermission.notDetermined,
    this.pushToken,
  }) : _permission = initial;

  /// Verilecek jeton.
  String? pushToken;

  /// [deleteToken] çağrı sayısı.
  int deletedTokens = 0;

  PushPermission _permission;
  final _opened = StreamController<PushTarget>.broadcast();
  final _refreshes = StreamController<String>.broadcast();

  @override
  Future<PushPermission> permission() async => _permission;

  @override
  Future<PushPermission> requestPermission() async {
    if (_permission == PushPermission.notDetermined) {
      _permission = PushPermission.granted;
    }

    return _permission;
  }

  @override
  Future<String?> token() async => pushToken;

  @override
  Stream<String> get tokenRefreshes => _refreshes.stream;

  @override
  Future<void> deleteToken() async {
    deletedTokens++;
    pushToken = null;
  }

  @override
  Stream<PushTarget> get openedTargets => _opened.stream;

  /// Bildirime dokunuldu.
  void simulateOpen(PushTarget target) => _opened.add(target);

  /// Jeton yenilendi.
  void simulateTokenRefresh(String token) => _refreshes.add(pushToken = token);
}
