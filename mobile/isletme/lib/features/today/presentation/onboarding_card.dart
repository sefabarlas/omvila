import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/auth/data/industries.dart';
import 'package:omvila_isletme/features/branches/data/branch_selection.dart';
import 'package:omvila_isletme/features/calendar/presentation/calendar_screen.dart';
import 'package:omvila_isletme/features/shell/presentation/tabs.dart';
import 'package:omvila_isletme/features/today/data/onboarding_repository.dart';
import 'package:omvila_isletme/features/today/data/today_repository.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';
import 'package:share_plus/share_plus.dart';

/// Bugün'ün kurulum hâli (MainKurulum, Dilim 10 KK2): "Hoş geldiniz",
/// "İlk randevunuza 4 adım" ve adımlar. Adım ekranları Menü › Kurulum'da
/// (Dilim 10 Parça 1'in sonraki işleri); bağlantı paylaşımı burada yapılır.
class OnboardingView extends ConsumerWidget {
  /// Kurulum.
  const new({
    required this.session,
    required this.checklist,
    required this.bottomPadding,
    super.key,
  });

  /// Oturum (marka adı, şube, deneme).
  final ManageSession session;

  /// `manageGetOnboarding`.
  final OnboardingChecklist checklist;

  /// Sekme çubuğunun altında kalan boşluk.
  final double bottomPadding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = context.omvilaRenkler;
    final today = branchToday(ref.watch(clockProvider), defaultTimeZone);
    final trialEnd = session.subscription.trialEndsOn;
    final trialDays =
        session.subscription.status == SubscriptionBannerStatusEnum.trialing &&
            trialEnd != null
        ? daysBetween(today, localDateOf(trialEnd))
        : null;
    final branch = ref.watch(currentBranchProvider)?.name;
    final industry = ref.watch(brandIndustryProvider).value;
    final bookingUrl = ref.watch(bookingUrlProvider).value;
    final actions = ref.read(onboardingActionsProvider);

    final steps = [
      for (final (index, step) in checklist.steps.indexed)
        _StepRow(
          number: index + 1,
          done: step.done,
          view: _stepView(
            step.key,
            branch: branch,
            industry: industry,
            bookingUrl: bookingUrl,
            onWorkingHours: () => context.push(Routes.workingHours),
            onServices: () => context.push(Routes.services),
            onStaff: () => context.push(Routes.staff),
            onShare: bookingUrl == null
                ? null
                : () async {
                    await SharePlus.instance.share(
                      ShareParams(uri: Uri.parse(bookingUrl)),
                    );
                    await actions.bookingLinkShared();
                  },
          ),
        ),
    ];

    return ListView(
      padding: EdgeInsets.fromLTRB(
        OmvilaBosluk.bosluk4,
        OmvilaBosluk.bosluk6,
        OmvilaBosluk.bosluk4,
        bottomPadding,
      ),
      children: [
        Text(
          [
            session.brand.name,
            if (trialDays != null && trialDays >= 0) 'deneme $trialDays gün',
          ].join(' · '),
          style: OmvilaYazi.ikincil.copyWith(
            color: r.metinIkincil,
            fontWeight: FontWeight.w600,
          ),
        ),
        Semantics(
          header: true,
          child: Text(
            'Hoş geldiniz',
            style: OmvilaYazi.buyukBaslik.copyWith(color: r.metin),
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        _ProgressCard(checklist: checklist),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (i, row) in steps.indexed) ...[
                if (i > 0) Divider(height: 1, color: r.cizgi),
                row,
              ],
            ],
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: OmvilaBosluk.bosluk1),
          child: Text(
            "Kapora almak isterseniz IBAN'ınızı Menü › Kapora ve IBAN'dan "
            'eklersiniz.',
            style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        Center(
          child: TextButton(
            onPressed: () => actions.dismiss(session.brand.id),
            child: const Text('Sonra yaparım'),
          ),
        ),
      ],
    );
  }
}

/// Adımın başlığı, alt satırı ve eylemi.
typedef _StepView = ({String title, String detail, VoidCallback? onTap});

