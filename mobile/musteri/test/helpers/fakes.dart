import 'dart:async';

import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_musteri/features/appointments/data/appointments_repository.dart';
import 'package:omvila_musteri/features/appointments/domain/review_target.dart';
import 'package:omvila_musteri/features/auth/data/auth_repository.dart';
import 'package:omvila_musteri/features/auth/data/sms_code_retriever.dart';
import 'package:omvila_musteri/features/booking/data/booking_repository.dart';
import 'package:omvila_musteri/features/brands/data/brands_repository.dart';
import 'package:omvila_musteri/features/notifications/data/device_repository.dart';
import 'package:omvila_musteri/features/notifications/data/notifications_repository.dart';
import 'package:omvila_musteri/features/notifications/data/push_service.dart';
import 'package:omvila_musteri/features/profile/data/profile_repository.dart';
import 'package:omvila_musteri/features/waitlist/data/waitlist_repository.dart';
import 'package:omvila_musteri/features/wallet/data/wallet_repository.dart';
import 'package:omvila_musteri/shared/external_actions.dart';
import 'package:omvila_musteri/shared/key_value_store.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Bellekte depo.
final class MemoryKeyValueStore implements KeyValueStore {
  new([Map<String, String>? initial]) : values = {...?initial};

  final Map<String, String> values;

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

/// Oturum açık ve bildirim izni sorulmuş cihaz.
Map<String, String> signedInStore({bool asked = true, bool skipped = false}) =>
    {
      'me.accessToken': 'erisim',
      'me.refreshToken': 'yenileme',
      if (asked) 'push.asked': '1',
      if (skipped) 'push.skipped': '1',
    };

/// Yanıtı ayarlanabilen sahte; [pending] true ise hiç tamamlanmaz.
Future<T> _answer<T>(T? value, Object? error, {bool pending = false}) {
  if (pending) {
    return Completer<T>().future;
  }

  if (error != null) {
    return Future.error(error);
  }

  return Future.syncValue(value as T);
}

final class FakeAuthRepository implements AuthRepository {
  new({this.store});

  /// Doğrulamada jetonların yazılacağı depo.
  final MemoryKeyValueStore? store;

  OtpChallengeResponse challenge = OtpChallengeResponse(
    otpId: 'otp-1',
    expiresInSeconds: 180,
    resendAfterSeconds: 60,
    channel: MessageChannel.whatsApp,
    smsFallback: false,
    phoneMasked: '0532 *** ** 67',
  );
  Object? requestError;
  Object? verifyError;
  final requested = <String>[];
  final verified = <String>[];

  @override
  Future<OtpChallengeResponse> requestOtp(String phone) {
    requested.add(phone);
    return _answer(challenge, requestError);
  }

  @override
  Future<void> verifyOtp({required String otpId, required String code}) async {
    verified.add(code);
    await _answer<void>(null, verifyError);
    store?.values.addAll(signedInStore(asked: false));
  }

  final logouts = <String?>[];
  int forgets = 0;

  @override
  Future<void> logout({String? pushToken}) async {
    logouts.add(pushToken);
    store?.values.remove('me.accessToken');
    store?.values.remove('me.refreshToken');
  }

  @override
  Future<void> forget() async {
    forgets++;
    store?.values.remove('me.accessToken');
    store?.values.remove('me.refreshToken');
  }
}

final class FakeAppointmentsRepository implements AppointmentsRepository {
  new({this.home, this.error, this.pending = false, this.detail});

  HomeData? home;
  Object? error;
  bool pending;
  int loads = 0;

  /// meGetAppointment yanıtı; [detailError] varsa hata.
  MeAppointment? detail;
  Object? detailError;
  bool detailPending = false;

  /// Geçmiş sayfaları: (notReviewed, cursor) → sayfa.
  Map<(bool, String?), MeAppointmentPage> pastPages = {};
  Object? pastError;
  bool pastPending = false;
  final pastRequests = <(bool, String?)>[];

  /// `/r/{code}` kodları → randevu.
  Map<String, MeAppointment> byCode = {};

  DaySearchResult? days;
  SlotSearchResult? slots;
  Object? slotsError;
  final slotRequests = <String>[];

  /// İptal, erteleme, havale bildirimi ve değerlendirme hataları.
  Object? actionError;
  final cancelled = <CustomerCancelRequestReasonEnum>[];
  final rescheduled = <DateTime>[];
  final reported = <String>[];

  ReviewTarget? review;
  Object? reviewError;
  final reviews = <(ReviewTarget, int, String?)>[];

  @override
  Future<HomeData> loadHome() {
    loads++;
    return _answer(home, error, pending: pending);
  }

