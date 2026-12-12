import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/appointments/data/appointment_repository.dart';
import 'package:omvila_isletme/features/customers/data/customer_repository.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Sadakat kartı bloğu (MusteriKarti, C6): damga sayısı, damga daireleri,
/// kullanılabilir haklar; "Damgayı düzelt" yalnız `loyalty.adjust` ile.
/// Kural kapalıysa çağıran göstermez.
class LoyaltyCardBlock extends StatelessWidget {
  /// Blok.
  const new({
    required this.card,
    required this.program,
    required this.onAdjust,
    super.key,
  });

  /// Kart.
  final CustomerLoyaltyCard card;

  /// Kural.
  final CustomerLoyaltyCardProgram program;

  /// "Damgayı düzelt"; izin yoksa null.
  final VoidCallback? onAdjust;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final target = program.stampTarget;
    final count = card.stampCount;
    final left = card.remainingToReward;
    final rewards = card.rewards;
    final adjust = onAdjust;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: OmvilaBosluk.bosluk2,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Sadakat kartı',
                  style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                ),
              ),
              if (adjust != null)
                TextButton(
                  onPressed: adjust,
                  style: TextButton.styleFrom(
                    foregroundColor: r.metinMarka,
                    textStyle: OmvilaYazi.govdeGuclu,
                    padding: EdgeInsets.zero,
                  ),
                  child: const Text('Damgayı düzelt'),
                ),
            ],
          ),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$count/$target',
                  style: OmvilaYazi.baslik1.copyWith(color: r.metin),
                ),
                TextSpan(
                  text: left == null
                      ? '  damga'
                      : '  damga · $left randevu sonra hediye',
                ),
              ],
            ),
            style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
          ),
          Semantics(
            label: '$target damgadan $count damga',
            excludeSemantics: true,
            child: Wrap(
              spacing: OmvilaBosluk.bosluk1,
              runSpacing: OmvilaBosluk.bosluk1,
              children: [
                for (var i = 0; i < target; i++)
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < count ? r.metinMarka : null,
                      border: i < count
                          ? null
                          : Border.all(color: r.cizgiGuclu, width: 1.5),
                    ),
                    child: i < count
                        ? Icon(LucideIcons.check, size: 14, color: r.zemin)
                        : null,
                  ),
              ],
            ),
          ),
          if (rewards.isNotEmpty)
            DecoratedBox(
              decoration: BoxDecoration(
                color: r.zeminMarkaYumusak,
                borderRadius: BorderRadius.circular(OmvilaKose.koseMd),
              ),
              child: Padding(
                padding: const EdgeInsets.all(OmvilaBosluk.bosluk3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: OmvilaBosluk.bosluk3,
                  children: [
                    Icon(LucideIcons.sparkles, size: 20, color: r.metinMarka),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${rewards.length} hediye hakkı · '
                            '${rewards.first.serviceName}',
                            style: OmvilaYazi.govdeGuclu.copyWith(
                              color: r.metinMarka,
                            ),
                          ),
                          Text(
                            "Tamamla ve ödeme al'da kullanılır",
                            style: OmvilaYazi.ikincil.copyWith(
                              color: r.metinMarka,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// "Damgayı düzelt" (SadakatDuzelt): ekle veya geri al, sayı, neden. Neden
/// kayıtta görünür, müşteriye gösterilmez; bildirim gitmez.
class LoyaltyAdjustSheet extends ConsumerStatefulWidget {
  /// Alt sayfa.
  const new({
    required this.customerId,
    required this.card,
    required this.program,
    super.key,
  });

  /// Müşteri.
  final String customerId;

  /// Güncel kart.
  final CustomerLoyaltyCard card;

  /// Kural.
  final CustomerLoyaltyCardProgram program;

  @override
  ConsumerState<LoyaltyAdjustSheet> createState() => _AdjustState();
}

class _AdjustState extends ConsumerState<LoyaltyAdjustSheet> {
  final String _key = newIdempotencyKey();
  final _reason = TextEditingController();
  LoyaltyAdjustmentRequestDirectionEnum _direction =
      LoyaltyAdjustmentRequestDirectionEnum.add;
  int _count = 1;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  bool get _adding => _direction == LoyaltyAdjustmentRequestDirectionEnum.add;

  /// Ekle: 1..hedef; geri al: 1..sayaç (sunucu kuralı).
  int get _max => _adding ? widget.program.stampTarget : widget.card.stampCount;

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await adjustLoyaltyCard(
        ref.read(apiProvider),
        widget.customerId,
        LoyaltyAdjustmentRequest(
          direction: _direction,
          count: _count,
          reason: _reason.text.trim(),
        ),
        idempotencyKey: _key,
      );
      ref.invalidate(customerLoyaltyCardProvider(widget.customerId));
      messenger.showSnackBar(
        const SnackBar(content: Text('Damga düzeltildi.')),
      );
      navigator.pop(true);
    } on ApiProblem catch (e) {
      setState(() => _error = errorMessage(e.code));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final target = widget.program.stampTarget;
    final stamps = widget.card.stampCount;
    final after = _adding ? stamps + _count : stamps - _count;
    final born = after ~/ target;
    final ready = _reason.text.trim().isNotEmpty && _max > 0 && !_busy;
    Widget stepButton(IconData icon, String tooltip, VoidCallback? onTap) =>
        IconButton.filledTonal(
          tooltip: tooltip,
          onPressed: onTap,
          style: IconButton.styleFrom(
            backgroundColor: r.zeminIkincil,
            foregroundColor: r.metin,
            fixedSize: const Size(48, 48),
          ),
          icon: Icon(icon, size: 20),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Damgayı düzelt',
            style: OmvilaYazi.altSayfaBasligi.copyWith(color: r.metin),
          ),
        ),
        Text(
          'Kâğıt karttan geçen damgaları ekleyin veya yanlış düşen damgayı '
          'geri alın. Müşteriye bildirim gitmez.',
          style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        const SectionLabel('İşlem'),
        const SizedBox(height: OmvilaBosluk.bosluk2),
        OmvilaSegment<LoyaltyAdjustmentRequestDirectionEnum>(
          ogeler: const [
            OmvilaSegmentOgesi(
              LoyaltyAdjustmentRequestDirectionEnum.add,
              'Damga ekle',
            ),
            OmvilaSegmentOgesi(
              LoyaltyAdjustmentRequestDirectionEnum.remove,
              'Damga geri al',
            ),
          ],
          secili: _direction,
          onSecildi: (v) => setState(() {
            _direction = v;
            _count = _count.clamp(1, _max < 1 ? 1 : _max);
          }),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        const SectionLabel('Damga sayısı'),
        const SizedBox(height: OmvilaBosluk.bosluk2),
        Row(
          spacing: OmvilaBosluk.bosluk4,
          children: [
            stepButton(
              LucideIcons.minus,
              'Azalt',
              _count > 1 ? () => setState(() => _count--) : null,
            ),
            Text('$_count', style: OmvilaYazi.baslik2.copyWith(color: r.metin)),
            stepButton(
              LucideIcons.plus,
              'Artır',
              _count < _max ? () => setState(() => _count++) : null,
            ),
          ],
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        LabeledField(
          label: 'Neden',
          child: TextField(
            controller: _reason,
            maxLength: 200,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              counterText: '',
              hintText: 'Kâğıt karttaki damgalar',
              helperText: 'Kayıtta görünür; müşteriye gösterilmez.',
              errorText: _error,
            ),
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        SurfaceCard(
          color: r.zeminIkincil,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Düzeltmeden sonra',
                  style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
                ),
              ),
              Text(
                born > 0 && _adding
                    ? '${after % target}/$target damga · $born hediye hakkı'
                    : '$after/$target damga',
                style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
              ),
            ],
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        OmvilaButon(
          etiket: 'Düzeltmeyi kaydet',
          tamGenislik: true,
          boyut: OmvilaButonBoyutu.lg,
          yukleniyor: _busy,
          onPressed: ready ? _submit : null,
        ),
      ],
    );
  }
}
