// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_review_create.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicReviewCreateCWProxy {
  PublicReviewCreate rating(int rating);

  PublicReviewCreate comment(String? comment);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicReviewCreate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicReviewCreate(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicReviewCreate call({int rating, String? comment});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicReviewCreate.copyWith(...)` or call `instanceOfPublicReviewCreate.copyWith.fieldName(value)` for a single field.
class _$PublicReviewCreateCWProxyImpl implements _$PublicReviewCreateCWProxy {
  const _$PublicReviewCreateCWProxyImpl(this._value);

  final PublicReviewCreate _value;

  @override
  PublicReviewCreate rating(int rating) => call(rating: rating);

  @override
  PublicReviewCreate comment(String? comment) => call(comment: comment);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicReviewCreate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicReviewCreate(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicReviewCreate call({
    Object? rating = const $CopyWithPlaceholder(),
    Object? comment = const $CopyWithPlaceholder(),
  }) {
    return PublicReviewCreate(
      rating: rating == const $CopyWithPlaceholder() || rating == null
          ? _value.rating
          // ignore: cast_nullable_to_non_nullable
          : rating as int,
      comment: comment == const $CopyWithPlaceholder()
          ? _value.comment
          // ignore: cast_nullable_to_non_nullable
          : comment as String?,
    );
  }
}

extension $PublicReviewCreateCopyWith on PublicReviewCreate {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicReviewCreate.copyWith(...)` or `instanceOfPublicReviewCreate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicReviewCreateCWProxy get copyWith =>
      _$PublicReviewCreateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicReviewCreate _$PublicReviewCreateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PublicReviewCreate', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['rating']);
      final val = PublicReviewCreate(
        rating: $checkedConvert('rating', (v) => (v as num).toInt()),
        comment: $checkedConvert('comment', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$PublicReviewCreateToJson(PublicReviewCreate instance) =>
    <String, dynamic>{'rating': instance.rating, 'comment': instance.comment};