  @override
  Future<MeAppointment> appointment(String id) =>
      _answer(detail, detailError, pending: detailPending);

  @override
  Future<MeAppointmentPage> past({bool notReviewed = false, String? cursor}) {
    pastRequests.add((notReviewed, cursor));
    return _answer(
      pastPages[(notReviewed, cursor)] ??
          MeAppointmentPage(items: const [], nextCursor: null),
      pastError,
      pending: pastPending,
    );
  }

  @override
  Future<MeAppointment> appointmentByCode(String accessCode) {
    final found = byCode[accessCode];
    return _answer(
      found,
      found == null ? const ApiProblem(status: 404, code: 'not_found') : null,
    );
  }

  @override
  Future<MeAppointment> cancel(
    MeAppointment appointment,
    CustomerCancelRequestReasonEnum reason,
  ) {
    cancelled.add(reason);
    return _answer(appointment, actionError);
  }

  @override
  Future<DaySearchResult> rescheduleDays(
    MeAppointment appointment, {
    required String from,
    required String to,
  }) => _answer(days, null);

  @override
  Future<SlotSearchResult> rescheduleSlots(String id, String date) {
    slotRequests.add(date);
    return _answer(slots, slotsError);
  }

  @override
  Future<MeAppointment> reschedule(
    MeAppointment appointment,
    DateTime startUtc,
  ) {
    rescheduled.add(startUtc);
    return _answer(appointment, actionError);
  }

  @override
  Future<MeAppointment> reportDeposit(String id) {
    reported.add(id);
    return _answer(detail, actionError);
  }

  @override
  Future<ReviewTarget> reviewTarget({
    String? appointmentId,
    String? accessCode,
  }) => _answer(review, reviewError);

  @override
  Future<void> submitReview(ReviewTarget target, int rating, String? comment) {
    reviews.add((target, rating, comment));
    return _answer<void>(null, actionError);
  }
}

final class FakeBookingRepository implements BookingRepository {
  new({
    this.catalogValue,
    this.catalogError,
    this.usable = const [],
    this.dayResult,
    this.slotResult,
    this.name = 'Merve Yıldız',
  });

  PublicCatalog? catalogValue;
  Object? catalogError;
  bool catalogPending = false;

  /// Salon kartı; yoksa 404. Varsayılan: aydınlatma metni sürümü
  /// `2026-12-03`, şubesiz.
  PublicBrand? brandValue = kuaforDefneKarti();
  List<UsablePackageItem> usable;
  DaySearchResult? dayResult;
  Object? daysError;

  /// Gün → saatler; yoksa [slotResult].
  Map<String, SlotSearchResult> slotsByDate = {};
  SlotSearchResult? slotResult;
  String? name;

  /// Oluşturma yanıtları sırayla (hata veya randevu).
  final createAnswers = <Object>[];
  final created = <(PublicAppointmentCreate, String)>[];
  final dayRequests = <List<AppointmentItemRequest>>[];
  final slotRequests = <String>[];

  @override
  Future<PublicBrand> brand(String brandSlug) => brandValue == null
      ? Future.error(const ApiProblem(status: 404, code: 'not_found'))
      : Future.syncValue(brandValue!);

  @override
  Future<PublicCatalog> catalog(String branchId) =>
      _answer(catalogValue, catalogError, pending: catalogPending);

  @override
  Future<DaySearchResult> days(
    String branchId,
    List<AppointmentItemRequest> items, {
    required bool sameStaffForAll,
    required String from,
    required String to,
  }) {
    dayRequests.add(items);
    return _answer(dayResult, daysError);
  }

  @override
  Future<SlotSearchResult> slots(
    String branchId,
    List<AppointmentItemRequest> items, {
    required bool sameStaffForAll,
    required String date,
  }) {
    slotRequests.add(date);
    return _answer(slotsByDate[date] ?? slotResult, null);
  }

  @override
  Future<List<UsablePackageItem>> packages(String branchId) =>
      Future.syncValue(usable);

  @override
  Future<String?> profileName() => Future.syncValue(name);

  @override
  Future<PublicAppointment> create(
    String branchId,
    PublicAppointmentCreate body, {
    required String idempotencyKey,
  }) {
    created.add((body, idempotencyKey));
    final answer = createAnswers.removeAt(0);
    return answer is PublicAppointment
        ? Future.syncValue(answer)
        : Future.error(answer);
  }
}

final class FakeBrandsRepository implements BrandsRepository {
  new({this.brands = const [], this.error, this.pending = false});

  List<MeBrand> brands;
  Object? error;
  Object? saveError;
  bool pending;
  final saved = <(String, BrandSource)>[];

