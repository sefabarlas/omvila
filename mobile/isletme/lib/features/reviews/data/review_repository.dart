import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_ui/omvila_ui.dart';

Future<T> _call<T>(Future<Response<T>> Function() request) async {
  try {
    return (await request()).data as T;
  } on DioException catch (e) {
    throw ApiProblem.fromDioException(e);
  }
}

/// Süzgeç çipi (Degerlendirmeler).
enum ReviewFilter {
  /// "Yanıt bekleyen" (düşük puanlılar önce).
  awaitingReply('AwaitingReply', 'Yanıt bekleyen'),

  /// "Tümü".
  all('All', 'Tümü'),

  /// "3 yıldız ve altı".
  lowRating('LowRating', '3 yıldız ve altı');

  new(this.value, this.label);

  /// Sorgu değeri.
  final String value;

  /// Çip metni.
  final String label;
}

/// Şube ve süzgeç.
typedef ReviewQuery = ({String branchId, ReviewFilter filter});

/// Değerlendirmeler (`review.view`): ilk sayfa ve üst kartlar.
final FutureProviderFamily<ReviewPage, ReviewQuery> reviewsProvider =
    FutureProvider.autoDispose.family<ReviewPage, ReviewQuery>(
      (ref, q) => _call(
        () => ref
            .watch(apiProvider)
            .getManageReviewsApi()
            .manageListReviews(branchId: q.branchId, filter: q.filter.value),
      ),
    );

/// "Yanıtı gönder" (`review.reply`); varsa yanıt yenisiyle değişir.
Future<ReviewView> replyReview(OmvilaApi api, String reviewId, String text) =>
    _call(
      () => api.getManageReviewsApi().manageReplyReview(
        reviewId: reviewId,
        reviewReplyRequest: ReviewReplyRequest(text: text),
      ),
    );

/// Puan: "4,8" (tek ondalık); yoksa "—".
String formatRating(num? rating) => rating == null
    ? '—'
    : ((rating * 10).round() / 10).toStringAsFixed(1).replaceAll('.', ',');

/// Yaş: "bugün", "dün", "3 gün önce", "1 hafta önce"; 4 haftadan eskiyse
/// "21 Ekim". Panelle aynı kural.
String reviewAge(DateTime createdUtc, String today, String timeZone) {
  final day = toBranchDate(createdUtc, timeZone);
  final days = daysBetween(day, today);
  if (days <= 0) {
    return 'bugün';
  }

  if (days == 1) {
    return 'dün';
  }

  if (days < 7) {
    return '$days gün önce';
  }

  return days < 28
      ? '${days ~/ 7} hafta önce'
      : formatDate(day, DateStyle.dayMonth);
}

/// "Kaş ve kirpik · Zeynep" (personelin yalnız adı); [age] verilirse sona.
String reviewMeta(ReviewView r, {String? age}) => [
  if (r.serviceNames.isNotEmpty) r.serviceNames.join(', '),
  if ((r.staffName ?? '').trim().isNotEmpty)
    r.staffName!.trim().split(' ').first,
  ?age,
].join(' · ');
