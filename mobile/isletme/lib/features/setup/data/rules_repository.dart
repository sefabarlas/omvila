import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/new_appointment/data/booking_repository.dart'
    show depositAvailableProvider;
import 'package:omvila_ui/omvila_ui.dart';

Future<T> _call<T>(Future<Response<T>> Function() request) async {
  try {
    return (await request()).data as T;
  } on DioException catch (e) {
    throw ApiProblem.fromDioException(e);
  }
}

/// Randevu kuralları ve kapora ayarları (BrandSettings; bütün şubelerde).
final FutureProvider<BrandSettings> brandSettingsProvider =
    FutureProvider.autoDispose<BrandSettings>(
      (ref) => _call(
        ref.watch(apiProvider).getManageBrandApi().manageGetBrandSettings,
      ),
    );

/// Kapora hesabı (settings.payment); tanımlı değilse varsayılanlarla boş.
final FutureProvider<BankAccount> bankAccountProvider =
    FutureProvider.autoDispose<BankAccount>(
      (ref) => _call(
        ref.watch(apiProvider).getManageBrandApi().manageGetBankAccount,
      ),
    );

/// Kapora ve IBAN ekranının verisi.
typedef DepositData = ({BankAccount account, BrandSettings settings});

/// Kapora ve IBAN (KaporaIban).
final FutureProvider<DepositData> depositDataProvider =
    FutureProvider.autoDispose<DepositData>((ref) async {
      final (account, settings) = await (
        ref.watch(bankAccountProvider.future),
        ref.watch(brandSettingsProvider.future),
      ).wait;
      return (account: account, settings: settings);
    });

/// Ayarların değişen alanları (yoksa mevcut değer).
typedef RulesPatch = ({
  bool? requiresApproval,
  int? approvalTimeoutMinutes,
  bool? allowStaffSelection,
  bool? allowAnyStaffOption,
  int? cancellationCutoffHours,
  int? rescheduleCutoffHours,
  int? noShowAfterMinutes,
  bool? maskCustomerPhoneFromStaff,
  String? depositPolicy,
  int? riskyCustomerNoShowThreshold,
});

/// Değişiklik yok.
const RulesPatch noRulesChange = (
  requiresApproval: null,
  approvalTimeoutMinutes: null,
  allowStaffSelection: null,
  allowAnyStaffOption: null,
  cancellationCutoffHours: null,
  rescheduleCutoffHours: null,
  noShowAfterMinutes: null,
  maskCustomerPhoneFromStaff: null,
  depositPolicy: null,
  riskyCustomerNoShowThreshold: null,
);

/// PUT gövdesi: ekranda olmayan alanlar (ileri tarih sınırı, hatırlatmalar,
/// sözleşmede deprecated olanlar) mevcut değeriyle gider; salt okunur
/// `depositAvailable` ve `version` gönderilmez.
BrandSettings applyRules(BrandSettings current, RulesPatch p) {
  final json = current.toJson()
    ..remove('depositAvailable')
    ..remove('version');
  void put(String key, Object? value) {
    if (value != null) {
      json[key] = value;
    }
  }

  put('requiresApproval', p.requiresApproval);
  put('approvalTimeoutMinutes', p.approvalTimeoutMinutes);
  put('allowStaffSelection', p.allowStaffSelection);
  put('allowAnyStaffOption', p.allowAnyStaffOption);
  put('cancellationCutoffHours', p.cancellationCutoffHours);
  put('rescheduleCutoffHours', p.rescheduleCutoffHours);
  put('noShowAfterMinutes', p.noShowAfterMinutes);
  put('maskCustomerPhoneFromStaff', p.maskCustomerPhoneFromStaff);
  put('depositPolicy', p.depositPolicy);
  put('riskyCustomerNoShowThreshold', p.riskyCustomerNoShowThreshold);
  return BrandSettings.fromJson(json);
}

/// Kayıt eylemleri.
class RulesActions {
  /// Eylemler.
  new(this._ref);

  final Ref _ref;

  ManageBrandApi get _api => _ref.read(apiProvider).getManageBrandApi();

  /// Randevu kurallarını kaydeder (If-Match).
  Future<BrandSettings> saveRules(BrandSettings current, RulesPatch p) async {
    final saved = await _call(
      () => _api.manageUpdateBrandSettings(
        ifMatch: ifMatch(current.version ?? ''),
        brandSettings: applyRules(current, p),
      ),
    );
    _refresh();
    return saved;
  }

  /// Kapora hesabını kaydeder; ilk kayıtta If-Match W/"0".
  Future<BankAccount> saveAccount(
    BankAccount current,
    BankAccountWrite write,
  ) async {
    final saved = await _call(
      () => _api.manageUpdateBankAccount(
        ifMatch: ifMatch(current.version),
        bankAccountWrite: write,
      ),
    );
    _refresh();
    return saved;
  }

  /// Rezervasyon sayfası ayarlarını kaydeder.
  Future<BookingPageSettings> saveBookingPage(
    BookingPageSettings current,
    BookingPageSettingsUpdate update,
  ) async {
    final saved = await _call(
      () => _api.manageUpdateBookingPageSettings(
        ifMatch: ifMatch(current.version),
        bookingPageSettingsUpdate: update,
      ),
    );
    _ref.invalidate(bookingPageProvider);
    return saved;
  }

  void _refresh() => _ref
    ..invalidate(brandSettingsProvider)
    ..invalidate(bankAccountProvider)
    ..invalidate(depositAvailableProvider);
}

/// Kayıt eylemleri.
final Provider<RulesActions> rulesActionsProvider = Provider<RulesActions>(
  RulesActions.new,
);

/// Rezervasyon sayfası ayarları ve bağlantısı (RezervasyonSayfasi).
final FutureProvider<BookingPageSettings> bookingPageProvider =
    FutureProvider.autoDispose<BookingPageSettings>(
      (ref) => _call(
        ref.watch(apiProvider).getManageBrandApi().manageGetBookingPageSettings,
      ),
    );

/// Bağlantı adı kuralı (sözleşme: küçük harf, rakam, tire; 3–60).
final RegExp slugPattern = RegExp(r'^[a-z0-9-]{3,60}$');

/// Adresin görünen hâli: "omvila.com.tr/kuafor-alya".
String displayUrl(String url) =>
    url.replaceFirst(RegExp('^https?://'), '').replaceFirst(RegExp(r'/$'), '');
