import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/branches/data/branch_selection.dart';
import 'package:omvila_isletme/features/calendar/presentation/calendar_screen.dart'
    show defaultTimeZone;
import 'package:omvila_isletme/features/reviews/data/review_repository.dart';
import 'package:omvila_isletme/features/reviews/presentation/review_reply_sheet.dart';
import 'package:omvila_isletme/features/reviews/presentation/review_widgets.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Değerlendirmeler (Degerlendirmeler, Dilim 10): seçili şubenin ortalaması,
/// yanıt bekleyen sayısı, süzgeç çipleri ve kartlar. "Yanıtla" yalnız
/// `review.reply` ile. İzin: `review.view`.
class ReviewsScreen extends ConsumerStatefulWidget {
  /// Değerlendirmeler.
  const new({super.key});

  @override
  ConsumerState<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends ConsumerState<ReviewsScreen> {
  ReviewFilter _filter = ReviewFilter.awaitingReply;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authControllerProvider).value;
    final branch = ref.watch(currentBranchProvider);
    if (session == null || branch == null) {
      return const SizedBox.shrink();
    }

    final query = (branchId: branch.id, filter: _filter);
    final async = ref.watch(reviewsProvider(query));
    final page = async.value;
    final total = page?.overview.totalCount ?? 0;
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(reviewsProvider(query).future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              OmvilaBosluk.bosluk4,
              OmvilaBosluk.bosluk2,
              OmvilaBosluk.bosluk4,
              OmvilaBosluk.bosluk8,
            ),
            children: [
              ScreenTitle(
                title: 'Değerlendirmeler',
                eyebrow: [
                  branch.name,
                  if (total > 0) '${formatCount(total)} değerlendirme',
                ].join(' · '),
                showBack: true,
              ),
              const SizedBox(height: OmvilaBosluk.bosluk4),
              if (page != null)
                ..._content(
                  context,
                  page,
                  canReply: session.can('review.reply'),
                  onChanged: () => ref.invalidate(reviewsProvider),
                )
              else if (async.hasError)
                LoadError(
                  title: 'Değerlendirmeler yüklenemedi',
                  error: async.error,
                  icon: LucideIcons.star,
                  onRetry: () => ref.invalidate(reviewsProvider(query)),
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
    ReviewPage page, {
    required bool canReply,
    required VoidCallback onChanged,
  }) {
    final r = context.omvilaRenkler;
    final overview = page.overview;
    if (overview.totalCount == 0) {
      return [
        const SurfaceCard(
          padding: EdgeInsets.symmetric(vertical: OmvilaBosluk.bosluk6),
          child: OmvilaBosDurum(
            ikon: LucideIcons.star,
            baslik: 'Henüz değerlendirme yok',
            aciklama:
                'Tamamlanan randevulardan sonra müşteriye kısa bir '
                'değerlendirme mesajı gider. Gelen puanlar ve yorumlar burada '
                'görünür.',
          ),
        ),
      ];
    }

    final today = branchToday(ref.watch(clockProvider), defaultTimeZone);
    return [
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: OmvilaBosluk.bosluk3,
          children: [
            Expanded(
              child: BentoBlok(
                ton: BentoTonu.marka,
                ustEtiket: 'Ortalama',
                deger: formatRating(overview.averageRating),
                aciklama: 'son 90 gün',
              ),
            ),
            Expanded(
              child: BentoBlok(
                ton: BentoTonu.vurgu,
                ustEtiket: 'Yanıt bekleyen',
                deger: '${overview.awaitingReplyCount}',
                aciklama: 'düşük puanlılar önce',
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: OmvilaBosluk.bosluk4),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: OmvilaBosluk.bosluk2,
          children: [
            for (final f in ReviewFilter.values)
              SelectChip(
                label: f.label,
                selected: _filter == f,
                onTap: () => setState(() => _filter = f),
              ),
          ],
        ),
      ),
      const SizedBox(height: OmvilaBosluk.bosluk3),
      if (page.items.isEmpty)
        SurfaceCard(
          padding: const EdgeInsets.symmetric(vertical: OmvilaBosluk.bosluk6),
          child: OmvilaBosDurum(
            ikon: LucideIcons.messageSquare,
            ikonTonu: BosDurumIkonTonu.notr,
            baslik: _filter == ReviewFilter.awaitingReply
                ? 'Yanıt bekleyen değerlendirme yok'
                : 'Bu süzgeçte değerlendirme yok',
            aciklama: 'Yeni değerlendirmeler geldikçe burada görünür.',
          ),
        )
      else
        for (final review in page.items) ...[
          _ReviewCard(
            review: review,
            meta: reviewMeta(
              review,
              age: reviewAge(review.createdUtc, today, defaultTimeZone),
            ),
            canReply: canReply,
            onChanged: onChanged,
          ),
          const SizedBox(height: OmvilaBosluk.bosluk2),
        ],
      const SizedBox(height: OmvilaBosluk.bosluk2),
      Text(
        'Yalnızca tamamlanan randevular değerlendirilebilir; her randevu bir '
        'kez.',
        style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
      ),
    ];
  }
}

class _ReviewCard extends StatelessWidget {
  const new({
    required this.review,
    required this.meta,
    required this.canReply,
    required this.onChanged,
  });

  final ReviewView review;
  final String meta;
  final bool canReply;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final reply = review.reply;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: OmvilaBosluk.bosluk3,
        children: [
          ReviewSummary(review: review, meta: meta),
          if (reply != null)
            ReviewReplyBlock(reply: reply)
          else if (canReply)
            Align(
              alignment: Alignment.centerLeft,
              child: OmvilaButon(
                etiket: 'Yanıtla',
                ikon: LucideIcons.messageSquare,
                tur: OmvilaButonTuru.ikincil,
                onPressed: () async {
                  final sent = await showOmvilaSheet<bool>(
                    context,
                    builder: (_) => ReviewReplySheet(review: review),
                  );
                  if (sent ?? false) {
                    onChanged();
                  }
                },
              ),
            ),
        ],
      ),
    );
  }
}
