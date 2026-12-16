/// Bildirim izninin durumu.
enum PushPermission {
  /// Henüz sorulmadı (sistem istemi açılabilir).
  notDetermined,

  /// İzin verildi.
  granted,

  /// Reddedildi (yalnız sistem ayarlarından açılır).
  denied,
}

/// Bildirime dokununca açılacak ekran.
sealed class PushTarget {
  const new();
}

/// Randevu ayrıntısı (RandevuDetay).
final class AppointmentTarget extends PushTarget {
  /// Randevu hedefi.
  const new(this.appointmentId);

  /// Randevu kimliği.
  final String appointmentId;
}

/// Bildirim verisindeki kayıt türü (api NotificationReference.Appointment).
const appointmentReferenceType = 'Appointment';

/// FCM `data` alanından hedef: `referenceType` + `referenceId`
/// (api DispatchNotifications.PushData). Tanınmayan bildirim (ör. bekleme
/// teklifi; teklif ekranı koda göre açılır) yalnız uygulamayı açar (null).
PushTarget? pushTargetFromData(Map<String, dynamic> data) {
  final id = data['referenceId'];
  if (data['referenceType'] == appointmentReferenceType &&
      id is String &&
      id.isNotEmpty) {
    return AppointmentTarget(id);
  }

  return null;
}

/// Push katmanı (kodlama-flutter.md § Bildirimler). Üretimde
/// `FirebasePushService` (FCM) jetonu meRegisterDevice'a verir; Firebase
/// yapılandırması yoksa (google-services.json'suz derleme, iOS) ve testte
/// [FakePushService] (T-134 (6)).
abstract interface class PushService {
  /// Gerçek push altyapısı (FCM) var mı; yoksa izin sistemden istenmez.
  bool get supported;

  /// Şu anki izin.
  Future<PushPermission> permission();

  /// Sistem istemini açar; yalnız "Bildirimlere izin ver"den çağrılır.
  Future<PushPermission> requestPermission();

  /// Cihazın push jetonu; izin yoksa veya altyapı yoksa null.
  Future<String?> token();

  /// Jeton yenilendi (yeniden kaydedilir).
  Stream<String> get tokenRefreshes;

  /// Kullanıcının dokunduğu bildirimlerin hedefi.
  Stream<PushTarget> get openedTargets;

  /// Uygulamanın sistem bildirim ayarlarını açar.
  Future<void> openSystemSettings();
}

/// Altyapısız push: istemi kabul edilmiş sayar, jeton vermez (cihaz kaydı
/// yapılmaz, hatırlatmalar SMS ile gider).
final class FakePushService implements PushService {
  /// Sahte push.
  new({this.grantOnRequest = true});

  /// İstemde verilecek yanıt.
  final bool grantOnRequest;

  PushPermission _permission = PushPermission.notDetermined;

  @override
  bool get supported => false;

  @override
  Future<PushPermission> permission() async => _permission;

  @override
  Future<PushPermission> requestPermission() async => _permission =
      grantOnRequest ? PushPermission.granted : PushPermission.denied;

  @override
  Future<String?> token() async => null;

  @override
  Stream<String> get tokenRefreshes => const Stream.empty();

  @override
  Stream<PushTarget> get openedTargets => const Stream.empty();

  @override
  Future<void> openSystemSettings() async {}
}
