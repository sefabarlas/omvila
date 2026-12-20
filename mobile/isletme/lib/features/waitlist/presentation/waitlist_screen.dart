import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/branches/data/branch_selection.dart';
import 'package:omvila_isletme/features/hints/presentation/hint_card.dart';
import 'package:omvila_isletme/features/waitlist/data/waitlist_repository.dart';
import 'package:omvila_isletme/features/waitlist/presentation/waitlist_add_sheet.dart';
import 'package:omvila_isletme/features/waitlist/presentation/waitlist_offer_sheet.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Bekleme listesi (Bekleme, BeklemeBos, Dilim 10): seçili şubenin
/// bekleyenleri, öncelik sırasıyla. Bekleyen teklifi olan satırda "Teklifi
/// geri al", diğerlerinde "Saat öner". İzin: `waitlist.manage`.
class WaitlistScreen extends ConsumerWidget {
  /// Bekleme listesi.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authControllerProvider).value;
    final branch = ref.watch(currentBranchProvider);
    if (session == null || branch == null) {
      return const SizedBox.shrink();
    }

    final async = ref.watch(waitlistProvider(branch.id));
    final data = async.value;
    final waiting = data?.overview.waitingCount ?? 0;

    Future<void> add() async {
      final added = await showOmvilaSheet<bool>(
        context,
        builder: (_) => WaitlistAddSheet(branchId: branch.id),
      );
      if (added ?? false) {
        ref.invalidate(waitlistProvider(branch.id));
      }
    }

    final r = context.omvilaRenkler;
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(waitlistProvider(branch.id).future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              OmvilaBosluk.bosluk4,
              OmvilaBosluk.bosluk2,
              OmvilaBosluk.bosluk4,
              OmvilaBosluk.bosluk8,
            ),
            children: [
              ScreenTitle(
                title: 'Bekleme listesi',
                eyebrow: [
                  branch.name,
                  if (waiting > 0) '$waiting kişi bekliyor',
                ].join(' · '),
                showBack: true,
                trailing: IconButton.filled(
                  tooltip: 'Listeye ekle',
                  onPressed: add,
                  style: IconButton.styleFrom(
                    backgroundColor: r.metin,
                    foregroundColor: r.zemin,
                    fixedSize: const Size(44, 44),
                  ),
                  icon: const Icon(LucideIcons.plus, size: 20),
                ),
              ),
              // Boş hâlde (BeklemeBos) boş durum anlatır; ipucu yok.
              if (data != null && data.items.isNotEmpty)
                const HintCard(
                  hint: HintKey.waitlist,
                  title: 'Dolu günler için müşteriyi listeye ekleyin.',
                  body:
                      'Saat boşalınca bekleyene teklif gider. Saat öner ile '
                      'kendiniz de önerebilirsiniz.',
                  padding: EdgeInsets.only(top: OmvilaBosluk.bosluk3),
                ),
              const SizedBox(height: OmvilaBosluk.bosluk4),
              if (data != null)
                ..._content(context, data, add)
              else if (async.hasError)
                LoadError(
                  title: 'Bekleme listesi yüklenemedi',
                  error: async.error,
                  icon: LucideIcons.hourglass,
                  onRetry: () => ref.invalidate(waitlistProvider(branch.id)),
                )
              else
                const Loading(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    WaitlistList data,
    VoidCallback add,
  ) {
    if (data.items.isEmpty) {
      return [
        SurfaceCard(
          padding: const EdgeInsets.symmetric(vertical: OmvilaBosluk.bosluk6),
          child: OmvilaBosDurum(
            ikon: LucideIcons.hourglass,
            baslik: 'Bekleyen yok',
            aciklama:
                'Dolu güne randevu isteyen müşteriyi listeye ekleyin; saat '
                'boşalınca sırayla teklif gider.',
            eylemEtiketi: 'Listeye ekle',
            eylemIkonu: LucideIcons.plus,
            eylemTuru: OmvilaButonTuru.birincil,
            onEylem: add,
          ),
        ),
      ];
    }

    final r = context.omvilaRenkler;
    final today = toBranchDate(data.generatedUtc, data.timeZone);
    final overview = data.overview;
    final oldest = overview.oldestJoinedUtc;
    final offered = data.items.where((e) => e.pendingOffer != null).firstOrNull;
    return [
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: OmvilaBosluk.bosluk3,
          children: [
            Expanded(
              child: BentoBlok(
                ton: BentoTonu.kum,
                ustEtiket: 'Bekleyen',
                deger: '${overview.waitingCount}',
                aciklama: oldest == null
                    ? null
                    : oldestLabel(toBranchDate(oldest, data.timeZone), today),
              ),
            ),
            Expanded(
              child: BentoBlok(
                ton: BentoTonu.marka,
                ustEtiket: 'Bu ay yerleşen',
                deger: '${overview.convertedThisMonth}',
                aciklama: 'boşalan saatlerden',
              ),
            ),
          ],
        ),
      ),
      if (offered != null) ...[
        const SizedBox(height: OmvilaBosluk.bosluk3),
        _OfferNote(entry: offered, list: data),
      ],
      const SizedBox(height: OmvilaBosluk.bosluk3),
      for (final e in data.items) ...[
        _EntryCard(entry: e, list: data, today: today),
        const SizedBox(height: OmvilaBosluk.bosluk2),
      ],
      Text(
        'Bir randevu iptal edildiğinde uygun bekleyenlere sırayla teklif '
        'gider; teklif ${overview.offerHoldMinutes} dakika sonra sıradakine '
        'geçer.',
        style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
      ),
    ];
  }
}

