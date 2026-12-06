import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';

/// Alt sekme.
@immutable
class AppTab {
  /// Sekme.
  const AppTab(this.path, this.label, this.icon);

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

  /// Bildirim izni.
  static const notificationPermission = '/bildirim-izni';

  /// Bugün.
  static const today = '/bugun';

  /// Takvim / Takvimim.
  static const calendar = '/takvim';

  /// Müşteriler.
  static const customers = '/musteriler';

  /// Kapıda sıra.
  static const walkIns = '/sira';

  /// Bildirimler.
  static const notifications = '/bildirimler';

  /// Profil (Primim dahil).
  static const profile = '/profil';

  /// Ayarlar (Ayarlar): bildirim ayarları ve tema.
  static const settings = '/profil/ayarlar';

  /// Profilim (kendi fotoğrafı, adı, unvanı; T-159).
  static const myProfile = '/profil/profilim';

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
/// Bugün, Takvim, Müşteriler, Bildirimler, Profil. Personel: Bugün, Takvimim,
/// Müşteriler, Kapıda sıra, Profil (Primim Profil'de; T-107).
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
  const AppTab(Routes.profile, 'Profil', LucideIcons.user),
];
