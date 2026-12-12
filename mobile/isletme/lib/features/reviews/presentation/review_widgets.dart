import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Beş yıldız; dolu yıldız sayısı puandır.
class Stars extends StatelessWidget {
  /// Yıldızlar.
  const new({required this.rating, super.key});

  /// 1–5.
  final int rating;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return Semantics(
      label: '5 üzerinden $rating yıldız',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var n = 1; n <= 5; n++)
            Icon(
              n <= rating ? Icons.star_rounded : Icons.star_outline_rounded,
              size: 20,
              color: r.uyari,
            ),
        ],
      ),
    );
  }
}

/// Kişi, meta satırı ve yıldızlar; altında yorum (yoksa "Yorum yazılmadı,
/// yalnızca puan.").
class ReviewSummary extends StatelessWidget {
  /// Özet.
  const new({required this.review, required this.meta, super.key});

  /// Değerlendirme.
  final ReviewView review;

  /// "Kaş ve kirpik · Zeynep · 3 gün önce".
  final String meta;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final comment = review.comment;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: OmvilaBosluk.bosluk3,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: OmvilaBosluk.bosluk3,
          children: [
            InitialsAvatar(name: review.customer.fullName, size: 36),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    review.customer.fullName,
                    style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                  ),
                  Text(
                    meta,
                    style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                  ),
                ],
              ),
            ),
            Stars(rating: review.rating),
          ],
        ),
        Text(
          comment == null || comment.isEmpty
              ? 'Yorum yazılmadı, yalnızca puan.'
              : comment,
          style: OmvilaYazi.govde.copyWith(
            color: comment == null || comment.isEmpty
                ? r.metinIkincil
                : r.metin,
          ),
        ),
      ],
    );
  }
}

/// Verilmiş yanıt: "Yanıtınız · Defne Kaya" ve metin.
class ReviewReplyBlock extends StatelessWidget {
  /// Yanıt.
  const new({required this.reply, super.key});

  /// Yanıt.
  final ReviewViewReply reply;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final by = reply.repliedByName;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: r.zeminIkincil,
        borderRadius: BorderRadius.circular(OmvilaKose.koseMd),
      ),
      child: Padding(
        padding: const EdgeInsets.all(OmvilaBosluk.bosluk3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              by == null ? 'Yanıtınız' : 'Yanıtınız · $by',
              style: OmvilaYazi.etiket.copyWith(color: r.metinIkincil),
            ),
            Text(reply.text, style: OmvilaYazi.govde.copyWith(color: r.metin)),
          ],
        ),
      ),
    );
  }
}
