import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/owner/presentation/panel_sheet.dart';
import 'package:omvila_isletme/features/products/data/product_repository.dart';
import 'package:omvila_isletme/features/profile/data/profile_repository.dart';
import 'package:omvila_isletme/features/profile/presentation/commission_screen.dart';
import 'package:omvila_isletme/features/profile/presentation/my_profile_screen.dart';
import 'package:omvila_isletme/features/shell/presentation/app_shell.dart';
import 'package:omvila_isletme/features/shell/presentation/tabs.dart';
import 'package:omvila_isletme/features/today/presentation/today_format.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Profil başlığı alt satırının ilk parçası: kişinin unvanı, boşsa rol adı.
String profileSubtitleLead({
  required String? title,
  required ManageSessionMembershipRoleEnum role,
}) {
  final t = title?.trim() ?? '';
  return t.isEmpty ? roleLabel(role) : t;
}

/// Rol adı (salon paneliyle aynı).
String roleLabel(ManageSessionMembershipRoleEnum role) => switch (role) {
  ManageSessionMembershipRoleEnum.owner => 'İşletme sahibi',
  ManageSessionMembershipRoleEnum.branchManager => 'Şube yöneticisi',
  _ => 'Personel',
};

/// Menü (Profil, Dilim 10): başlık kartı, prim kutuları (commission.view ve
/// personel kaydı varsa; Primim'i açar), Kurulum (settings.manage) ve Hesap
/// bölümleri, "Çıkış yap". Uygulamada henüz ekranı olmayan satırlar
/// gösterilmez.
class ProfileScreen extends ConsumerWidget {
  /// Menü.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authControllerProvider).value;
    if (session == null) {
      return const SizedBox.shrink();
    }

