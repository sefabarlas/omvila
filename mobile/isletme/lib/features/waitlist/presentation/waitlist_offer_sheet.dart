import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/new_appointment/data/booking_repository.dart';
import 'package:omvila_isletme/features/waitlist/data/waitlist_repository.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Önerilen saat sayısı (BeklemeSaatOner üç seçenek gösterir).
const _maxSuggestions = 3;

/// Tercih günü yoksa bakılan gün sayısı (bugün dahil).
const _anyDaySpan = 7;

/// Bekleyen kişiye uyan saatler: tercih ettiği günler (yoksa önümüzdeki
/// günler), saat dilimleri ve personel; her günden ilk boş saat, en çok üç.
Future<List<Slot>> suggestOfferSlots(
  Future<SlotSearchResult> Function(SlotQuery query) search, {
  required WaitlistEntryView entry,
  required String today,
  required DateTime now,
}) async {
  final dates = entry.dates.isEmpty
      ? [for (var i = 0; i < _anyDaySpan; i++) addDays(today, i)]
      : ([
          for (final d in entry.dates)
            if (localDateOf(d).compareTo(today) >= 0) localDateOf(d),
        ]..sort());
  final windows = {for (final w in entry.timeWindows) w.value};
  final found = <Slot>[];
  for (final date in dates) {
    final result = await search(
      SlotQuery(
        branchId: entry.branchId,
        date: date,
        serviceIds: entry.serviceIds,
        staffId: entry.acceptOtherStaff ? null : entry.preferredStaffId,
      ),
    );
    final slot = result.slots
        .where(
          (s) =>
              s.startUtc.isAfter(now) &&
              (windows.isEmpty || windows.contains(s.period.value)),
        )
        .firstOrNull;
    if (slot != null) {
      found.add(slot);
      if (found.length == _maxSuggestions) {
        break;
      }
    }
  }

  return found;
}

/// "Saat öner" (BeklemeSaatOner, Dilim 10): uyan saatlerden biri seçilir,
/// teklif müşteriye gider (If-Match). Saat dolduysa 409 slot_taken →
/// öneriler yenilenir. Değişiklik olursa true döner.
class WaitlistOfferSheet extends ConsumerStatefulWidget {
  /// Alt sayfa.
  const new({
    required this.entry,
    required this.timeZone,
    required this.holdMinutes,
    required this.now,
    this.slots,
    super.key,
  });

  /// Hazır öneriler (golden); verilmezse aranır.
  final List<Slot>? slots;

  /// Bekleyen kayıt.
  final WaitlistEntryView entry;

  /// Şubenin saat dilimi.
  final String timeZone;

  /// Teklif süresi (dakika).
  final int holdMinutes;

  /// Sunucunun "şimdi"si.
  final DateTime now;

  @override
  ConsumerState<WaitlistOfferSheet> createState() => _WaitlistOfferSheetState();
}

class _WaitlistOfferSheetState extends ConsumerState<WaitlistOfferSheet> {
  late Future<List<Slot>> _slots = widget.slots == null
      ? _load()
      : Future.syncValue(widget.slots!);
  late Slot? _selected = widget.slots?.firstOrNull;
  bool _busy = false;

  WaitlistEntryView get _e => widget.entry;

  Future<List<Slot>> _load() => suggestOfferSlots(
    (q) => searchSlots(ref.read(apiProvider), q),
    entry: _e,
    today: toBranchDate(widget.now, widget.timeZone),
    now: widget.now,
  );

  Future<void> _send() async {
    final slot = _selected;
    if (slot == null) {
      return;
    }

    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(waitlistActionsProvider)
          .offer(
            _e,
            startUtc: slot.startUtc,
            staffId: slot.items.first.staffId,
          );
      messenger.showSnackBar(
        const SnackBar(content: Text('Teklif gönderildi.')),
      );
      navigator.pop(true);
    } on ApiProblem catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e.code))));
      if (e.code == 'slot_taken') {
        setState(() {
          _selected = null;
          _slots = _load();
        });
      } else if (e.status == 412 || e.code == 'invalid_state_transition') {
        navigator.pop(true);
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  String _label(Slot s) {
    final day = toBranchDate(s.startUtc, widget.timeZone);
    return '${formatDate(day, DateStyle.weekdayDayMonth)} · '
        '${formatTime(s.startUtc, widget.timeZone)}';
  }

  String _detail(Slot s) {
    final minutes = s.items.last.endUtc.difference(s.items.first.startUtc);
    return [
      staffFirstName(s.items.first.staffName),
      formatDuration(minutes.inMinutes),
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final e = _e;
    final pref = preferenceLabel([
      for (final d in e.dates) localDateOf(d),
    ], e.timeWindows);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Saat öner', style: OmvilaYazi.baslik2.copyWith(color: r.metin)),
        const SizedBox(height: OmvilaBosluk.bosluk1),
        Text(
          '${e.customer.fullName} · ${e.serviceNames.join(', ')} · $pref',
          style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        FutureBuilder<List<Slot>>(
          future: _slots,
          builder: (context, snap) {
            final slots = snap.data;
            if (snap.hasError) {
              return Text(
                errorMessage(
                  snap.error is ApiProblem
                      ? (snap.error! as ApiProblem).code
                      : null,
                ),
                style: OmvilaYazi.ikincil.copyWith(color: r.hata),
              );
            }

            if (slots == null) {
              return const Loading();
            }

            if (slots.isEmpty) {
              return Text(
                'Tercihlerine uyan boş saat yok. Takvimde saat açıldığında '
                'yeniden deneyin.',
                style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
              );
            }

            return RadioGroup<Slot>(
              groupValue: _selected,
              onChanged: (s) => setState(() => _selected = s),
              child: Column(
                children: [
                  for (final (i, s) in slots.indexed) ...[
                    if (i > 0) Divider(height: 1, color: r.cizgi),
                    RadioListTile<Slot>(
                      value: s,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        _label(s),
                        style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                      ),
                      subtitle: Text(
                        _detail(s),
                        style: OmvilaYazi.ikincil.copyWith(
                          color: r.metinIkincil,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        Text(
          'Teklif ${e.customer.fullName} için SMS ile gider. '
          '${widget.holdMinutes} dakika içinde onaylarsa randevu oluşur; '
          'onaylamazsa teklif düşer.',
          style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        OmvilaButon(
          etiket: 'Teklifi gönder',
          ikon: LucideIcons.send,
          boyut: OmvilaButonBoyutu.lg,
          tamGenislik: true,
          yukleniyor: _busy,
          yukleniyorEtiketi: 'Gönderiliyor…',
          onPressed: _busy || _selected == null ? null : _send,
        ),
      ],
    );
  }
}
