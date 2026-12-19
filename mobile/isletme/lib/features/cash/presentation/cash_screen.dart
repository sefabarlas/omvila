import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/appointments/presentation/appointment_format.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/branches/data/branch_selection.dart';
import 'package:omvila_isletme/features/calendar/presentation/calendar_screen.dart'
    show defaultTimeZone;
import 'package:omvila_isletme/features/cash/data/cash_repository.dart';
import 'package:omvila_isletme/features/cash/presentation/cash_close_sheet.dart';
import 'package:omvila_isletme/features/cash/presentation/cash_format.dart';
import 'package:omvila_isletme/features/products/data/product_repository.dart';
import 'package:omvila_isletme/features/products/presentation/product_return_sheet.dart';
import 'package:omvila_isletme/features/shell/presentation/tabs.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Kasa (Kasa, KasaBos, Dilim 10): seçili şubenin bir yerel günündeki
/// tahsilatlar, yöntem kartları ve "Günü kapat" (`cash.close`). Saat
/// simgesi önceki bir günü açar. Uygulama ödeme almaz; "Kart" salonun
/// POS'udur. İzin: `payment.collect`.
class CashScreen extends ConsumerStatefulWidget {
  /// Kasa.
  const new({super.key});

  @override
  ConsumerState<CashScreen> createState() => _CashScreenState();
}

class _CashScreenState extends ConsumerState<CashScreen> {
  String? _date;

  Future<void> _pickDay(String today) async {
    final picked = await showDatePicker(
      context: context,
      helpText: 'Önceki günler',
      confirmText: 'Günü aç',
      cancelText: 'Vazgeç',
      initialDate: parseLocalDate(_date ?? addDays(today, -1)),
      firstDate: parseLocalDate(addDays(today, -3650)),
      lastDate: parseLocalDate(today),
    );
    if (picked != null && mounted) {
      final day = localDateOf(picked);
      setState(() => _date = day == today ? null : day);
    }
  }

