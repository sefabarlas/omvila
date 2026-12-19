import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/setup/data/staff_form.dart';
import 'package:omvila_isletme/features/setup/data/staff_repository.dart';
import 'package:omvila_isletme/features/shell/presentation/tabs.dart';
import 'package:omvila_isletme/features/today/data/onboarding_repository.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// "Renk uzmanı · Şube yöneticisi"; unvan yoksa yalnız rol.
String staffSubtitle(StaffSummary s) {
  final title = s.title?.trim() ?? '';
  return [
    if (title.isNotEmpty) title,
    staffRoleLabel(s.role?.value),
  ].join(' · ');
}

/// "Bu hafta 31 randevu · doluluk %72"; okunamayan değer yazılmaz.
String? staffStatsLine(StaffStats? stats) {
  final week = stats?.weekAppointments;
  final occupancy = stats?.occupancyPercent;
  final parts = [
    if (week != null) 'Bu hafta $week randevu',
    if (occupancy != null) 'doluluk %$occupancy',
  ];
  if (parts.isEmpty) {
    return null;
  }

  final line = parts.join(' · ');
  return line[0].toUpperCase() + line.substring(1);
}

/// Personel (Personel, PersonelBos, Dilim 10): seçili şubenin ekibi; yalnız
/// sahip varsa ekip daveti ve "Tek başıma çalışıyorum".
class StaffScreen extends ConsumerWidget {
  /// Personel.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(staffListProvider);
    final data = async.value;
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(staffListProvider.future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              OmvilaBosluk.bosluk4,
              OmvilaBosluk.bosluk2,
              OmvilaBosluk.bosluk4,
              OmvilaBosluk.bosluk8,
            ),
            children: [
              const ScreenTitle(title: 'Personel', showBack: true),
              if (data != null) ...[
                _header(context, data),
                const SizedBox(height: OmvilaBosluk.bosluk4),
                if (data.staff.length <= 1)
                  _TeamEmpty(people: data.staff)
                else
                  for (final s in data.staff) ...[
                    _StaffCard(staff: s, stats: data.stats[s.id]),
                    const SizedBox(height: OmvilaBosluk.bosluk2),
                  ],
              ] else if (async.hasError)
                LoadError(
                  title: 'Personel yüklenemedi',
                  error: async.error,
                  icon: LucideIcons.users,
                  onRetry: () => ref.invalidate(staffListProvider),
                )
              else
                const Loading(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, StaffListData data) {
    final r = context.omvilaRenkler;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: OmvilaBosluk.bosluk3,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: OmvilaBosluk.bosluk1),
            child: Text(
              '${data.staff.length} kişi · ${data.branchName}',
              style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
            ),
          ),
        ),
        FilledButton.icon(
          onPressed: () => context.push(Routes.staffNew),
          style: FilledButton.styleFrom(
            backgroundColor: r.metin,
            foregroundColor: r.zemin,
            minimumSize: const Size(0, 44),
          ),
          icon: const Icon(LucideIcons.plus, size: 20),
          label: const Text('Personel'),
        ),
      ],
    );
  }
}

class _PersonRow extends StatelessWidget {
  const new({required this.name, required this.subtitle});

  final String name;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return Row(
      spacing: OmvilaBosluk.bosluk3,
      children: [
        InitialsAvatar(name: name),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin)),
              Text(
                subtitle,
                style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StaffCard extends StatelessWidget {
  const new({required this.staff, required this.stats});

  final StaffSummary staff;
  final StaffStats? stats;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final line = staffStatsLine(stats);
    return SurfaceCard(
      onTap: () => context.push(Routes.staffDetail(staff.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: OmvilaBosluk.bosluk2 + 2,
        children: [
          Row(
            children: [
              Expanded(
                child: _PersonRow(
                  name: staff.fullName,
                  subtitle: staffSubtitle(staff),
                ),
              ),
              Icon(LucideIcons.chevronRight, size: 20, color: r.metinIkincil),
            ],
          ),
          Row(
            spacing: OmvilaBosluk.bosluk2,
            children: [
              Expanded(
                child: line == null
                    ? const SizedBox.shrink()
                    : Text(
                        line,
                        style: OmvilaYazi.aciklama.copyWith(
                          color: r.metinIkincil,
                        ),
                      ),
              ),
              if (staff.isBookableOnline)
                const TagPill('Online açık', tone: TagTone.basari)
              else
                const TagPill('Online kapalı', tone: TagTone.notr),
            ],
          ),
        ],
      ),
    );
  }
}

class _TeamEmpty extends ConsumerStatefulWidget {
  const new({required this.people});

  final List<StaffSummary> people;

  @override
  ConsumerState<_TeamEmpty> createState() => _TeamEmptyState();
}

class _TeamEmptyState extends ConsumerState<_TeamEmpty> {
  bool _saving = false;

  Future<void> _solo() async {
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(staffActionsProvider).confirmSolo();
      messenger.showSnackBar(
        const SnackBar(content: Text('Kurulumda ekip adımı tamamlandı')),
      );
    } on ApiProblem catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e.code))));
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final checklist = ref.watch(onboardingProvider).value;
    final staffStepOpen =
        checklist?.steps.any(
          (s) => s.key == OnboardingChecklistStepsInnerKeyEnum.staff && !s.done,
        ) ??
        false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final p in widget.people)
          SurfaceCard(
            child: _PersonRow(
              name: p.fullName,
              subtitle: staffRoleLabel(p.role?.value),
            ),
          ),
        const SizedBox(height: OmvilaBosluk.bosluk8),
        const OmvilaBosDurum(
          ikon: LucideIcons.users,
          baslik: 'Ekibinizi ekleyin',
          aciklama:
              "Her personel OMVILA İşletme'ye kendi telefonuyla girer ve "
              'yalnız kendi randevularını görür.',
        ),
        const SizedBox(height: OmvilaBosluk.bosluk2),
        OmvilaButon(
          etiket: 'Personel ekle',
          ikon: LucideIcons.userPlus,
          tamGenislik: true,
          onPressed: () => context.push(Routes.staffNew),
        ),
        if (staffStepOpen) ...[
          const SizedBox(height: OmvilaBosluk.bosluk2),
          OmvilaButon(
            etiket: 'Tek başıma çalışıyorum',
            tur: OmvilaButonTuru.ikincil,
            tamGenislik: true,
            yukleniyor: _saving,
            onPressed: _saving ? null : _solo,
          ),
        ],
      ],
    );
  }
}
