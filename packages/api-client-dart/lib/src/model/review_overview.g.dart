// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review_overview.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ReviewOverviewCWProxy {
  ReviewOverview averageRating(num? averageRating);

  ReviewOverview ratingCount(int ratingCount);

  ReviewOverview totalCount(int totalCount);

  ReviewOverview awaitingReplyCount(int awaitingReplyCount);

  ReviewOverview thisMonthCount(int thisMonthCount);

  ReviewOverview thisMonthInviteResponsePercent(
    num? thisMonthInviteResponsePercent,
  );

  ReviewOverview topStaff(ReviewOverviewTopStaff? topStaff);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ReviewOverview(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ReviewOverview(...).copyWith(id: 12, name: "My name")
  /// ```
  ReviewOverview call({
    num? averageRating,
    int ratingCount,
    int totalCount,
    int awaitingReplyCount,
    int thisMonthCount,
    num? thisMonthInviteResponsePercent,
    ReviewOverviewTopStaff? topStaff,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfReviewOverview.copyWith(...)` or call `instanceOfReviewOverview.copyWith.fieldName(value)` for a single field.
class _$ReviewOverviewCWProxyImpl implements _$ReviewOverviewCWProxy {
  const _$ReviewOverviewCWProxyImpl(this._value);

  final ReviewOverview _value;

  @override
  ReviewOverview averageRating(num? averageRating) =>
      call(averageRating: averageRating);

  @override
  ReviewOverview ratingCount(int ratingCount) => call(ratingCount: ratingCount);

  @override
  ReviewOverview totalCount(int totalCount) => call(totalCount: totalCount);

  @override
  ReviewOverview awaitingReplyCount(int awaitingReplyCount) =>
      call(awaitingReplyCount: awaitingReplyCount);

  @override
  ReviewOverview thisMonthCount(int thisMonthCount) =>
      call(thisMonthCount: thisMonthCount);

  @override
  ReviewOverview thisMonthInviteResponsePercent(
    num? thisMonthInviteResponsePercent,
  ) => call(thisMonthInviteResponsePercent: thisMonthInviteResponsePercent);

  @override
  ReviewOverview topStaff(ReviewOverviewTopStaff? topStaff) =>
      call(topStaff: topStaff);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ReviewOverview(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ReviewOverview(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ReviewOverview call({
    Object? averageRating = const $CopyWithPlaceholder(),
    Object? ratingCount = const $CopyWithPlaceholder(),
    Object? totalCount = const $CopyWithPlaceholder(),
    Object? awaitingReplyCount = const $CopyWithPlaceholder(),
    Object? thisMonthCount = const $CopyWithPlaceholder(),
    Object? thisMonthInviteResponsePercent = const $CopyWithPlaceholder(),
    Object? topStaff = const $CopyWithPlaceholder(),
  }) {
    return ReviewOverview(
      averageRating: averageRating == const $CopyWithPlaceholder()
          ? _value.averageRating
          // ignore: cast_nullable_to_non_nullable
          : averageRating as num?,
      ratingCount:
          ratingCount == const $CopyWithPlaceholder() || ratingCount == null
          ? _value.ratingCount
          // ignore: cast_nullable_to_non_nullable
          : ratingCount as int,
      totalCount:
          totalCount == const $CopyWithPlaceholder() || totalCount == null
          ? _value.totalCount
          // ignore: cast_nullable_to_non_nullable
          : totalCount as int,
      awaitingReplyCount:
          awaitingReplyCount == const $CopyWithPlaceholder() ||
              awaitingReplyCount == null
          ? _value.awaitingReplyCount
          // ignore: cast_nullable_to_non_nullable
          : awaitingReplyCount as int,
      thisMonthCount:
          thisMonthCount == const $CopyWithPlaceholder() ||
              thisMonthCount == null
          ? _value.thisMonthCount
          // ignore: cast_nullable_to_non_nullable
          : thisMonthCount as int,
      thisMonthInviteResponsePercent:
          thisMonthInviteResponsePercent == const $CopyWithPlaceholder()
          ? _value.thisMonthInviteResponsePercent
          // ignore: cast_nullable_to_non_nullable
          : thisMonthInviteResponsePercent as num?,
      topStaff: topStaff == const $CopyWithPlaceholder()
          ? _value.topStaff
          // ignore: cast_nullable_to_non_nullable
          : topStaff as ReviewOverviewTopStaff?,
    );
  }
}

extension $ReviewOverviewCopyWith on ReviewOverview {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfReviewOverview.copyWith(...)` or `instanceOfReviewOverview.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ReviewOverviewCWProxy get copyWith => _$ReviewOverviewCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReviewOverview _$ReviewOverviewFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ReviewOverview', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'averageRating',
          'ratingCount',
          'totalCount',
          'awaitingReplyCount',
          'thisMonthCount',
        ],
      );
      final val = ReviewOverview(
        averageRating: $checkedConvert('averageRating', (v) => v as num?),
        ratingCount: $checkedConvert('ratingCount', (v) => (v as num).toInt()),
        totalCount: $checkedConvert('totalCount', (v) => (v as num).toInt()),
        awaitingReplyCount: $checkedConvert(
          'awaitingReplyCount',
          (v) => (v as num).toInt(),
        ),
        thisMonthCount: $checkedConvert(
          'thisMonthCount',
          (v) => (v as num).toInt(),
        ),
        thisMonthInviteResponsePercent: $checkedConvert(
          'thisMonthInviteResponsePercent',
          (v) => v as num?,
        ),
        topStaff: $checkedConvert(
          'topStaff',
          (v) => v == null
              ? null
              : ReviewOverviewTopStaff.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ReviewOverviewToJson(
  ReviewOverview instance,
) => <String, dynamic>{
  'averageRating': instance.averageRating,
  'ratingCount': instance.ratingCount,
  'totalCount': instance.totalCount,
  'awaitingReplyCount': instance.awaitingReplyCount,
  'thisMonthCount': instance.thisMonthCount,
  'thisMonthInviteResponsePercent': ?instance.thisMonthInviteResponsePercent,
  'topStaff': ?instance.topStaff?.toJson(),
};