  Future<void> _return(String productSaleId, CashDay day) async {
    final changed = await showOmvilaSheet<bool>(
      context,
      builder: (_) => ProductReturnSheet(productSaleId: productSaleId),
    );
    if ((changed ?? false) && mounted) {
      ref.invalidate(cashDayProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authControllerProvider).value;
    final branch = ref.watch(currentBranchProvider);
    if (session == null || branch == null) {
      return const SizedBox.shrink();
    }

    final today = branchToday(ref.watch(clockProvider), defaultTimeZone);
    final date = _date ?? today;
    final key = (branchId: branch.id, date: date);
    final async = ref.watch(cashDayProvider(key));
    final day = async.value;
    final canClose =
        session.can('cash.close') &&
        day != null &&
        day.status == CashDayStatusEnum.open &&
        day.payments.isNotEmpty;

    Future<void> close() async {
      final changed = await showOmvilaSheet<bool>(
        context,
        builder: (_) => CashCloseSheet(day: day!, dayKey: key),
      );
      if (changed ?? false) {
        ref.invalidate(cashDayProvider(key));
      }
    }

    final r = context.omvilaRenkler;
    final status = switch (day?.status) {
      CashDayStatusEnum.open => 'gün açık',
      CashDayStatusEnum.closed => 'gün kapatıldı',
      _ => null,
    };
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(cashDayProvider(key).future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              OmvilaBosluk.bosluk4,
              OmvilaBosluk.bosluk2,
              OmvilaBosluk.bosluk4,
              OmvilaBosluk.bosluk8,
            ),
            children: [
              ScreenTitle(
                title: 'Kasa',
                eyebrow: [
                  formatDate(date, DateStyle.panel),
                  ?status,
                ].join(' · '),
                showBack: true,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: OmvilaBosluk.bosluk2,
                  children: [
                    if (canViewProducts(session.can))
                      IconButton.filled(
                        onPressed: () => context.push(Routes.products),
                        tooltip: 'Ürünler',
                        style: IconButton.styleFrom(
                          backgroundColor: r.metin,
                          foregroundColor: r.zemin,
                          fixedSize: const Size(44, 44),
                        ),
                        icon: const Icon(LucideIcons.packageOpen, size: 20),
                      ),
                    IconButton.filled(
                      onPressed: () => _pickDay(today),
                      tooltip: 'Önceki günler',
                      style: IconButton.styleFrom(
                        backgroundColor: r.metin,
                        foregroundColor: r.zemin,
                        fixedSize: const Size(44, 44),
                      ),
                      icon: const Icon(LucideIcons.history, size: 20),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: OmvilaBosluk.bosluk4),
              if (day != null)
                ..._content(context, day, isToday: date == today)
              else if (async.hasError)
                LoadError(
                  title: 'Kasa yüklenemedi',
                  error: async.error,
                  icon: LucideIcons.wallet,
                  onRetry: () => ref.invalidate(cashDayProvider(key)),
                )
              else
                const Loading(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: canClose
          ? SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  OmvilaBosluk.bosluk4,
                  OmvilaBosluk.bosluk2,
                  OmvilaBosluk.bosluk4,
                  OmvilaBosluk.bosluk3,
                ),
                child: OmvilaButon(
                  etiket: 'Günü kapat',
                  ikon: LucideIcons.lock,
                  boyut: OmvilaButonBoyutu.lg,
                  tamGenislik: true,
                  onPressed: close,
                ),
              ),
            )
          : null,
    );
  }

  List<Widget> _content(
    BuildContext context,
    CashDay day, {
    required bool isToday,
  }) {
    final r = context.omvilaRenkler;
    final closing = day.closing;
    if (day.payments.isEmpty) {
      return [
        _Totals(day: day, empty: true, isToday: isToday),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        SurfaceCard(
          padding: const EdgeInsets.symmetric(vertical: OmvilaBosluk.bosluk6),
          child: OmvilaBosDurum(
            ikon: LucideIcons.wallet,
            baslik: isToday
                ? 'Bugün henüz tahsilat yok'
                : 'Bu gün tahsilat yok',
            aciklama:
                'Randevuyu tamamlayıp ödeme aldığınızda hareketler burada '
                'listelenir. Gün sonunda kasayı kapatırsınız.',
            eylemEtiketi: isToday ? 'Bugünkü randevular' : 'Günün randevuları',
            eylemIkonu: LucideIcons.calendar,
            onEylem: () => context.go(Routes.calendar),
          ),
        ),
        if (closing != null) ...[
          const SizedBox(height: OmvilaBosluk.bosluk4),
          _ClosedCard(closing: closing, timeZone: day.timeZone),
        ],
      ];
    }

    return [
      _Totals(day: day, empty: false, isToday: isToday),
      const SizedBox(height: OmvilaBosluk.bosluk6),
      SectionHeader('Tahsilatlar', action: '${day.payments.length}'),
      const SizedBox(height: OmvilaBosluk.bosluk2),
      SurfaceCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (final (i, p) in day.payments.indexed) ...[
              if (i > 0) Divider(height: 1, color: r.cizgi),
              _PaymentRow(
                payment: p,
                timeZone: day.timeZone,
                onTap: p.productSaleId == null
                    ? null
                    : () => _return(p.productSaleId!, day),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: OmvilaBosluk.bosluk3),
      Text(
        'Paket, hediye çeki ve ürün satışı tahsilattır. Ürün satırına '
        'dokununca iade alınır; fiş ve faturayı kendi kasanızdan kesersiniz.',
        style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
      ),
      if (closing != null) ...[
        const SizedBox(height: OmvilaBosluk.bosluk4),
        _ClosedCard(closing: closing, timeZone: day.timeZone),
      ],
    ];
  }
}

/// Dört yöntem kartı. Boş günde tonlar ve alt yazılar KasaBos'taki gibi.
class _Totals extends StatelessWidget {
  const new({required this.day, required this.empty, required this.isToday});

  final CashDay day;
  final bool empty;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final transfer = day.transfer;
    final transferParts = [
      if (transfer.otherAmount.amountMinor > 0)
        '${money(transfer.otherAmount)} ödeme',
      if (transfer.depositAmount.amountMinor > 0)
        '${money(transfer.depositAmount)} kapora',
    ];
    Widget pair(Widget a, Widget b) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: OmvilaBosluk.bosluk3,
        children: [
          Expanded(child: a),
          Expanded(child: b),
        ],
      ),
    );
    return Column(
      spacing: OmvilaBosluk.bosluk3,
      children: [
        pair(
          BentoBlok(
            ton: BentoTonu.marka,
            ustEtiket: empty
                ? 'Tahsilat'
                : isToday
                ? 'Bugün tahsil edilen'
                : 'Tahsil edilen',
            deger: money(day.total.amount),
            aciklama: empty
                ? (isToday ? 'bugün' : 'bu gün')
                : '${day.total.count} ödeme',
          ),
          BentoBlok(
            ton: empty ? BentoTonu.kum : BentoTonu.yuzey,
            ustEtiket: 'Nakit',
            deger: money(day.expectedCash),
            aciklama: empty ? 'kasada' : 'kasada olmalı',
          ),
        ),
        pair(
          BentoBlok(
            ton: BentoTonu.yuzey,
            ustEtiket: 'Kart',
            deger: money(day.card.amount),
            aciklama: 'POS',
          ),
          BentoBlok(
            ton: empty ? BentoTonu.yuzey : BentoTonu.kum,
            ustEtiket: 'Havale',
            deger: money(transfer.amount),
            aciklama: transferParts.isEmpty
                ? 'kapora dahil'
                : transferParts.join(' · '),
          ),
        ),
      ],
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const new({required this.payment, required this.timeZone, this.onTap});

  final PaymentView payment;
  final String timeZone;

  /// Ürün satışı satırı: "Ürün iadesi".
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final p = payment;
    final tap = onTap;
    final row = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: OmvilaBosluk.bosluk4,
        vertical: OmvilaBosluk.bosluk3,
      ),
      child: Row(
        spacing: OmvilaBosluk.bosluk3,
        children: [
          SizedBox(
            width: MediaQuery.textScalerOf(context).scale(44),
            child: Text(
              formatTime(p.paidUtc, timeZone),
              style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.customer?.fullName ?? 'Müşterisiz satış',
                  style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                ),
                Text(
                  paymentItemLabel(p, timeZone),
                  style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: OmvilaBosluk.bosluk1,
            children: [
              Text(
                money(p.amount),
                style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
              ),
              TagPill(paymentMethodLabel(p.method), tone: TagTone.notr),
            ],
          ),
          if (tap != null)
            Icon(LucideIcons.chevronRight, size: 20, color: r.metinIkincil),
        ],
      ),
    );
    return tap == null ? row : InkWell(onTap: tap, child: row);
  }
}

/// Kapatılmış gün: sayım özeti (CashDayClose).
class _ClosedCard extends StatelessWidget {
  const new({required this.closing, required this.timeZone});

  final CashDayClosing closing;
  final String timeZone;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final by = [
      ?closing.closedByName,
      formatTime(closing.closedUtc, timeZone),
    ].join(' · ');
    final note = closing.differenceNote;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Gün kapatıldı',
            style: OmvilaYazi.baslik3.copyWith(color: r.metin),
          ),
          Text(by, style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil)),
          const SizedBox(height: OmvilaBosluk.bosluk2),
          LabelValueRows(
            dense: true,
            rows: [
              LabelValue('Sayılan nakit', money(closing.countedCash)),
              LabelValue('Beklenen', money(closing.expectedCash)),
              LabelValue(
                'Fark',
                differenceLabel(
                  closing.differenceMinor,
                  closing.countedCash.currency,
                ),
                valueColor: differenceColor(context, closing.differenceMinor),
              ),
            ],
          ),
          if (note != null && note.isNotEmpty)
            Text(
              'Fark açıklaması: $note',
              style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
            ),
        ],
      ),
    );
  }
}