  @override
  Future<List<MeBrand>> list() => _answer(brands, error, pending: pending);

  @override
  Future<MeBrand> save(String brandSlug, BrandSource source) {
    saved.add((brandSlug, source));
    return _answer(
      brands.isEmpty ? null : brands.first,
      saveError,
      pending: pending,
    );
  }
}

final class FakeDeviceRepository implements DeviceRepository {
  final tokens = <String>[];

  @override
  Future<void> register(String pushToken) async => tokens.add(pushToken);
}

final class FakePush implements PushService {
  new({this.grant = true, this.pushToken, this.supported = false});

  final bool grant;

  @override
  final bool supported;

  String? pushToken;
  PushPermission current = PushPermission.notDetermined;
  int requests = 0;
  int settingsOpened = 0;
  final refreshes = StreamController<String>.broadcast();
  final opened = StreamController<PushTarget>.broadcast();

  @override
  Future<PushPermission> permission() async => current;

  @override
  Future<PushPermission> requestPermission() async {
    requests++;
    return current = grant ? PushPermission.granted : PushPermission.denied;
  }

  @override
  Future<String?> token() async => pushToken;

  @override
  Stream<String> get tokenRefreshes => refreshes.stream;

  @override
  Stream<PushTarget> get openedTargets => opened.stream;

  @override
  Future<void> openSystemSettings() async => settingsOpened++;
}

final class FakeSmsCodeRetriever implements SmsCodeRetriever {
  final controller = StreamController<String>.broadcast();
  bool stopped = false;

  @override
  Stream<String> codes() => controller.stream;

  @override
  Future<void> stop() async => stopped = true;
}

final class FakeExternalActions implements ExternalActions {
  final urls = <Uri>[];
  final webPages = <Uri>[];
  final calendar = <CalendarEntry>[];

  @override
  Future<bool> openUrl(Uri url) async {
    urls.add(url);
    return true;
  }

  @override
  Future<bool> openWebPage(Uri url) async {
    webPages.add(url);
    return true;
  }

  @override
  Future<bool> addToCalendar(CalendarEntry entry) async {
    calendar.add(entry);
    return true;
  }
}

/// İlerletilebilen saat.
final class MutableClock implements Clock {
  new(this._now);

  DateTime _now;

  void advance(Duration by) => _now = _now.add(by);

  @override
  DateTime now() => _now;
}

final class FakeWalletRepository implements WalletRepository {
  new({this.packageList, this.paymentPages = const {}});

  MePackageList? packageList;
  Object? packagesError;
  bool packagesPending = false;

  /// cursor → sayfa.
  Map<String?, MePaymentPage> paymentPages;
  Object? paymentsError;
  bool paymentsPending = false;
  final paymentRequests = <String?>[];

  @override
  Future<MePackageList> packages() => _answer(
    packageList ?? MePackageList(activeCount: 0, items: const []),
    packagesError,
    pending: packagesPending,
  );

  @override
  Future<MePaymentPage> payments({String? cursor}) {
    paymentRequests.add(cursor);
    return _answer(
      paymentPages[cursor] ?? MePaymentPage(items: const [], nextCursor: null),
      paymentsError,
      pending: paymentsPending,
    );
  }
}

final class FakeProfileRepository implements ProfileRepository {
  new({MeProfile? profile, this.consentList = const [], this.preview})
    : profileValue = profile;

  MeProfile? profileValue;
  Object? profileError;
  bool profilePending = false;
  Object? updateError;
  final updates = <(String, String?, String)>[];

  List<MeConsent> consentList;
  Object? consentsError;
  Object? consentUpdateError;
  final consentUpdates = <(String, bool)>[];
  final channelUpdates = <(String, MessageChannel)>[];

  DeletionPreview? preview;
  Object? previewError;
  OtpChallengeResponse? challenge;
  Object? otpError;
  int otpRequests = 0;
  Object? deleteError;
  final deletions = <(String, String)>[];

  @override
  Future<MeProfile> profile() =>
      _answer(profileValue, profileError, pending: profilePending);

  @override
  Future<MeProfile> update(
    MeProfile current, {
    required String fullName,
    required String? email,
  }) {
    updates.add((fullName, email, current.version));
    return _answer(current, updateError);
  }

  @override
  Future<List<MeConsent>> consents() => _answer(consentList, consentsError);

  @override
  Future<List<MeConsent>> setMarketing(
    String brandId, {
    required bool granted,
  }) {
    consentUpdates.add((brandId, granted));
    if (consentUpdateError != null) {
      return Future.error(consentUpdateError!);
    }

    consentList = [
      for (final c in consentList)
        if (c.brand.id == brandId)
          MeConsent(
            brand: c.brand,
            marketingGranted: granted,
            updatedUtc: c.updatedUtc,
            messageChannel: c.messageChannel,
          )
        else
          c,
    ];
    return Future.syncValue(consentList);
  }