_StepView _stepView(
  OnboardingChecklistStepsInnerKeyEnum key, {
  required String? branch,
  required IndustryCode? industry,
  required String? bookingUrl,
  required VoidCallback? onShare,
  required VoidCallback onWorkingHours,
  required VoidCallback onServices,
  required VoidCallback onStaff,
}) => switch (key) {
  OnboardingChecklistStepsInnerKeyEnum.businessCreated => (
    title: 'İşletmenizi oluşturun',
    detail: 'Ad ve tür',
    onTap: null,
  ),
  OnboardingChecklistStepsInnerKeyEnum.workingHours => (
    title: 'Çalışma saatlerinizi girin',
    detail: [?branch, '2 dk'].join(' · '),
    onTap: onWorkingHours,
  ),
  OnboardingChecklistStepsInnerKeyEnum.services => (
    title: 'Hizmetlerinizi ekleyin',
    detail: industry == null || industryLabels[industry] == null
        ? 'Türünüz için hazır liste önerdik · 5 dk'
        : '${industryLabels[industry]} için hazır liste önerdik · 5 dk',
    onTap: onServices,
  ),
  OnboardingChecklistStepsInnerKeyEnum.staff => (
    title: 'Ekibinizi ekleyin',
    detail: 'Her personel kendi telefonuyla girer',
    onTap: onStaff,
  ),
  OnboardingChecklistStepsInnerKeyEnum.shareBookingLink ||
  OnboardingChecklistStepsInnerKeyEnum.unknownDefaultOpenApi => (
    title: 'Rezervasyon bağlantınızı paylaşın',
    detail: bookingUrl?.replaceFirst(RegExp('^https?://'), '') ?? '',
    onTap: onShare,
  ),
};

/// Petrol kart: "İLK RANDEVUNUZA 4 ADIM", "1 / 5" ve ilerleme çubuğu.
class _ProgressCard extends StatelessWidget {
  const new({required this.checklist});

  final OnboardingChecklist checklist;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final total = checklist.totalCount;
    final done = checklist.completedCount;
    return Container(
      padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
      decoration: BoxDecoration(
        color: r.blokMarka,
        borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: OmvilaBosluk.bosluk3,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  // İşletmenin oluşturulması da bir adım sayılır.
                  'İLK RANDEVUNUZA ${total - 1} ADIM',
                  style: OmvilaYazi.etiketKucuk.copyWith(
                    color: r.metinTers.withValues(alpha: 0.85),
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              Text(
                '$done / $total',
                semanticsLabel: '$total adımdan $done tamamlandı',
                style: OmvilaYazi.etiketKucuk.copyWith(color: r.metinTers),
              ),
            ],
          ),
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(OmvilaKose.koseTam),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : done / total,
                minHeight: 8,
                color: r.blokMarkaHap,
                backgroundColor: r.metinTers.withValues(alpha: 0.25),
              ),
            ),
          ),
          Text(
            'Müşterileriniz yalnız açık olduğunuz saatlerde randevu alabilir. '
            'Saatleri ve hizmetleri girdiğiniz anda rezervasyon sayfanız '
            'yayına hazır olur.',
            style: OmvilaYazi.ikincil.copyWith(
              color: r.metinTers.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}

/// Adım satırı: numara (bittiyse tik), başlık, alt satır, ok.
class _StepRow extends StatelessWidget {
  const new({required this.number, required this.done, required this.view});

  final int number;
  final bool done;
  final _StepView view;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final onTap = done ? null : view.onTap;
    return Semantics(
      button: onTap != null,
      label: done ? '${view.title}, tamamlandı' : null,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: OmvilaBosluk.bosluk4,
            vertical: OmvilaBosluk.bosluk3,
          ),
          child: Row(
            spacing: OmvilaBosluk.bosluk3,
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? r.zeminMarkaYumusak : r.zeminMarka,
                  ),
                  child: done
                      ? Icon(LucideIcons.check, size: 18, color: r.metinMarka)
                      : Text(
                          '$number',
                          style: OmvilaYazi.govdeGuclu.copyWith(
                            color: r.metinTers,
                          ),
                        ),
                ),
              ),
              Expanded(
                child: ExcludeSemantics(
                  excluding: done,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        view.title,
                        style: OmvilaYazi.govdeGuclu.copyWith(
                          color: done ? r.metinIkincil : r.metin,
                          decoration: done ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      if (view.detail.isNotEmpty)
                        Text(
                          view.detail,
                          style: OmvilaYazi.ikincil.copyWith(
                            color: r.metinIkincil,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (onTap != null)
                Icon(LucideIcons.chevronRight, size: 18, color: r.metin),
            ],
          ),
        ),
      ),
    );
  }
}
