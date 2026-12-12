import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/appointments/presentation/appointment_format.dart'
    show money;
import 'package:omvila_isletme/features/calendar/presentation/calendar_screen.dart'
    show defaultTimeZone;
import 'package:omvila_isletme/features/owner/data/subscription_repository.dart';
import 'package:omvila_isletme/features/owner/presentation/owner_scaffold.dart';
import 'package:omvila_isletme/features/owner/presentation/transfer_widgets.dart';
import 'package:omvila_isletme/shared/choice_sheet.dart' show RowsCard;
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Fatura durumu (panelle aynı).
(String, TagTone) invoiceStatusLabel(SubscriptionInvoiceStatus s) =>
    switch (s) {
      SubscriptionInvoiceStatus.paid => ('Ödendi', TagTone.basari),
      SubscriptionInvoiceStatus.issued => ('Kesildi', TagTone.bilgi),
      SubscriptionInvoiceStatus.failed => ('Başarısız', TagTone.hata),
      _ => ('İptal', TagTone.notr),
    };

/// Bildirim günü ("18 Kasım").
String noticeDay(PaymentNoticeSummary n) => formatDate(
  toBranchDate(n.notifiedUtc, defaultTimeZone),
  DateStyle.dayMonth,
);

/// Abonelik ve fatura (Abonelik; subscription.manage, yalnız Owner):
/// şerit, plan, şube, personel, faturalar (PDF paylaş), havale bilgisi,
/// "Havaleyi bildir". OMVILA ödeme almaz; abonelik havaleyle ödenir.
class SubscriptionScreen extends StatelessWidget {
  /// Ekran.
  const new({super.key});

  @override
  Widget build(BuildContext context) => OwnerLoader<SubscriptionData>(
    title: 'Abonelik ve fatura',
    provider: subscriptionProvider,
    errorTitle: 'Abonelik yüklenemedi',
    icon: LucideIcons.receipt,
    form: (d) => _View(data: d),
  );
}

class _View extends ConsumerWidget {
  const new({required this.data});

  final SubscriptionData data;

