import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/features/setup/data/hours.dart';
import 'package:omvila_isletme/features/setup/data/staff_repository.dart';
import 'package:omvila_isletme/features/setup/presentation/staff_detail_screen.dart'
    show showStaffError;
import 'package:omvila_isletme/features/setup/presentation/week_hours_card.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Kişinin haftalık saatleri (PersonelSaatleri): seçili şubede; "İşletme
/// saatlerini kopyala" şubenin saatlerini forma alır.
class StaffHoursScreen extends ConsumerStatefulWidget {
  /// Saatler.
  const new({required this.staffId, super.key});

  /// Personel.
  final String staffId;

  @override
  ConsumerState<StaffHoursScreen> createState() => _StaffHoursState();
}

class _StaffHoursState extends ConsumerState<StaffHoursScreen> {
  List<DayDraft>? _drafts;
  bool _submitted = false;
  bool _saving = false;
  bool _copying = false;

  Future<void> _copy(StaffDetailData data) async {
    setState(() => _copying = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final hours = await ref
          .read(staffActionsProvider)
          .branchHours(data.branchId);
      if (mounted) {
        setState(() => _drafts = toDrafts(hours));
      }
    } on ApiProblem catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e.code))));
    } finally {
      if (mounted) {
        setState(() => _copying = false);
      }
    }
  }

  Future<void> _save(StaffDetailData data, String? latest) async {
    final drafts = _drafts!;
    setState(() => _submitted = true);
    final invalid = [
      for (var n = 0; n < 7; n++)
        weekDayError(drafts, n, latestNextDayEnd: latest),
    ].any((e) => e != null);
    if (invalid) {
      return;
    }

    setState(() => _saving = true);
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(staffActionsProvider)
          .setHours(data.staff, data.branchId, toWeeklyHours(drafts));
      router.pop();
      messenger.showSnackBar(const SnackBar(content: Text('Kaydedildi')));
    } on ApiProblem catch (e) {
      showStaffError(ref, messenger, e);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final async = ref.watch(staffDetailProvider(widget.staffId));
    final data = async.value;
    final hours = data == null ? null : staffHoursIn(data.staff, data.branchId);
    if (data != null && _drafts == null) {
      _drafts = hours == null
          ? [
              for (var d = 1; d <= 7; d++)
                DayDraft(dayOfWeek: d, open: false, intervals: const []),
            ]
          : toDrafts(hours);
    }

    final drafts = _drafts;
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
            const ScreenTitle(title: 'Çalışma saatleri', showBack: true),
            if (data != null && drafts != null) ...[
              const SizedBox(height: OmvilaBosluk.bosluk1),
              Text(
                '${data.staff.fullName} · ${data.branchName}',
                style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
              ),
              const SizedBox(height: OmvilaBosluk.bosluk3),
              Text(
                'Kişi yalnız bu saatlerde randevu alır. İşletmenin kapalı '
                'olduğu gün ve saatler yine kapalıdır.',
                style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
              ),
              const SizedBox(height: OmvilaBosluk.bosluk3),
              OmvilaButon(
                etiket: 'İşletme saatlerini kopyala',
                ikon: LucideIcons.copy,
                tur: OmvilaButonTuru.ikincil,
                tamGenislik: true,
                yukleniyor: _copying,
                onPressed: _copying ? null : () => _copy(data),
              ),
              const SizedBox(height: OmvilaBosluk.bosluk3),
              WeekHoursCard(
                drafts: drafts,
                showErrors: _submitted,
                latestNextDayEnd: hours?.latestNextDayEnd,
                onChanged: (next) => setState(() => _drafts = next),
              ),
            ] else if (async.hasError)
              LoadError(
                title: 'Saatler yüklenemedi',
                error: async.error,
                icon: LucideIcons.clock,
                onRetry: () =>
                    ref.invalidate(staffDetailProvider(widget.staffId)),
              )
            else
              const Loading(),
          ],
        ),
      ),
      bottomNavigationBar: data == null
          ? null
          : SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  OmvilaBosluk.bosluk4,
                  OmvilaBosluk.bosluk2,
                  OmvilaBosluk.bosluk4,
                  OmvilaBosluk.bosluk4,
                ),
                child: OmvilaButon(
                  etiket: 'Kaydet',
                  tamGenislik: true,
                  yukleniyor: _saving,
                  onPressed: _saving
                      ? null
                      : () => _save(data, hours?.latestNextDayEnd),
                ),
              ),
            ),
    );
  }
}
