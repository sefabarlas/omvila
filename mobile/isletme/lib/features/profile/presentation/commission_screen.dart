import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/profile/data/profile_repository.dart';
import 'package:omvila_isletme/features/today/presentation/today_format.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// "Son primler"de "Tümü"nden önce gösterilen kayıt sayısı (yerleşim).
const _visibleEntries = 2;

/// Primim (Menü'deki prim kutularından): kendi prim özeti, bu hafta, son
/// primler (KK10, K2; yalnız kendi primi).
class CommissionScreen extends ConsumerWidget {
  /// Primim.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final commission = ref.watch(myCommissionProvider);
    final summary = commission.value;
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(myCommissionProvider.future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              OmvilaBosluk.bosluk4,
              OmvilaBosluk.bosluk2,
              OmvilaBosluk.bosluk4,
              OmvilaBosluk.bosluk8,
            ),
            children: [
              const ScreenTitle(title: 'Primim', showBack: true),
              const SizedBox(height: OmvilaBosluk.bosluk4),
              if (commission.hasError && !commission.isLoading)
                LoadError(
                  title: 'Primim yüklenemedi',
                  error: commission.error,
                  icon: LucideIcons.wallet,
                  onRetry: () => ref.invalidate(myCommissionProvider),
                )
              else if (summary != null)
                _Commission(summary: summary)
              else if (commission.isLoading)
                const Loading(),
            ],
          ),
        ),
      ),
    );
  }
}

/// "1–25 Kasım" (aynı ay) veya "28 Ekim–3 Kasım".
String periodLabel(String from, String to) {
  final end = formatDate(to, DateStyle.dayMonth);
  return from.substring(0, 7) == to.substring(0, 7)
      ? '${formatDate(from, DateStyle.day)}–$end'
      : '${formatDate(from, DateStyle.dayMonth)}–$end';
}

class _Commission extends ConsumerStatefulWidget {
  const new({required this.summary});

  final MyCommissionSummary summary;

  @override
  ConsumerState<_Commission> createState() => _CommissionState();
}

class _CommissionState extends ConsumerState<_Commission> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final s = widget.summary;
    final currency = s.currency.value;
    final rating = s.averageRating;
    final noShow = s.noShowPercent;
    final next = s.nextAccrual;
    final today = branchToday(ref.watch(clockProvider), s.timeZone);
    final entries = _all ? s.entries : s.entries.take(_visibleEntries);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SurfaceCard(
          color: r.blokMarka,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      toUpperTr('${commissionLabel(s.month)}m'),
                      style: OmvilaYazi.aciklama.copyWith(
                        color: r.metinTers,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  Text(
                    periodLabel(localDateOf(s.from), localDateOf(s.to)),
                    style: OmvilaYazi.aciklama.copyWith(color: r.metinTers),
                  ),
                ],
              ),
              const SizedBox(height: OmvilaBosluk.bosluk2),
              Text(
                formatMoney(s.totalMinor, currency: currency),
                style: OmvilaYazi.metrik.copyWith(color: r.metinTers),
              ),
              Text(
                'Hizmet geliri '
                '${formatMoney(s.serviceRevenueMinor, currency: currency)}',
                style: OmvilaYazi.aciklama.copyWith(color: r.metinTers),
              ),
            ],
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: OmvilaBosluk.bosluk2,
            children: [
              Expanded(
                child: StatTile(
                  label: 'Randevu',
                  value: formatCount(s.appointmentCount),
                  tone: BentoTonu.kum,
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Puan',
                  value: rating == null
                      ? '—'
                      : rating.toStringAsFixed(1).replaceAll('.', ','),
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Gelmedi',
                  value: noShow == null ? '—' : '%${noShow.round()}',
                ),
              ),
            ],
          ),
        ),
        if (s.thisWeek.isNotEmpty) ...[
          const SizedBox(height: OmvilaBosluk.bosluk3),
          _WeekChart(
            days: s.thisWeek,
            today: localDateOf(s.to),
            currency: currency,
          ),
        ],
        const SizedBox(height: OmvilaBosluk.bosluk5),
        SectionHeader(
          'Son primler',
          action: s.entries.length > _visibleEntries && !_all ? 'Tümü' : null,
          onAction: () => setState(() => _all = true),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk2),
        if (s.entries.isEmpty)
          Text(
            'Bu ay henüz prim yok.',
            style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
          ),
        for (final e in entries) ...[
          _EntryRow(entry: e, today: today, timeZone: s.timeZone),
          const SizedBox(height: OmvilaBosluk.bosluk2),
        ],
        Text(
          next == null
              ? 'Prim randevu tamamlandığında hak edilir.'
              : 'Prim randevu tamamlandığında hak edilir. '
                    '${next.customerName} randevusu bitince eklenecek.',
          style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
        ),
      ],
    );
  }
}