    final summary = session.can('commission.view')
        ? ref.watch(myCommissionProvider).value
        : null;
    final myProfile = ref.watch(myProfileProvider).value;
    final canManage = session.can('settings.manage');
    final canManageServices = session.can('service.manage');
    final canManageStaff = session.can('staff.manage');
    final canPayment = session.can('settings.payment');
    final canCash = session.can('payment.collect');
    final canWaitlist = session.can('waitlist.manage');
    final canReviews = session.can('review.view');
    final canReports = session.can('report.view');
    final canPackages =
        session.can('package.manage') || session.can('package.sell');
    final canProducts = canViewProducts(session.can);
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(myProfileProvider);
          if (session.can('commission.view')) {
            ref.invalidate(myCommissionProvider);
            await ref.read(myCommissionProvider.future);
          }
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk6,
            OmvilaBosluk.bosluk4,
            tabBarClearance,
          ),
          children: [
            const ScreenTitle(title: 'Menü'),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            _Header(
              name: session.user.fullName,
              // Menü: "Kuaför Alya · İşletme sahibi"; unvan varsa unvan.
              subtitle: [
                session.brand.name,
                profileSubtitleLead(
                  title: myProfile?.title,
                  role: session.membership.role,
                ),
              ].join(' · '),
              // Personel kaydı yoksa (404) Profilim yok (T-160).
              profile: myProfile,
            ),
            if (summary != null) ...[
              const SizedBox(height: OmvilaBosluk.bosluk3),
              _CommissionTiles(summary: summary),
            ],
            // İşletme: yalnız uygulamada ekranı olan satırlar.
            if (canCash ||
                canWaitlist ||
                canReviews ||
                canPackages ||
                canProducts ||
                canReports) ...[
              const _Section('İşletme'),
              MenuGroup(
                items: [
                  if (canCash)
                    MenuItem(
                      icon: LucideIcons.wallet,
                      title: 'Kasa',
                      subtitle: 'Günün tahsilatı ve gün kapatma',
                      onTap: () => context.push(Routes.cash),
                    ),
                  if (canProducts)
                    MenuItem(
                      icon: LucideIcons.packageOpen,
                      title: 'Ürünler',
                      subtitle: 'Stok, ürün satışı ve sayım',
                      onTap: () => context.push(Routes.products),
                    ),
                  if (canWaitlist)
                    MenuItem(
                      icon: LucideIcons.hourglass,
                      title: 'Bekleme listesi',
                      subtitle: 'Boşalan saate teklif',
                      onTap: () => context.push(Routes.waitlist),
                    ),
                  if (canPackages)
                    MenuItem(
                      icon: LucideIcons.package,
                      title: 'Paketler',
                      subtitle: 'Seans paketleri ve satış',
                      onTap: () => context.push(Routes.packages),
                    ),
                  if (canCash)
                    MenuItem(
                      icon: LucideIcons.gift,
                      title: 'Hediye çekleri',
                      subtitle: 'Satış, bakiye ve son gün',
                      onTap: () => context.push(Routes.giftVouchers),
                    ),
                  if (canReviews)
                    MenuItem(
                      icon: LucideIcons.star,
                      title: 'Değerlendirmeler',
                      subtitle: 'Puanlar ve yanıtlar',
                      onTap: () => context.push(Routes.reviews),
                    ),
                  if (canReports)
                    MenuItem(
                      icon: LucideIcons.chartColumn,
                      title: 'Raporlar ve prim',
                      subtitle: 'Gelir, tahsilat, gelmeyenler, prim',
                      onTap: () => context.push(Routes.reports),
                    ),
                ],
              ),
            ],
            if (canManage) ...[
              const _Section('Kurulum'),
              MenuGroup(
                items: [
                  MenuItem(
                    icon: LucideIcons.store,
                    title: 'İşletme bilgileri',
                    subtitle: 'Ad, tür, adres',
                    onTap: () => context.push(Routes.businessInfo),
                  ),
                  MenuItem(
                    icon: LucideIcons.clock,
                    title: 'Çalışma saatleri',
                    subtitle: 'Haftalık saatler ve özel günler',
                    onTap: () => context.push(Routes.workingHours),
                  ),
                  if (canManageServices)
                    MenuItem(
                      icon: LucideIcons.tag,
                      title: 'Hizmetler',
                      subtitle: 'Süre, fiyat ve kategoriler',
                      onTap: () => context.push(Routes.services),
                    ),
                  if (canManageStaff)
                    MenuItem(
                      icon: LucideIcons.users,
                      title: 'Personel',
                      subtitle: 'Ekip, roller ve izinler',
                      onTap: () => context.push(Routes.staff),
                    ),
                  MenuItem(
                    icon: LucideIcons.link,
                    title: 'Rezervasyon sayfası',
                    subtitle: 'Bağlantı, QR, galeri',
                    onTap: () => context.push(Routes.bookingPage),
                  ),
                  if (canPayment)
                    MenuItem(
                      icon: LucideIcons.banknote,
                      title: 'Kapora ve IBAN',
                      subtitle: 'Havale bilgisi ve kurallar',
                      onTap: () => context.push(Routes.depositAccount),
                    ),
                  MenuItem(
                    icon: LucideIcons.calendarCheck,
                    title: 'Randevu kuralları',
                    subtitle: 'Onay, iptal, gelmedi',
                    onTap: () => context.push(Routes.bookingRules),
                  ),
                  MenuItem(
                    icon: LucideIcons.coins,
                    title: 'Sadakat kartı',
                    subtitle: 'Damga ve hediye',
                    onTap: () => context.push(Routes.loyalty),
                  ),
                  if (session.can('settings.roles'))
                    MenuItem(
                      icon: LucideIcons.shieldCheck,
                      title: 'Personel yetkileri',
                      subtitle: 'İptal ve kapora işaretleme',
                      onTap: () => context.push(Routes.staffPermissions),
                    ),
                ],
              ),
            ],
            // Personel: Hesap bölümü yok (KK4); kişisel ayarlar başlıksız.
            if (canManage)
              const _Section('Hesap')
            else
              const SizedBox(height: OmvilaBosluk.bosluk6),
            MenuGroup(
              items: [
                if (session.can('subscription.manage'))
                  MenuItem(
                    icon: LucideIcons.receipt,
                    title: 'Abonelik ve fatura',
                    subtitle: 'Plan, faturalar, havale',
                    onTap: () => context.push(Routes.subscription),
                  ),
                if (canManage)
                  MenuItem(
                    icon: LucideIcons.messageSquare,
                    title: 'SMS ve kontör',
                    subtitle: 'Kontör, gönderen adı',
                    onTap: () => context.push(Routes.sms),
                  ),
                if (canManage)
                  MenuItem(
                    icon: LucideIcons.bellRing,
                    title: 'Müşteri bildirimleri',
                    subtitle: 'Hatırlatma, değerlendirme, şablonlar',
                    onTap: () => context.push(Routes.customerNotifications),
                  ),
                MenuItem(
                  icon: LucideIcons.bell,
                  title: 'Bildirim ayarları',
                  subtitle: 'Telefonunuza gelen bildirimler',
                  onTap: () => context.push(Routes.notificationSettings),
                ),
                MenuItem(
                  icon: LucideIcons.settings,
                  title: 'Ayarlar',
                  subtitle: canManage ? 'Logo ve tema' : 'Tema',
                  onTap: () => context.push(Routes.settings),
                ),
                if (canManage)
                  MenuItem(
                    icon: LucideIcons.globe,
                    title: 'Salon paneli',
                    subtitle: 'Birleştirme, CSV, KVKK ve veri',
                    onTap: () => showPanelSheet(context),
                  ),
                // R1 (T-179): sahipte işletmeyi kapatma talebi.
                MenuItem(
                  icon: LucideIcons.userX,
                  title: 'Hesabı sil',
                  subtitle:
                      session.membership.role ==
                          ManageSessionMembershipRoleEnum.owner
                      ? 'İşletmeyi kapatma talebi'
                      : 'Giriş hesabınızı silin',
                  onTap: () => context.push(Routes.accountDeletion),
                ),
              ],
            ),
            const SizedBox(height: OmvilaBosluk.bosluk6),
            OmvilaButon(
              etiket: 'Çıkış yap',
              ikon: LucideIcons.logOut,
              tur: OmvilaButonTuru.ikincil,
              tamGenislik: true,
              onPressed: () =>
                  ref.read(authControllerProvider.notifier).logout(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bölüm başlığı ("Kurulum") ve üst/alt boşluk.
class _Section extends StatelessWidget {
  const new(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      top: OmvilaBosluk.bosluk6,
      bottom: OmvilaBosluk.bosluk2,
    ),
    child: SectionHeader(title),
  );
}

/// "KASIM PRİMİM 6.840 ₺" ve "RANDEVU 94"; ikisi de Primim'i açar.
class _CommissionTiles extends StatelessWidget {
  const new({required this.summary});

  final MyCommissionSummary summary;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final rating = s.averageRating;
    final noShow = s.noShowPercent;
    final details = [
      if (rating != null)
        'puan ${rating.toStringAsFixed(1).replaceAll('.', ',')}',
      if (noShow != null) 'gelmedi %${noShow.round()}',
    ].join(' · ');
    void open() => context.push(Routes.commission);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: OmvilaBosluk.bosluk3,
        children: [
          Expanded(
            child: _Tile(
              label: '${commissionLabel(s.month)}m',
              value: formatMoney(s.totalMinor, currency: s.currency.value),
              detail: periodLabel(localDateOf(s.from), localDateOf(s.to)),
              tone: BentoTonu.marka,
              onTap: open,
            ),
          ),
          Expanded(
            child: _Tile(
              label: 'Randevu',
              value: formatCount(s.appointmentCount),
              detail: details,
              tone: BentoTonu.kum,
              onTap: open,
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.detail,
    required this.tone,
    required this.onTap,
  });

  final String label;
  final String value;
  final String detail;
  final BentoTonu tone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final (background, foreground) = tone == BentoTonu.marka
        ? (r.blokMarka, r.metinTers)
        : (r.blokKum, r.blokKumMetin);
    final radius = BorderRadius.circular(OmvilaKose.koseLg);
    return Semantics(
      button: true,
      label: '$label $value $detail',
      excludeSemantics: true,
      child: Material(
        color: background,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  toUpperTr(label),
                  style: OmvilaYazi.aciklama.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: OmvilaBosluk.bosluk2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: OmvilaYazi.metrik.copyWith(color: foreground),
                  ),
                ),
                if (detail.isNotEmpty)
                  Text(
                    detail,
                    style: OmvilaYazi.aciklama.copyWith(color: foreground),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Başlık: avatar, ad, rol ve şube. Personel kaydı varsa satır Profilim'i
/// açar; avatarın köşesinde kamera rozeti, sağda chevron (Profil).
class _Header extends StatelessWidget {
  const new({
    required this.name,
    required this.subtitle,
    required this.profile,
  });

  final String name;
  final String subtitle;
  final MyProfile? profile;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final p = profile;
    final row = Row(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            OmvilaAvatar(ad: name, boyut: 56, fotoUrl: p?.photoUrl),
            if (p != null)
              const Positioned(right: -4, bottom: -2, child: CameraBadge()),
          ],
        ),
        const SizedBox(width: OmvilaBosluk.bosluk3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  name,
                  style: OmvilaYazi.altSayfaBasligi.copyWith(color: r.metin),
                ),
              ),
              Text(
                subtitle,
                style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
              ),
            ],
          ),
        ),
        if (p != null) Icon(LucideIcons.chevronRight, size: 18, color: r.metin),
      ],
    );
    if (p == null) {
      return SurfaceCard(child: row);
    }

    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: Semantics(
        button: true,
        label: 'Profilim',
        child: InkWell(
          onTap: () => context.push(Routes.myProfile),
          borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
          child: Padding(
            padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
            child: row,
          ),
        ),
      ),
    );
  }
}
