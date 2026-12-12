import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/customers/data/rebook_repository.dart';
import 'package:omvila_isletme/features/shell/presentation/tabs.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Müşteriler › Tekrar zamanı (MusterilerTekrar, MusterilerTekrarBos,
/// Dilim 10): olağan aralığını geçmiş, yaklaşan randevusu olmayan
/// müşteriler. "Ara" telefonu açar; "Arandı" müşteriyi bir süre listeden
/// düşürür. OMVILA mesaj göndermez. Yalnız `customer.phone.view` ile.
class RebookList extends ConsumerWidget {
  /// Liste.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(rebookDueProvider);
    final rows = async.value;
    if (rows == null) {
      return async.hasError
          ? LoadError(
              title: 'Liste yüklenemedi',
              error: async.error,
              icon: LucideIcons.phone,
              onRetry: () => ref.invalidate(rebookDueProvider),
            )
          : const Loading();
    }

    if (rows.isEmpty) {
      return const SurfaceCard(
        padding: EdgeInsets.symmetric(vertical: OmvilaBosluk.bosluk6),
        child: OmvilaBosDurum(
          ikon: LucideIcons.phone,
          baslik: 'Aranacak müşteri yok',
          aciklama:
              'Olağan aralığını geçen müşteri olunca burada görünür. Olağan '
              'aralık en az üç ziyaretten hesaplanır.',
        ),
      );
    }

    final r = context.omvilaRenkler;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: OmvilaBosluk.bosluk2,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: r.zeminIkincil,
            borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
          ),
          child: Padding(
            padding: const EdgeInsets.all(OmvilaBosluk.bosluk3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: OmvilaBosluk.bosluk2,
              children: [
                Icon(LucideIcons.phone, size: 18, color: r.metinIkincil),
                Expanded(
                  child: Text(
                    'Olağan aralığını geçen, yaklaşan randevusu olmayan '
                    'müşteriler. Arayıp randevu verin; OMVILA mesaj '
                    'göndermez. Aradığınızı işaretleyin, 14 gün listede '
                    'görünmez.',
                    style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                  ),
                ),
              ],
            ),
          ),
        ),
        for (final c in rows) _RebookCard(customer: c),
      ],
    );
  }
}

class _RebookCard extends ConsumerStatefulWidget {
  const new({required this.customer});

  final RebookDueCustomer customer;

  @override
  ConsumerState<_RebookCard> createState() => _RebookCardState();
}

class _RebookCardState extends ConsumerState<_RebookCard> {
  bool _busy = false;

  RebookDueCustomer get _c => widget.customer;

  Future<void> _call() async {
    final opened = await ref
        .read(externalLauncherProvider)
        .open(Uri(scheme: 'tel', path: _c.phone));
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bu cihazda arama açılamadı.')),
      );
    }
  }

  Future<void> _called() async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await markCustomerCalled(ref.read(apiProvider), _c.id);
      messenger.showSnackBar(
        SnackBar(content: Text('${_c.fullName} arandı olarak işaretlendi.')),
      );
      ref.invalidate(rebookDueProvider);
    } on ApiProblem catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e.code))));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return SurfaceCard(
      onTap: () => context.push(Routes.customer(_c.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: OmvilaBosluk.bosluk3,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: OmvilaBosluk.bosluk3,
            children: [
              InitialsAvatar(name: _c.fullName),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _c.fullName,
                      style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                    ),
                    Text(
                      lastVisitLine(_c),
                      style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                    ),
                  ],
                ),
              ),
              TagPill(overdueLabel(_c.overdueDays), tone: TagTone.uyari),
            ],
          ),
          Row(
            spacing: OmvilaBosluk.bosluk2,
            children: [
              Expanded(
                child: Text(
                  usualIntervalLabel(_c.usualIntervalDays),
                  style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                ),
              ),
              OmvilaButon(
                etiket: 'Arandı',
                ikon: LucideIcons.check,
                tur: OmvilaButonTuru.ikincil,
                boyut: OmvilaButonBoyutu.sm,
                yukleniyor: _busy,
                yukleniyorEtiketi: 'İşaretleniyor…',
                onPressed: _busy ? null : _called,
              ),
              OmvilaButon(
                etiket: 'Ara',
                ikon: LucideIcons.phone,
                boyut: OmvilaButonBoyutu.sm,
                onPressed: _call,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