  Future<void> _share(
    BuildContext context,
    WidgetRef ref,
    SubscriptionInvoice i,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final pdf = await fetchInvoicePdf(ref.read(apiProvider), i.id);
      await ref.read(shareFileProvider)(
        pdf,
        '${i.invoiceNumber}.pdf',
        'application/pdf',
      );
    } on ApiProblem catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e.code))));
    }
  }

  Future<void> _notify(BuildContext context, WidgetRef ref) async {
    final done = await showOmvilaSheet<bool>(
      context,
      builder: (_) =>
          const TransferNoticeSheet(purpose: PaymentNoticePurpose.subscription),
    );
    if (done ?? false) {
      ref.invalidate(subscriptionProvider);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = context.omvilaRenkler;
    final d = data.detail;
    final today = branchToday(ref.watch(clockProvider), defaultTimeZone);
    final strip = subscriptionStrip(d, today);
    final pending = d.pendingNotice;
    final amount = d.amountDue;
    final note = OmvilaYazi.aciklama.copyWith(color: r.metinIkincil);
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
            const ScreenTitle(title: 'Abonelik ve fatura', showBack: true),
            const SizedBox(height: OmvilaBosluk.bosluk1),
            Text(
              'OMVILA aboneliği',
              style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
            ),
            if (strip != null) ...[
              const SizedBox(height: OmvilaBosluk.bosluk4),
              _Strip(title: strip.title, body: strip.body, warn: strip.warn),
            ],
            const SizedBox(height: OmvilaBosluk.bosluk4),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: OmvilaBosluk.bosluk2,
                children: [
                  Expanded(
                    child: BentoBlok(
                      ton: BentoTonu.marka,
                      ustEtiket: 'PLAN',
                      deger: d.plan.name,
                      aciklama: planDetail(d),
                    ),
                  ),
                  Expanded(
                    child: BentoBlok(
                      ton: BentoTonu.yuzey,
                      ustEtiket: 'ŞUBE',
                      deger: '${d.branches.count}',
                      aciklama: branchDetail(d.branches),
                    ),
                  ),
                  Expanded(
                    child: BentoBlok(
                      ton: BentoTonu.yuzey,
                      ustEtiket: 'PERSONEL',
                      deger: '${d.staff.count}',
                      aciklama: staffDetail(d.staff),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk6),
            Row(
              children: [
                const Expanded(child: SectionHeader('Faturalar')),
                Text('e-Arşiv değil, bilgi amaçlı', style: note),
              ],
            ),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            if (data.invoices.isEmpty)
              SurfaceCard(
                child: Text(
                  'Henüz fatura yok. Fatura kesildiğinde burada görünür.',
                  style: note,
                ),
              )
            else
              RowsCard(
                rows: [
                  for (final i in data.invoices)
                    _InvoiceRow(
                      invoice: i,
                      onShare: () => _share(context, ref, i),
                    ),
                ],
              ),
            const SizedBox(height: OmvilaBosluk.bosluk6),
            const SectionHeader('Havale / EFT ile öde'),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: OmvilaBosluk.bosluk3,
                children: [
                  TransferInfoCard(
                    fields: TransferInfoCard.standard(
                      account: d.omvilaBankAccount,
                      code: d.transferCode,
                      amount: amount == null ? null : money(amount),
                    ),
                  ),
                  if (pending != null)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: OmvilaBosluk.bosluk2,
                      children: [
                        const TagPill(
                          'Eşleştirme bekliyor',
                          tone: TagTone.bilgi,
                        ),
                        Expanded(
                          child: Text(
                            'Havale ${noticeDay(pending)} tarihinde '
                            'bildirildi; ekibimiz eşleştirince aboneliğiniz '
                            'etkinleşir.',
                            style: note,
                          ),
                        ),
                      ],
                    )
                  else
                    Text(
                      'Açıklamaya kodu yazmayı unutmayın. Gönderdiyseniz '
                      'bildirin; ekibimiz banka hareketiyle eşleştirince '
                      'aboneliğiniz etkinleşir.',
                      style: note,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: pending == null && d.omvilaBankAccount != null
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
                  etiket: 'Havaleyi bildir',
                  ikon: LucideIcons.send,
                  tamGenislik: true,
                  onPressed: () => _notify(context, ref),
                ),
              ),
            )
          : null,
    );
  }
}

class _Strip extends StatelessWidget {
  const new({required this.title, required this.body, required this.warn});

  final String title;
  final String? body;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final fg = warn ? r.uyari : r.bilgi;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: warn ? r.uyariZemin : r.bilgiZemin,
        borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
      ),
      child: Padding(
        padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: OmvilaBosluk.bosluk3,
          children: [
            Icon(
              warn ? LucideIcons.triangleAlert : LucideIcons.info,
              size: 20,
              color: fg,
            ),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: title,
                      style: OmvilaYazi.govdeGuclu.copyWith(color: fg),
                    ),
                    if (body case final b?) TextSpan(text: ' $b'),
                  ],
                ),
                style: OmvilaYazi.govde.copyWith(color: fg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InvoiceRow extends StatelessWidget {
  const new({required this.invoice, required this.onShare});

  final SubscriptionInvoice invoice;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final (label, tone) = invoiceStatusLabel(invoice.status);
    return Padding(
      padding: const EdgeInsets.only(
        left: OmvilaBosluk.bosluk4,
        top: OmvilaBosluk.bosluk3,
        bottom: OmvilaBosluk.bosluk3,
      ),
      child: Row(
        spacing: OmvilaBosluk.bosluk3,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  invoice.invoiceNumber,
                  style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                ),
                Text(
                  '${invoicePeriod(invoice)} · ${money(invoice.total)}',
                  style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                ),
              ],
            ),
          ),
          TagPill(label, tone: tone),
          IconButton(
            tooltip: '${invoice.invoiceNumber} PDF paylaş',
            icon: Icon(LucideIcons.share2, size: 20, color: r.metin),
            onPressed: onShare,
          ),
        ],
      ),
    );
  }
}