/// "Perşembe 11:00 · Nur Ateş için teklif gönderildi, 11 dakika içinde
/// yanıt bekleniyor." Kalan süre sunucunun "şimdi"sine göre.
class _OfferNote extends StatelessWidget {
  const new({required this.entry, required this.list});

  final WaitlistEntryView entry;
  final WaitlistList list;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final offer = entry.pendingOffer!;
    final tz = list.timeZone;
    final minutes =
        (offer.holdExpiresUtc.difference(list.generatedUtc).inSeconds / 60)
            .ceil()
            .clamp(0, 1 << 20);
    final when =
        '${formatDate(toBranchDate(offer.startUtc, tz), DateStyle.weekday)} '
        '${formatTime(offer.startUtc, tz)}';
    return DecoratedBox(
      decoration: BoxDecoration(
        color: r.basariZemin,
        borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
      ),
      child: Padding(
        padding: const EdgeInsets.all(OmvilaBosluk.bosluk3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: OmvilaBosluk.bosluk2,
          children: [
            Icon(LucideIcons.circleCheck, size: 18, color: r.basari),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: when,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(
                      text:
                          ' · ${entry.customer.fullName} için teklif '
                          'gönderildi, $minutes dakika içinde yanıt '
                          'bekleniyor.',
                    ),
                  ],
                ),
                style: OmvilaYazi.ikincil.copyWith(color: r.metin),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntryCard extends ConsumerStatefulWidget {
  const new({required this.entry, required this.list, required this.today});

  final WaitlistEntryView entry;
  final WaitlistList list;
  final String today;

  @override
  ConsumerState<_EntryCard> createState() => _EntryCardState();
}

class _EntryCardState extends ConsumerState<_EntryCard> {
  bool _busy = false;

  WaitlistEntryView get _e => widget.entry;

  void _refresh() => ref.invalidate(waitlistProvider(widget.list.branchId));

  Future<void> _withdraw() async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(waitlistActionsProvider).withdraw(_e);
      messenger.showSnackBar(
        const SnackBar(content: Text('Teklif geri alındı.')),
      );
    } on ApiProblem catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e.code))));
    } finally {
      _refresh();
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _offer() async {
    final changed = await showOmvilaSheet<bool>(
      context,
      builder: (_) => WaitlistOfferSheet(
        entry: _e,
        timeZone: widget.list.timeZone,
        holdMinutes: widget.list.overview.offerHoldMinutes,
        now: widget.list.generatedUtc,
      ),
    );
    if (changed ?? false) {
      _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final e = _e;
    final offered = e.pendingOffer != null;
    final joined = toBranchDate(e.joinedUtc, widget.list.timeZone);
    final dates = [for (final d in e.dates) localDateOf(d)];
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: OmvilaBosluk.bosluk3,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: OmvilaBosluk.bosluk3,
            children: [
              InitialsAvatar(name: e.customer.fullName),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.customer.fullName,
                      style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                    ),
                    Text(
                      '${e.serviceNames.join(', ')} · '
                      '${staffFirstName(e.preferredStaffName)}',
                      style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                    ),
                  ],
                ),
              ),
              if (offered)
                const TagPill('Teklif gönderildi', tone: TagTone.bilgi)
              else
                const TagPill('Bekliyor', tone: TagTone.notr),
            ],
          ),
          Row(
            spacing: OmvilaBosluk.bosluk2,
            children: [
              Expanded(
                child: Text(
                  '${preferenceLabel(dates, e.timeWindows)}\n'
                  '${waitingSinceLabel(joined, widget.today)}',
                  style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                ),
              ),
              if (offered)
                OmvilaButon(
                  etiket: 'Teklifi geri al',
                  tur: OmvilaButonTuru.ikincil,
                  boyut: OmvilaButonBoyutu.sm,
                  yukleniyor: _busy,
                  yukleniyorEtiketi: 'Geri alınıyor…',
                  onPressed: _busy ? null : _withdraw,
                )
              else
                OmvilaButon(
                  etiket: 'Saat öner',
                  boyut: OmvilaButonBoyutu.sm,
                  onPressed: _offer,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
