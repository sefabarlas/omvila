import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_musteri/features/wallet/presentation/paketler_ekrani.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Paketlerim "Sadakat kartı" kartı (Paketler, C6): salon adı, N/hedef,
/// damga dizisi (sonuncusu hediye), hak yoksa "N randevu sonra Fön hediye",
/// varsa "1 hediye hakkınız var · Fön" kutusu. Salt okunur.
class SadakatKarti extends StatelessWidget {
  /// Kart; [bugun] son kullanım gününün yıl karşılaştırması için.
  const SadakatKarti({required this.kart, required this.bugun, super.key});

  /// Kart.
  final MeLoyaltyCard kart;

  /// Bugünün yerel günü.
  final String bugun;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final k = kart;
    final baslik = OmvilaYazi.govdeGuclu.copyWith(
      color: r.metin,
      fontWeight: FontWeight.w800,
    );
    return Container(
      padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
      decoration: BoxDecoration(
        color: r.zeminYukseltilmis,
        borderRadius: BorderRadius.circular(OmvilaKose.koseXl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text('Sadakat kartı', style: baslik)),
                    Text(
                      '${k.stampCount}/${k.stampTarget}',
                      semanticsLabel:
                          '${k.stampTarget} damgadan ${k.stampCount}',
                      style: baslik,
                    ),
                  ],
                ),
                Text(
                  k.brand.name,
                  style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                ),
              ],
            ),
          ),
          const SizedBox(height: OmvilaBosluk.bosluk3),
          DamgaDizisi(damga: k.stampCount, hedef: k.stampTarget),
          if (k.rewards.isEmpty) ...[
            const SizedBox(height: OmvilaBosluk.bosluk3),
            Text(
              '${k.remainingToReward} randevu sonra '
              '${k.rewardServiceName} hediye',
              style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
            ),
          ],
          for (final hak in _haklar(k.rewards)) ...[
            const SizedBox(height: OmvilaBosluk.bosluk3),
            _HakKutusu(hak: hak, bugun: bugun),
          ],
        ],
      ),
    );
  }
}

/// Aynı hizmetin hakları tek kutuda: adet ve en yakın son kullanım günü.
typedef _Hak = ({String hizmet, int adet, DateTime? sonKullanim});

List<_Hak> _haklar(List<LoyaltyRewardSummary> rewards) {
  final groups = <String, List<LoyaltyRewardSummary>>{};
  for (final reward in rewards) {
    (groups[reward.serviceName] ??= []).add(reward);
  }

  return [
    for (final MapEntry(:key, :value) in groups.entries)
      (
        hizmet: key,
        adet: value.length,
        sonKullanim: value
            .map((v) => v.expiresOn)
            .whereType<DateTime>()
            .fold<DateTime?>(
              null,
              (min, d) => min == null || d.isBefore(min) ? d : min,
            ),
      ),
  ];
}

class _HakKutusu extends StatelessWidget {
  const _HakKutusu({required this.hak, required this.bugun});

  final _Hak hak;
  final String bugun;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final son = hak.sonKullanim;
    return MergeSemantics(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(OmvilaBosluk.bosluk3),
        decoration: BoxDecoration(
          color: r.basariZemin,
          borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
        ),
        child: Row(
          children: [
            Icon(LucideIcons.gift, size: 18, color: r.basari),
            const SizedBox(width: OmvilaBosluk.bosluk3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${hak.adet} hediye hakkınız var · ${hak.hizmet}',
                    style: OmvilaYazi.ikincil.copyWith(
                      color: r.basari,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    son == null
                        ? 'Randevunuzda salonda kullanılır'
                        : 'Randevunuzda salonda kullanılır · Son kullanım '
                              '${gunAyMetni(localDateOf(son), bugun)}',
                    style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Damga dizisi: dolu damgalar onay işaretli, boşlar kesik çizgili, son
/// halka hediye. Dar ekranda halkalar küçülür, gerekirse alt satıra geçer.
class DamgaDizisi extends StatelessWidget {
  /// Dizi.
  const DamgaDizisi({required this.damga, required this.hedef, super.key});

  /// Toplanan damga.
  final int damga;

  /// Hedef (son halka hediye).
  final int hedef;

  static const _maxSize = 28.0;
  static const _minSize = 20.0;
  static const _gap = 5.0;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    if (hedef <= 0) {
      return const SizedBox.shrink();
    }

    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final fit = (constraints.maxWidth - (hedef - 1) * _gap) / hedef;
          final size = math.max(_minSize, math.min(_maxSize, fit));
          return Wrap(
            spacing: _gap,
            runSpacing: _gap,
            children: [
              for (var i = 0; i < hedef; i++)
                SizedBox.square(
                  dimension: size,
                  child: i == hedef - 1
                      ? DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: r.cizgiGuclu,
                              width: 1.5,
                            ),
                          ),
                          child: Icon(
                            LucideIcons.gift,
                            size: size * 0.5,
                            color: r.metinIkincil,
                          ),
                        )
                      : i < damga
                      ? DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: r.marka,
                          ),
                          child: Icon(
                            LucideIcons.check,
                            size: size * 0.55,
                            color: r.markaUstu,
                          ),
                        )
                      : CustomPaint(
                          painter: _KesikHalka(color: r.cizgiGuclu),
                        ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _KesikHalka extends CustomPainter {
  const _KesikHalka({required this.color});

  final Color color;

  static const _segments = 14;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(0.75);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    const sweep = 2 * math.pi / _segments;
    for (var i = 0; i < _segments; i++) {
      canvas.drawArc(rect, i * sweep, sweep * 0.55, false, paint);
    }
  }

  @override
  bool shouldRepaint(_KesikHalka oldDelegate) => oldDelegate.color != color;
}
