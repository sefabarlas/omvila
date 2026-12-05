/// Derleme zamanı ayarları (`--dart-define`). Sabit adres kodda yazılmaz.
final class AppConfig {
  /// Ayarlar.
  const AppConfig({
    required this.apiUrl,
    this.privacyNoticeUrl,
    this.linkHosts = defaultLinkHosts,
    this.privacyNoticeVersion = defaultPrivacyNoticeVersion,
    this.supportEmail,
    this.bookingUrl,
  });

  /// `--dart-define` değerlerinden.
  factory AppConfig.fromEnvironment() {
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

  /// Salon ve SMS bağlantılarının alan adları (S-14: r.omvila.com.tr;
  /// eski çıplak omvila.com.tr ve omvila.com bağlantıları da açılır).
  static const defaultLinkHosts = {
    'r.omvila.com.tr',
    'omvila.com.tr',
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
  /// sayfasının alan adı da tanınır: test derlemesi test ortamının QR ve
  /// bağlantılarını (`r.test.omvila.com.tr/{slug}`) açar.
  AppConfig copyWithLinks({String? privacyNoticeUrl, String? bookingUrl}) =>
      AppConfig(
        apiUrl: apiUrl,
        privacyNoticeUrl: privacyNoticeUrl,
        linkHosts: withBookingHost(linkHosts, bookingUrl),
        privacyNoticeVersion: privacyNoticeVersion,
        supportEmail: supportEmail,
        bookingUrl: bookingUrl,
      );

  /// Tanınan alan adlarına rezervasyon sayfası kökünün alan adını ekler.
  static Set<String> withBookingHost(Set<String> hosts, String? bookingUrl) {
    final host = bookingUrl == null
        ? ''
        : (Uri.tryParse(bookingUrl)?.host ?? '').toLowerCase().replaceFirst(
            RegExp(r'^www\.'),
            '',
          );
    return host.isEmpty ? hosts : {...hosts, host};
  }
}
