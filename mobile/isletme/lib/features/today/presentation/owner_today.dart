import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/appointments/presentation/appointment_format.dart'
    show money;
import 'package:omvila_isletme/features/shell/presentation/tabs.dart';
import 'package:omvila_isletme/features/today/data/owner_today_repository.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Sahip bentosu (MainSahip): BUGÜNKÜ CİRO (marka), ONAY BEKLİYOR (vurgu),
/// SIRADA (kum), BU HAFTA DOLULUK (yüzey). İzne bağlı kartlar null gelir,
/// gösterilmez.
class OwnerBento extends StatelessWidget {
  /// Bento.
  const new({required this.data, required this.now, super.key});

  /// Sahip özeti.
  final OwnerToday data;

  /// Sunucu saatine göre şimdi.
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final o = data.overview;
    final pending = o.pendingApproval;
    // Kapora bekleyenler "Dikkat isteyenler"de ayrı satırdır (panelle aynı).
    final approvals = data.queue?.items
        .where((i) => !depositAwaitedItem(i))
        .toList();
    final pendingCount = approvals?.length ?? pending?.count;
    final earliest = approvals == null
        ? pending?.earliestHoldExpiresUtc
        : approvals
              .map((i) => i.holdExpiresUtc)
              .fold<DateTime?>(
                null,
                (m, d) => m == null || d.isBefore(m) ? d : m,
              );
    final walkIns = o.walkIns;
    final wait = walkIns?.estimatedWaitMinutesForNew;
    final week = o.weeklyOccupancy;
    final blocks = <Widget>[
      BentoBlok(
        ton: BentoTonu.marka,
        ustEtiket: 'Bugünkü ciro',
        deger: money(o.todayRevenue),
        aciklama: '${o.todayAppointmentCount} randevu',
      ),
      if (pendingCount != null)
        BentoBlok(
          ton: BentoTonu.vurgu,
          ustEtiket: 'Onay bekliyor',
          deger: formatCount(pendingCount),
          aciklama: pendingCount > 0 && earliest != null
              ? holdLine(earliest, now)
              : null,
          onTap: pendingCount > 0 ? () => context.go(Routes.calendar) : null,
        ),
      if (walkIns != null)
        BentoBlok(
          ton: BentoTonu.kum,
          ustEtiket: 'Sırada',
          deger: formatCount(walkIns.waitingCount),
          aciklama: wait == null ? null : '~${formatDuration(wait)} bekleme',
          onTap: () => context.push(Routes.walkIns),
        ),
      BentoBlok(
        ton: BentoTonu.yuzey,
        ustEtiket: 'Bu hafta doluluk',
        deger: week.percent == null ? '—' : '%${week.percent}',
        aciklama: week.previousWeekPercent == null
            ? null
            : 'geçen hafta %${week.previousWeekPercent}',
      ),
    ];
    return Column(
      spacing: OmvilaBosluk.bosluk3,
      children: [
        for (var i = 0; i < blocks.length; i += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: OmvilaBosluk.bosluk3,
              children: [
                Expanded(child: blocks[i]),
                if (i + 1 < blocks.length)
                  Expanded(child: blocks[i + 1])
                else
                  const Spacer(),
              ],
            ),
          ),
      ],
    );
  }
}

enum _Tone { uyari, hata, basari }

/// "Dikkat isteyenler" (MainSahip): kapora bekleyen her talep, bugün
/// gelmedi olarak işaretlenen her randevu, tekrar zamanı gelen müşteriler.
/// Satıra dokununca randevu ayrıntısı veya Müşteriler › Tekrar zamanı.
/// Satır yoksa kart gösterilmez.
class AttentionCard extends StatelessWidget {
  /// Kart.
  const new({required this.data, required this.now, super.key});

  /// Sahip özeti.
  final OwnerToday data;

  /// Sunucu saatine göre şimdi.
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final o = data.overview;
    final rebook = data.rebook;
    final rows = <Widget>[
      for (final i
          in data.queue?.items.where(depositAwaitedItem) ??
              const <PendingApprovalItem>[])
        _Row(
          tone: _Tone.uyari,
          icon: LucideIcons.clock,
          title: '${i.customerName} kapora bekliyor',
          subtitle: depositLine(i, now),
          onTap: () => context.push(Routes.appointment(i.appointmentId)),
        ),
      for (final n in o.noShows ?? const <OverviewNoShow>[])
        _Row(
          tone: _Tone.hata,
          icon: LucideIcons.userX,
          title: '${n.customerName} gelmedi olarak işaretlendi',
          subtitle: noShowLine(n, o.noShowAfterMinutes, o.timeZone),
          onTap: () => context.push(Routes.appointment(n.appointmentId)),
        ),
      if (rebook != null && rebook.total > 0)
        _Row(
          tone: _Tone.basari,
          icon: LucideIcons.phone,
          title: '${rebook.total} müşterinin tekrar zamanı geldi',
          subtitle: rebookNames(rebook),
          onTap: () => context.go(Routes.customersRebook),
        ),
    ];
    if (rows.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: OmvilaBosluk.bosluk6),
        Semantics(
          header: true,
          child: Text(
            'Dikkat isteyenler',
            style: OmvilaYazi.baslik3.copyWith(
              color: r.metin,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        DecoratedBox(
          decoration: BoxDecoration(
            color: r.zeminYukseltilmis,
            borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
          ),
          child: Column(
            children: [
              for (final (i, row) in rows.indexed) ...[
                if (i > 0) Divider(height: 1, color: r.cizgi),
                row,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const new({
    required this.tone,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final _Tone tone;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final (bg, fg) = switch (tone) {
      _Tone.uyari => (r.uyariZemin, r.uyari),
      _Tone.hata => (r.hataZemin, r.hata),
      _Tone.basari => (r.basariZemin, r.basari),
    };
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
      child: Padding(
        padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
        child: Row(
          spacing: OmvilaBosluk.bosluk3,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(OmvilaKose.koseMd),
              ),
              child: Icon(icon, size: 20, color: fg),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                  ),
                  Text(
                    subtitle,
                    style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                  ),
                ],
              ),
            ),
            Icon(LucideIcons.chevronRight, size: 20, color: r.metinIkincil),
          ],
        ),
      ),
    );
  }
}
