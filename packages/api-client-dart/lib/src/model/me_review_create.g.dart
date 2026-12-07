// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_review_create.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeReviewCreateCWProxy {
  MeReviewCreate appointmentId(String appointmentId);

  MeReviewCreate rating(int rating);

  MeReviewCreate comment(String? comment);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeReviewCreate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeReviewCreate(...).copyWith(id: 12, name: "My name")
  /// ```
  MeReviewCreate call({String appointmentId, int rating, String? comment});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMeReviewCreate.copyWith(...)` or call `instanceOfMeReviewCreate.copyWith.fieldName(value)` for a single field.
class _$MeReviewCreateCWProxyImpl implements _$MeReviewCreateCWProxy {
  const _$MeReviewCreateCWProxyImpl(this._value);

  final MeReviewCreate _value;

  @override
  MeReviewCreate appointmentId(String appointmentId) =>
      call(appointmentId: appointmentId);

  @override
  MeReviewCreate rating(int rating) => call(rating: rating);

  @override
  MeReviewCreate comment(String? comment) => call(comment: comment);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeReviewCreate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeReviewCreate(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MeReviewCreate call({
    Object? appointmentId = const $CopyWithPlaceholder(),
    Object? rating = const $CopyWithPlaceholder(),
    Object? comment = const $CopyWithPlaceholder(),
  }) {
    return MeReviewCreate(
      appointmentId:
          appointmentId == const $CopyWithPlaceholder() || appointmentId == null
          ? _value.appointmentId
          // ignore: cast_nullable_to_non_nullable
          : appointmentId as String,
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

extension $MeReviewCreateCopyWith on MeReviewCreate {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMeReviewCreate.copyWith(...)` or `instanceOfMeReviewCreate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeReviewCreateCWProxy get copyWith => _$MeReviewCreateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeReviewCreate _$MeReviewCreateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MeReviewCreate', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['appointmentId', 'rating']);
      final val = MeReviewCreate(
        appointmentId: $checkedConvert('appointmentId', (v) => v as String),
        rating: $checkedConvert('rating', (v) => (v as num).toInt()),
        comment: $checkedConvert('comment', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$MeReviewCreateToJson(MeReviewCreate instance) =>
    <String, dynamic>{
      'appointmentId': instance.appointmentId,
      'rating': instance.rating,
      'comment': instance.comment,
    };
