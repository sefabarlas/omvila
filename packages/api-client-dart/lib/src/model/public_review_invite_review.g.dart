// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_review_invite_review.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicReviewInviteReviewCWProxy {
  PublicReviewInviteReview rating(int rating);

  PublicReviewInviteReview comment(String? comment);

  PublicReviewInviteReview createdUtc(DateTime createdUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicReviewInviteReview(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicReviewInviteReview(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicReviewInviteReview call({
    int rating,
    String? comment,
    DateTime createdUtc,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicReviewInviteReview.copyWith(...)` or call `instanceOfPublicReviewInviteReview.copyWith.fieldName(value)` for a single field.
class _$PublicReviewInviteReviewCWProxyImpl
    implements _$PublicReviewInviteReviewCWProxy {
  const _$PublicReviewInviteReviewCWProxyImpl(this._value);

  final PublicReviewInviteReview _value;

  @override
  PublicReviewInviteReview rating(int rating) => call(rating: rating);

  @override
  PublicReviewInviteReview comment(String? comment) => call(comment: comment);

  @override
  PublicReviewInviteReview createdUtc(DateTime createdUtc) =>
      call(createdUtc: createdUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicReviewInviteReview(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicReviewInviteReview(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicReviewInviteReview call({
    Object? rating = const $CopyWithPlaceholder(),
    Object? comment = const $CopyWithPlaceholder(),
    Object? createdUtc = const $CopyWithPlaceholder(),
  }) {
    return PublicReviewInviteReview(
      rating: rating == const $CopyWithPlaceholder() || rating == null
          ? _value.rating
          // ignore: cast_nullable_to_non_nullable
          : rating as int,
      comment: comment == const $CopyWithPlaceholder()
          ? _value.comment
          // ignore: cast_nullable_to_non_nullable
          : comment as String?,
      createdUtc:
          createdUtc == const $CopyWithPlaceholder() || createdUtc == null
          ? _value.createdUtc
          // ignore: cast_nullable_to_non_nullable
          : createdUtc as DateTime,
    );
  }
}

extension $PublicReviewInviteReviewCopyWith on PublicReviewInviteReview {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicReviewInviteReview.copyWith(...)` or `instanceOfPublicReviewInviteReview.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicReviewInviteReviewCWProxy get copyWith =>
      _$PublicReviewInviteReviewCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicReviewInviteReview _$PublicReviewInviteReviewFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PublicReviewInviteReview', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['rating', 'createdUtc']);
  final val = PublicReviewInviteReview(
    rating: $checkedConvert('rating', (v) => (v as num).toInt()),
    comment: $checkedConvert('comment', (v) => v as String?),
    createdUtc: $checkedConvert(
      'createdUtc',
      (v) => DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$PublicReviewInviteReviewToJson(
  PublicReviewInviteReview instance,
) => <String, dynamic>{
  'rating': instance.rating,
  'comment': ?instance.comment,
  'createdUtc': instance.createdUtc.toIso8601String(),
};
