import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/owner/data/billing_repository.dart';
import 'package:omvila_isletme/features/owner/presentation/credit_sheets.dart';
import 'package:omvila_isletme/features/owner/presentation/owner_scaffold.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Gönderen adının durum satırı.
String senderStatusLine(SmsSender s, {bool smsEnabled = true}) =>
    switch (s.status) {
      SmsSenderStatus.approved ||
      SmsSenderStatus.none when !smsEnabled => 'SMS açılınca kullanılır',
      SmsSenderStatus.approved => 'operatör onaylı',
      SmsSenderStatus.pending =>
        '${s.name ?? ''} başvurusu operatör onayı bekliyor',
      SmsSenderStatus.rejected =>
        '${s.name ?? ''} başvurusu onaylanmadı'
            '${s.rejectionReason == null ? '' : ': ${s.rejectionReason}'}',
      _ => 'Salon adıyla göndermek için başvurun',
    };

/// "862 · WhatsApp mesajı"; SMS de açıksa "862 · SMS · 120 WhatsApp".
(int, String) sentThisMonthText(SmsOverview s, MessageChannels channels) {
  final whatsApp = s.sentThisMonth.whatsAppCount ?? 0;
  return switch ((channels.whatsAppEnabled, channels.smsEnabled)) {
    (false, _) => (s.sentThisMonth.smsCount, 'SMS'),
    (true, true) => (
      s.sentThisMonth.smsCount,
      'SMS · ${formatCount(whatsApp)} WhatsApp',
    ),
    (true, false) => (whatsApp, 'WhatsApp mesajı'),
  };
}

/// "Kontör biterse WhatsApp mesajı gönderilmez."
String creditsEndNote(MessageChannels channels) {
  final what = switch ((channels.whatsAppEnabled, channels.smsEnabled)) {
    (false, _) => 'SMS',
    (true, true) => 'WhatsApp mesajı ve SMS',
    (true, false) => 'WhatsApp mesajı',
  };
  return 'Kontör biterse $what gönderilmez.';
}

/// SMS ve kontör (Kontor; settings.manage): bakiye, bu ay gönderilen,
/// gönderen adı; "Kontör al" yalnız subscription.manage ile. Kontör
/// markaya aittir.
class SmsScreen extends ConsumerWidget {
  /// Ekran.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canBuy =
        ref.watch(authControllerProvider).value?.can('subscription.manage') ??
        false;
    return OwnerLoader<SmsOverview>(
      title: 'SMS ve kontör',
      provider: smsOverviewProvider,
      errorTitle: 'Kontör bilgisi yüklenemedi',
      icon: LucideIcons.messageSquare,
      form: (s) => _SmsView(overview: s, canBuy: canBuy),
    );
  }
}

class _SmsView extends ConsumerWidget {
  const new({required this.overview, required this.canBuy});

  final SmsOverview overview;
  final bool canBuy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = context.omvilaRenkler;
    final s = overview;
    final channels = ref.watch(channelsProvider);
    final (sentCount, sentLabel) = sentThisMonthText(s, channels);
    final sender = s.sender;
    final days = s.estimatedDaysLeft;
    final pending = sender.status == SmsSenderStatus.pending;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk2,
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk6,
          ),
          children: [
            const ScreenTitle(title: 'SMS ve kontör', showBack: true),
            const SizedBox(height: OmvilaBosluk.bosluk1),
            Text(
              'Bütün şubeler için ortak',
              style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk5),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: OmvilaBosluk.bosluk3,
                children: [
                  Expanded(
                    child: BentoBlok(
                      ton: s.isLow ? BentoTonu.vurgu : BentoTonu.kum,
                      ustEtiket: 'MESAJ KONTÖRÜ',
                      deger: formatCount(s.creditBalance),
                      aciklama: days == null
                          ? null
                          : 'bu tempoyla ~$days gün yeter',
                    ),
                  ),
                  Expanded(
                    child: BentoBlok(
                      ton: BentoTonu.yuzey,
                      ustEtiket: 'BU AY GÖNDERİLEN',
                      deger: formatCount(sentCount),
                      aciklama:
                          '$sentLabel · '
                          '${formatCount(s.sentThisMonth.notificationCount)}'
                          ' bildirim',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk3),
            SurfaceCard(
              child: Row(
                spacing: OmvilaBosluk.bosluk3,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Gönderen adı',
                          style: OmvilaYazi.ikincil.copyWith(
                            color: r.metinIkincil,
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            sender.effectiveName,
                            style: OmvilaYazi.baslik2.copyWith(color: r.metin),
                          ),
                        ),
                        Text(
                          senderStatusLine(
                            sender,
                            smsEnabled: channels.smsEnabled,
                          ),
                          style: OmvilaYazi.aciklama.copyWith(
                            color: sender.status == SmsSenderStatus.rejected
                                ? r.hata
                                : r.metinIkincil,
                          ),
                        ),
                      ],
                    ),
                  ),
                  OmvilaButon(
                    etiket: sender.name == null ? 'Başvur' : 'Adı değiştir',
                    tur: OmvilaButonTuru.ikincil,
                    onPressed: pending ? null : () => showSenderSheet(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk3),
            DecoratedBox(
              decoration: BoxDecoration(
                color: r.uyariZemin,
                borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
              ),
              child: Padding(
                padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: OmvilaBosluk.bosluk3,
                  children: [
                    Icon(LucideIcons.triangleAlert, size: 20, color: r.uyari),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '${creditsEndNote(channels)} ',
                              style: OmvilaYazi.govdeGuclu.copyWith(
                                color: r.uyari,
                              ),
                            ),
                            TextSpan(
                              text:
                                  'Bakiye '
                                  '${formatCount(s.lowCreditThreshold)} '
                                  'kontörün altına düşünce size haber '
                                  'veririz.',
                            ),
                          ],
                        ),
                        style: OmvilaYazi.govde.copyWith(color: r.uyari),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            Text(
              'Kontör, havale eşleşince bakiyenize eklenir. Uygulama '
              'yüklü müşteriye önce bildirim gider; ulaşmazsa '
              '${channels.names}.',
              style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
            ),
          ],
        ),
      ),
      bottomNavigationBar: canBuy
          ? SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  OmvilaBosluk.bosluk4,
                  OmvilaBosluk.bosluk2,
                  OmvilaBosluk.bosluk4,
                  OmvilaBosluk.bosluk4,
                ),
                child: OmvilaButon(
                  etiket: 'Kontör al',
                  ikon: LucideIcons.coins,
                  tamGenislik: true,
                  onPressed: () => showCreditSheet(context),
                ),
              ),
            )
          : null,
    );
  }
}
