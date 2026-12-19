import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/appointments/presentation/appointment_format.dart'
    show money;
import 'package:omvila_isletme/features/calendar/presentation/calendar_screen.dart'
    show defaultTimeZone;
import 'package:omvila_isletme/features/owner/data/reports_repository.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Dönem etiketi: "25 Kasım", "18–24 Kasım", "28 Ekim – 3 Kasım".
String periodLabel(String from, String to) {
  if (from == to) {
    return formatDate(from, DateStyle.dayMonth);
  }

  return from.substring(0, 7) == to.substring(0, 7)
      ? '${int.parse(from.substring(8))}–${formatDate(to, DateStyle.dayMonth)}'
      : '${formatDate(from, DateStyle.dayMonth)} – '
            '${formatDate(to, DateStyle.dayMonth)}';
}

/// Raporlar ve prim (Raporlar, RaporlarBos; report.view, dilim-06 KK6):
/// Gün / Hafta / Ay; hak edilen gelir, tahsilat, gelmedi, online pay;
/// günlük tahsilat; personel ve prim (commission.view). Seçili şube.
class ReportsScreen extends ConsumerStatefulWidget {
  /// Ekran.
  const new({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  ReportPeriod _period = ReportPeriod.week;

  @override
  Widget build(BuildContext context) {
    final today = branchToday(ref.watch(clockProvider), defaultTimeZone);
    final range = periodRange(_period, today);
    final async = ref.watch(reportProvider(range));
    final data = async.value;
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(reportProvider(range).future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              OmvilaBosluk.bosluk4,
              OmvilaBosluk.bosluk2,
              OmvilaBosluk.bosluk4,
              OmvilaBosluk.bosluk6,
            ),
            children: [
              ScreenTitle(
                title: 'Raporlar ve prim',
                eyebrow: [
                  ?data?.branchName,
                  periodLabel(range.from, range.to),
                ].join(' · '),
                showBack: true,
              ),
              const SizedBox(height: OmvilaBosluk.bosluk4),
              OmvilaSegment<ReportPeriod>(
                ogeler: const [
                  OmvilaSegmentOgesi(ReportPeriod.day, 'Gün'),
                  OmvilaSegmentOgesi(ReportPeriod.week, 'Hafta'),
                  OmvilaSegmentOgesi(ReportPeriod.month, 'Ay'),
                ],
                secili: _period,
                onSecildi: (p) => setState(() => _period = p),
              ),
              const SizedBox(height: OmvilaBosluk.bosluk4),
              if (data == null && async.hasError)
                LoadError(
                  title: 'Rapor yüklenemedi',
                  error: async.error,
                  icon: LucideIcons.trendingUp,
                  onRetry: () => ref.invalidate(reportProvider(range)),
                )
              else if (data == null)
                const Loading()
              else if (isEmptyReport(data.overview))
                ..._empty(context)
              else
                ..._filled(context, data, today),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _empty(BuildContext context) => [
    const _Bento(
      earned: '—',
      earnedSub: null,
      collected: '—',
      noShow: '—',
      noShowSub: null,
      online: '—',
      onlineSub: null,
    ),
    const SizedBox(height: OmvilaBosluk.bosluk4),
    const OmvilaBosDurum(
      ikon: LucideIcons.trendingUp,
      baslik: 'Rapor için henüz veri yok',
      aciklama:
          'İlk randevular tamamlandıkça gelir, tahsilat, gelmeyenler ve '
          'prim burada oluşur. Prim, randevu tamamlandığında hesaplanır.',
    ),
  ];

  List<Widget> _filled(BuildContext context, ReportData d, String today) {
    final o = d.overview;
    final change = o.earnedRevenueChangePercent;
    final noShowPercent = o.noShow.percent;
    final onlinePercent = o.online.percent;
    final commissions = d.commissions;
    return [
      _Bento(
        earned: money(o.earnedRevenue),
        earnedSub:
            '${o.completedAppointmentCount} randevu'
            '${change == null ? '' : ' · ${formatChange(change)}'}',
        collected: money(o.collections),
        noShow: '${o.noShow.count}',
        noShowSub: [
          if (noShowPercent != null) formatPercent(noShowPercent),
          if (o.noShow.lostRevenue.amountMinor > 0)
            '${money(o.noShow.lostRevenue)} kayıp',
        ].join(' · '),
        online: onlinePercent == null ? '—' : formatPercent(onlinePercent),
        onlineSub: '${o.online.appointmentCount} randevu online',
      ),
      if (o.dailyCollections.length > 1) ...[
        const SizedBox(height: OmvilaBosluk.bosluk3),
        _DailyChart(days: o.dailyCollections),
      ],
      if (commissions != null) ...[
        const SizedBox(height: OmvilaBosluk.bosluk3),
        _CommissionCard(report: commissions),
      ],
    ];
  }
}

String _lira(int minor) =>
    money(Money(amountMinor: minor, currency: MoneyCurrencyEnum.TRY));

String _dayAmount(ReportOverviewDailyCollectionsInner d) =>
    '${formatDate(localDateOf(d.date), DateStyle.dayMonthShort)} '
    '${_lira(d.amountMinor)}';

class _Bento extends StatelessWidget {
  const new({
    required this.earned,
    required this.earnedSub,
    required this.collected,
    required this.noShow,
    required this.noShowSub,
    required this.online,
    required this.onlineSub,
  });

  final String earned;
  final String? earnedSub;
  final String collected;
  final String noShow;
  final String? noShowSub;
  final String online;
  final String? onlineSub;

  @override
  Widget build(BuildContext context) {
    Widget row(Widget a, Widget b) => IntrinsicHeight(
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
        row(
          BentoBlok(
            ton: BentoTonu.marka,
            ustEtiket: 'HAK EDİLEN GELİR',
            deger: earned,
            aciklama: earnedSub,
          ),
          BentoBlok(
            ton: BentoTonu.yuzey,
            ustEtiket: 'TAHSİLAT',
            deger: collected,
            aciklama: 'paket ve kaporalar dahil',
          ),
        ),
        row(
          BentoBlok(
            ton: BentoTonu.vurgu,
            ustEtiket: 'GELMEDİ',
            deger: noShow,
            aciklama: noShowSub == '' ? null : noShowSub,
          ),
          BentoBlok(
            ton: BentoTonu.kum,
            ustEtiket: 'ONLİNE PAY',
            deger: online,
            aciklama: onlineSub,
          ),
        ),
      ],
    );
  }
}

class _DailyChart extends StatelessWidget {
  const new({required this.days});

  final List<ReportOverviewDailyCollectionsInner> days;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final max = days.fold<int>(
      0,
      (m, d) => d.amountMinor > m ? d.amountMinor : m,
    );
    final closed = closedDaysLabel([
      for (final d in days)
        if (d.isClosed) localDateOf(d.date),
    ]);
    final labelStyle = OmvilaYazi.aciklama.copyWith(color: r.metinIkincil);
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Günlük tahsilat',
                  style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                ),
              ),
              if (closed != null) Text(closed, style: labelStyle),
            ],
          ),
          const SizedBox(height: OmvilaBosluk.bosluk3),
          Semantics(
            label: [for (final d in days) _dayAmount(d)].join(', '),
            excludeSemantics: true,
            child: SizedBox(
              height: 120,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: days.length > 10 ? 2 : OmvilaBosluk.bosluk2,
                children: [
                  for (final d in days)
                    Expanded(
                      child: d.isClosed || d.amountMinor <= 0 || max == 0
                          ? Container(height: 2, color: r.cizgi)
                          : FractionallySizedBox(
                              heightFactor: d.amountMinor / max,
                              alignment: Alignment.bottomCenter,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: r.metinMarka,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(OmvilaKose.koseSm),
                                  ),
                                ),
                              ),
                            ),
                    ),
                ],
              ),
            ),
          ),
          if (days.length <= 7) ...[
            const SizedBox(height: OmvilaBosluk.bosluk2),
            Row(
              children: [
                for (final d in days)
                  Expanded(
                    child: Text(
                      formatDate(localDateOf(d.date), DateStyle.weekdayShort),
                      textAlign: TextAlign.center,
                      style: labelStyle,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _CommissionCard extends StatelessWidget {
  const new({required this.report});

  final CommissionReport report;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final sub = OmvilaYazi.ikincil.copyWith(color: r.metinIkincil);
    final strong = OmvilaYazi.govdeGuclu.copyWith(color: r.metin);
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Personel ve prim', style: strong),
          const SizedBox(height: OmvilaBosluk.bosluk2),
          if (report.items.isEmpty)
            Text('Bu dönemde prim yok.', style: sub)
          else
            for (final row in report.items) ...[
              Divider(height: 1, color: r.cizgi),
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: OmvilaBosluk.bosluk3,
                ),
                child: Row(
                  spacing: OmvilaBosluk.bosluk3,
                  children: [
                    InitialsAvatar(name: row.staffName),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(row.staffName, style: strong),
                          Text(
                            [
                              '${row.appointmentCount} randevu',
                              _lira(row.serviceRevenueMinor),
                              if (row.serviceCommissionPercent case final p?)
                                formatPercent(p),
                            ].join(' · '),
                            style: sub,
                          ),
                        ],
                      ),
                    ),
                    Text(_lira(row.totalCommissionMinor), style: strong),
                  ],
                ),
              ),
            ],
          Divider(height: 1, color: r.cizgi),
          const SizedBox(height: OmvilaBosluk.bosluk3),
          Row(
            spacing: OmvilaBosluk.bosluk3,
            children: [
              Expanded(
                child: Text(
                  'Gelmeyen ve iptal edilen randevular prime dahil değil.',
                  style: sub,
                ),
              ),
              Text(
                _lira(report.totalCommissionMinor),
                style: OmvilaYazi.baslik3.copyWith(color: r.metin),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
