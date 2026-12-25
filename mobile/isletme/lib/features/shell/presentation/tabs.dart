import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';

/// Alt sekme.
@immutable
class AppTab {
  /// Sekme.
  const new(this.path, this.label, this.icon);

  /// Rota.
  final String path;

  /// Ad.
  final String label;

  /// İkon.
  final IconData icon;
}

/// Rota adları.
abstract final class Routes {
  /// Açılış.
  static const splash = '/';

  /// Telefon girişi.
  static const login = '/giris';

  /// SMS kodu.
  static const loginCode = '/giris/kod';

  /// Kayıt (işletmenizi oluşturun).
  static const signup = '/giris/kayit';

  /// Bildirim izni.
  static const notificationPermission = '/bildirim-izni';

  /// Bugün.
  static const today = '/bugun';

  /// Takvim / Takvimim.
  static const calendar = '/takvim';

  /// Müşteriler.
  static const customers = '/musteriler';

  /// Müşteriler › Tekrar zamanı (MainSahip "Dikkat isteyenler").
  static const customersRebook = '/musteriler?liste=tekrar';

  /// Kapıda sıra.
  static const walkIns = '/sira';

  /// Bildirimler.
  static const notifications = '/bildirimler';

  /// Menü.
  static const profile = '/profil';

  /// Ayarlar (Ayarlar): bildirim ayarları ve tema.
  static const settings = '/profil/ayarlar';

  /// Profilim (kendi fotoğrafı, adı, unvanı; T-160).
  static const myProfile = '/profil/profilim';

  /// Primim (Menü'deki prim kutuları).
  static const commission = '/profil/primim';

  /// Kasa (Menü › İşletme).
  static const cash = '/profil/kasa';

  /// Bekleme listesi (Menü › İşletme).
  static const waitlist = '/profil/bekleme';

  /// Değerlendirmeler (Menü › İşletme).
  static const reviews = '/profil/degerlendirmeler';

  /// Paketler (Menü › İşletme).
  static const packages = '/profil/paketler';

  /// Hediye çekleri (Menü › İşletme).
  static const giftVouchers = '/profil/hediye-cekleri';

  /// Ürünler (Menü › İşletme, Kasa › Ürünler; Dilim 11).
  static const products = '/profil/urunler';

  /// İşletme bilgileri (IsletmeBilgileri).
  static const businessInfo = '/profil/isletme-bilgileri';

  /// Şube ekle (SubeEkle; #492).
  static const branchNew = '/profil/sube-ekle';

  /// Çalışma saatleri ve özel günler (CalismaSaatleri).
  static const workingHours = '/profil/calisma-saatleri';

  /// Hizmetler (Hizmetler, HizmetlerBos).
  static const services = '/profil/hizmetler';

  /// Hizmet ekle (HizmetEkle).
  static const serviceNew = '/profil/hizmetler/yeni';

  /// Hizmeti düzenle (HizmetEkle).
  static const serviceEditPattern = '/profil/hizmetler/:serviceId';

  /// Hizmeti düzenle yolu.
  static String serviceEdit(String id) => '/profil/hizmetler/$id';

  /// Hazır liste (HizmetSablon).
  static const serviceTemplates = '/profil/hizmetler/hazir-liste';

  /// Personel (Personel, PersonelBos).
  static const staff = '/profil/personel';

  /// Personel ekle (PersonelEkle).
  static const staffNew = '/profil/personel/yeni';

  /// Rezervasyon sayfası (RezervasyonSayfasi).
  static const bookingPage = '/profil/rezervasyon-sayfasi';

  /// Kapora ve IBAN (KaporaIban).
  static const depositAccount = '/profil/kapora';

  /// Randevu kuralları (RandevuKurallari).
  static const bookingRules = '/profil/randevu-kurallari';

  /// Sadakat kartı (Sadakat).
  static const loyalty = '/profil/sadakat-karti';

  /// Personele ek yetkiler (PersonelYetkileri).
  static const staffPermissions = '/profil/personel-yetkileri';

  /// Raporlar ve prim (Raporlar).
  static const reports = '/profil/raporlar';

  /// Abonelik ve fatura (Abonelik).
  static const subscription = '/profil/abonelik';

  /// SMS ve kontör (Kontor).
  static const sms = '/profil/sms-kontor';

  /// Müşteri bildirimleri (BildirimAyarlariMarka).
  static const customerNotifications = '/profil/musteri-bildirimleri';

  /// Personel detayı (PersonelDetay).
  static const staffDetailPattern = '/profil/personel/:staffId';

  /// Personel detayı yolu.
  static String staffDetail(String id) => '/profil/personel/$id';

  /// Kişinin saatleri (PersonelSaatleri).
  static const staffHoursPattern = '/profil/personel/:staffId/saatler';

  /// Kişinin saatleri yolu.
  static String staffHours(String id) => '/profil/personel/$id/saatler';

  /// Verdiği hizmetler (PersonelHizmetler).
  static const staffServicesPattern = '/profil/personel/:staffId/hizmetler';

  /// Verdiği hizmetler yolu.
  static String staffServices(String id) => '/profil/personel/$id/hizmetler';

  /// Hesabı sil (HesapSil; sahipte IsletmeKapat / IsletmeKapatTalep).
  static const accountDeletion = '/profil/hesabi-sil';

  /// Hesabı sil kodu (HesapSilKod).
  static const accountDeletionCode = '/profil/hesabi-sil/kod';

  /// Marka askıda (HesapAskida, HesapAskidaPersonel; dilim-13).
  static const suspended = '/hesap-askida';

  /// Hesabınız silindi (HesapSilindi); oturumsuz açılır.
  static const accountDeleted = '/hesap-silindi';

  /// Bildirim ayarları (BildirimAyar).
  static const notificationSettings = '/profil/bildirim-ayarlari';

  /// Müşteri kartı.
  static String customer(String id) => '$customers/$id';

  /// Yeni randevu.
  static const newAppointment = '/yeni-randevu';

  /// Yeni randevu, gün seçili ("/yeni-randevu?gun=2026-11-28").
  static String newAppointmentOn(String localDate) =>
      '$newAppointment?gun=$localDate';

  /// Randevu ayrıntısı.
  static String appointment(String id) => '/randevu/$id';

  /// Saati veya personeli değiştir.
  static String reschedule(String id) => '/randevu/$id/degistir';
}

/// Rol ve izne göre sekmeler (mobile/isletme/AGENTS.md, roller-yetkiler.md §
/// Menü görünürlüğü, teslim-notlari.md § Rol farkı). Yönetici ve sahip:
/// Bugün, Takvim, Müşteriler, Bildirimler, Menü. Personel: Bugün, Takvimim,
/// Müşteriler, Kapıda sıra, Menü (Primim Menü'de; T-107; Menü eski Profil,
/// Dilim 10 S-30).
List<AppTab> tabsFor(ManageSession session) => [
  const AppTab(Routes.today, 'Bugün', LucideIcons.house),
  if (session.can('calendar.view'))
    AppTab(
      Routes.calendar,
      session.isStaff ? 'Takvimim' : 'Takvim',
      LucideIcons.calendar,
    ),
  if (session.can('customer.view'))
    const AppTab(Routes.customers, 'Müşteriler', LucideIcons.users),
  if (session.isStaff) ...[
    if (session.can('walkin.manage'))
      const AppTab(Routes.walkIns, 'Kapıda sıra', LucideIcons.listOrdered),
  ] else
    const AppTab(Routes.notifications, 'Bildirimler', LucideIcons.bell),
  const AppTab(Routes.profile, 'Menü', LucideIcons.menu),
];
