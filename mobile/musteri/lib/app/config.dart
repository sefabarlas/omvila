/// Derleme zamanı ayarları (`--dart-define`). Sabit adres kodda yazılmaz.
final class AppConfig {
  /// Ayarlar.
  const new({
    required this.apiUrl,
    this.privacyNoticeUrl,
    this.linkHosts = defaultLinkHosts,
    this.privacyNoticeVersion = defaultPrivacyNoticeVersion,
    this.supportEmail,
    this.bookingUrl,
  });

  /// `--dart-define` değerlerinden.
  factory fromEnvironment() {
    const privacy = String.fromEnvironment('PRIVACY_NOTICE_URL');
    const booking = String.fromEnvironment('BOOKING_URL');
    return const AppConfig(
      apiUrl: String.fromEnvironment(
        'API_URL',
        defaultValue: 'http://10.0.2.2:4010',
      ),
      supportEmail: String.fromEnvironment('SUPPORT_EMAIL'),
    ).copyWithLinks(
      privacyNoticeUrl: privacy.isEmpty ? null : privacy,
      bookingUrl: booking.isEmpty ? null : booking,
    );
  }

  /// Salon ve SMS bağlantılarının alan adları (S-14: omvila.com.tr, tanıtım
  /// sitesiyle paylaşılır; eski r.omvila.com.tr ve kısa omvila.com
  /// bağlantıları da açılır).
  static const defaultLinkHosts = {
    'omvila.com.tr',
    'r.omvila.com.tr',
    'omvila.com',
  };

  /// Rezervasyon sayfasıyla aynı yedek sürüm (web/rezervasyon lib/legal.ts).
  static const defaultPrivacyNoticeVersion = 'musteri-v1';

  /// Salon kartı sürüm göndermezse (eski API) randevu ve bekleme isteğindeki
  /// `privacyNoticeVersion`; asıl değer `PublicBrand.privacyNoticeVersion`.
  final String privacyNoticeVersion;

  /// API kökü (Prism: Android emülatörden `http://10.0.2.2:4010`).
  final String apiUrl;

  /// OMVILA'nın aydınlatma metni (Giriş, Profil); yoksa metin bağlantısız
  /// yazılır (T-56 (7)).
  final String? privacyNoticeUrl;

  /// Rezervasyon sayfasının kökü (`BOOKING_URL`); salonun aydınlatma metni
  /// `{kök}/{slug}/aydinlatma` adresinde. Yoksa metin bağlantısız yazılır.
  final String? bookingUrl;

  /// Salonun aydınlatma metni adresi.
  Uri? salonPrivacyNoticeUri(String brandSlug) {
    final root = bookingUrl;
    if (root == null) {
      return null;
    }
    final base = Uri.parse(root);
    return base.replace(
      pathSegments: [
        ...base.pathSegments.where((s) => s.isNotEmpty),
        brandSlug,
        'aydinlatma',
      ],
    );
  }

  /// Uygulamanın tanıdığı bağlantı alan adları.
  final Set<String> linkHosts;

  /// "Yardım ve iletişim" e-posta adresi (`SUPPORT_EMAIL`); boşsa yalnız
  /// bilgi metni gösterilir.
  final String? supportEmail;

  /// Aydınlatma metni ve rezervasyon sayfası adresleriyle kopya. Rezervasyon
  /// sayfası kökünün alan adı da salon bağlantısı sayılır (test ortamı:
  /// `randevu.test.omvila.com.tr`).
  AppConfig copyWithLinks({String? privacyNoticeUrl, String? bookingUrl}) =>
      AppConfig(
        apiUrl: apiUrl,
        privacyNoticeUrl: privacyNoticeUrl,
        linkHosts: {...linkHosts, ?_hostOf(bookingUrl)},
        privacyNoticeVersion: privacyNoticeVersion,
        supportEmail: supportEmail,
        bookingUrl: bookingUrl,
      );

  static String? _hostOf(String? url) {
    final host = url == null ? '' : Uri.tryParse(url)?.host ?? '';
    return host.isEmpty
        ? null
        : host.toLowerCase().replaceFirst(RegExp(r'^www\.'), '');
  }
}