  @override
  Future<List<MeConsent>> setMessageChannel(
    String brandId,
    MessageChannel channel,
  ) {
    channelUpdates.add((brandId, channel));
    if (consentUpdateError != null) {
      return Future.error(consentUpdateError!);
    }

    consentList = [
      for (final c in consentList)
        if (c.brand.id == brandId)
          MeConsent(
            brand: c.brand,
            marketingGranted: c.marketingGranted,
            updatedUtc: c.updatedUtc,
            messageChannel: channel,
          )
        else
          c,
    ];
    return Future.syncValue(consentList);
  }

  @override
  Future<DeletionPreview> deletionPreview() => _answer(preview, previewError);

  @override
  Future<OtpChallengeResponse> requestDeletionOtp() {
    otpRequests++;
    return _answer(challenge, otpError);
  }

  @override
  Future<MeAccountDeletionResult> deleteAccount({
    required String otpId,
    required String code,
  }) {
    deletions.add((otpId, code));
    return _answer(
      MeAccountDeletionResult(
        deletedUtc: DateTime.parse('2026-11-24T17:30:00Z'),
        cancelledAppointmentCount: 2,
      ),
      deleteError,
    );
  }
}

final class FakeNotificationsRepository implements NotificationsRepository {
  new({this.page});

  MeNotificationPage? page;
  Object? error;
  bool pending = false;
  int markAll = 0;

  @override
  Future<MeNotificationPage> list({String? cursor, int? limit}) => _answer(
    page ??
        MeNotificationPage(items: const [], nextCursor: null, unreadCount: 0),
    error,
    pending: pending,
  );

  @override
  Future<int> markAllRead() async {
    markAll++;
    return 0;
  }
}

final class FakeWaitlistRepository implements WaitlistRepository {
  new({this.offerValue, this.entry});

  PublicWaitlistOffer? offerValue;
  Object? offerError;
  bool offerPending = false;
  PublicWaitlistEntry? entry;
  Object? joinError;
  final joins = <(String, PublicWaitlistJoin, String)>[];
  PublicAppointment? accepted;
  Object? actionError;
  final acceptVersions = <String>[];
  final declines = <String>[];
  final leaves = <String>[];

  @override
  Future<PublicWaitlistEntry> join(
    String branchId,
    PublicWaitlistJoin body, {
    required String idempotencyKey,
  }) {
    joins.add((branchId, body, idempotencyKey));
    return _answer(entry, joinError);
  }

  @override
  Future<PublicWaitlistOffer> offer(String accessCode) =>
      _answer(offerValue, offerError, pending: offerPending);

  @override
  Future<PublicAppointment> accept(String accessCode, PublicWaitlistOffer o) {
    acceptVersions.add(o.version);
    return _answer(accepted, actionError);
  }

  @override
  Future<PublicWaitlistOffer> decline(
    String accessCode,
    PublicWaitlistOffer o,
  ) {
    declines.add(o.version);
    return _answer(
      PublicWaitlistOffer(
        id: o.id,
        status: WaitlistOfferStatus.declined,
        brand: o.brand,
        branch: o.branch,
        startUtc: o.startUtc,
        endUtc: o.endUtc,
        timeZone: o.timeZone,
        holdExpiresUtc: o.holdExpiresUtc,
        generatedUtc: o.generatedUtc,
        items: o.items,
        total: o.total,
        amountDue: o.amountDue,
        waitlistAccessCode: o.waitlistAccessCode,
        version: 'o2',
      ),
      actionError,
    );
  }

  @override
  Future<void> leave(String waitlistAccessCode) {
    leaves.add(waitlistAccessCode);
    return _answer<void>(null, actionError);
  }
}

/// Kuaför Defne salon kartı: aydınlatma metni sürümü `2026-12-03`, şubesiz;
/// [smsEnabled] ise WhatsApp ve SMS ikisi de açık (H-07 K3), değilse kanal
/// bilgisi yok.
PublicBrand kuaforDefneKarti({bool smsEnabled = false}) => PublicBrand(
  id: 'b1',
  name: 'Kuaför Defne',
  slug: 'kuafor-defne',
  coverColor: PublicBrandCoverColorEnum.petrol,
  showPrices: true,
  bookingEnabled: true,
  privacyNoticeVersion: '2026-12-03',
  branches: const [],
  messageChannels: smsEnabled
      ? MessageChannels(whatsAppEnabled: true, smsEnabled: true)
      : null,
);