/// "Bu hafta": Pazartesi–Pazar sabit yedi sütun (tasarım); sunucu yalnız
/// bugüne kadarki günleri verir, gelecek günler boş çubukla çizilir. En çok
/// randevulu gün vurgulu.
class _WeekChart extends StatelessWidget {
  const new({required this.days, required this.today, required this.currency});

  final List<CommissionWeekDay> days;

  /// Dönem sonu (bu ayda bugün), "2026-11-25".
  final String today;
  final String currency;

  static const _barHeight = 56.0;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final maxAmount = days.fold<int>(
      0,
      (m, d) => d.amountMinor > m ? d.amountMinor : m,
    );
    final busiest = days.reduce(
      (a, b) => b.appointmentCount > a.appointmentCount ? b : a,
    );
    final byDate = {for (final d in days) localDateOf(d.date): d};
    final monday = addDays(today, 1 - parseLocalDate(today).weekday);
    final week = [for (var i = 0; i < 7; i++) addDays(monday, i)];
    final busiestLabel = busiest.appointmentCount == 0
        ? null
        : '${formatDate(localDateOf(busiest.date), DateStyle.weekdayShort)} '
              'en yoğun';
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Bu hafta',
                  style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                ),
              ),
              if (busiestLabel != null)
                Text(
                  busiestLabel,
                  style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
                ),
            ],
          ),
          const SizedBox(height: OmvilaBosluk.bosluk3),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: OmvilaBosluk.bosluk2,
            children: [
              for (final date in week)
                Expanded(
                  child: _bar(context, date, byDate[date], maxAmount, busiest),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bar(
    BuildContext context,
    String date,
    CommissionWeekDay? d,
    int maxAmount,
    CommissionWeekDay busiest,
  ) {
    final r = context.omvilaRenkler;
    final label = formatDate(date, DateStyle.weekdayShort);
    final future = d == null && date.compareTo(today) > 0;
    final amount = d?.amountMinor ?? 0;
    final column = Column(
      children: [
        Container(
          height: maxAmount == 0
              ? 4
              : 4 + (_barHeight - 4) * amount / maxAmount,
          decoration: BoxDecoration(
            color: future
                ? r.zeminIkincil
                : identical(d, busiest) && busiest.appointmentCount > 0
                ? r.marka
                // Vurgusuz gün belirgin nane tonu (Profil).
                : r.blokMarkaHap.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(OmvilaKose.koseSm),
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk1),
        Text(label, style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil)),
      ],
    );
    // Gelecek gün okunmaz (sahte değer yok).
    return future
        ? ExcludeSemantics(child: column)
        : Semantics(
            label:
                '${formatDate(date, DateStyle.weekday)} '
                '${formatMoney(amount, currency: currency)}',
            excludeSemantics: true,
            child: column,
          );
  }
}

class _EntryRow extends StatelessWidget {
  const new({required this.entry, required this.today, required this.timeZone});

  final MyCommissionEntry entry;
  final String today;
  final String timeZone;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final e = entry;
    final reversed = e.status == CommissionEntryStatus.reversed;
    final amount = formatMoney(e.amountMinor.abs());
    final day = relativeDay(toBranchDate(e.occurredUtc, timeZone), today);
    return SurfaceCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.customerName,
                  style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                ),
                Text(
                  '$day ${formatTime(e.occurredUtc, timeZone)} · '
                  '${e.description}',
                  style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
                ),
              ],
            ),
          ),
          Text(
            reversed || e.amountMinor < 0 ? '−$amount' : '+$amount',
            style: OmvilaYazi.govdeGuclu.copyWith(
              color: reversed || e.amountMinor < 0 ? r.hata : r.basari,
            ),
          ),
        ],
      ),
    );
  }
}
