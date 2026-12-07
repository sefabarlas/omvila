// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_review.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeReviewCWProxy {
  MeReview id(String id);

  MeReview appointmentId(String appointmentId);

  MeReview rating(int rating);

  MeReview comment(String? comment);

  MeReview createdUtc(DateTime createdUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeReview(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeReview(...).copyWith(id: 12, name: "My name")
  /// ```
  MeReview call({
    String id,
    String appointmentId,
    int rating,
    String? comment,
    DateTime createdUtc,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMeReview.copyWith(...)` or call `instanceOfMeReview.copyWith.fieldName(value)` for a single field.
class _$MeReviewCWProxyImpl implements _$MeReviewCWProxy {
  const _$MeReviewCWProxyImpl(this._value);

  final MeReview _value;

  @override
  MeReview id(String id) => call(id: id);

  @override
  MeReview appointmentId(String appointmentId) =>
      call(appointmentId: appointmentId);

  @override
  MeReview rating(int rating) => call(rating: rating);

  @override
  MeReview comment(String? comment) => call(comment: comment);

  @override
  MeReview createdUtc(DateTime createdUtc) => call(createdUtc: createdUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeReview(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeReview(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MeReview call({
    Object? id = const $CopyWithPlaceholder(),
    Object? appointmentId = const $CopyWithPlaceholder(),
    Object? rating = const $CopyWithPlaceholder(),
    Object? comment = const $CopyWithPlaceholder(),
    Object? createdUtc = const $CopyWithPlaceholder(),
  }) {
    return MeReview(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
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
      createdUtc:
          createdUtc == const $CopyWithPlaceholder() || createdUtc == null
          ? _value.createdUtc
          // ignore: cast_nullable_to_non_nullable
          : createdUtc as DateTime,
    );
  }
}

extension $MeReviewCopyWith on MeReview {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMeReview.copyWith(...)` or `instanceOfMeReview.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeReviewCWProxy get copyWith => _$MeReviewCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeReview _$MeReviewFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MeReview', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'appointmentId',
          'rating',
          'comment',
          'createdUtc',
        ],
      );
      final val = MeReview(
        id: $checkedConvert('id', (v) => v as String),
        appointmentId: $checkedConvert('appointmentId', (v) => v as String),
        rating: $checkedConvert('rating', (v) => (v as num).toInt()),
        comment: $checkedConvert('comment', (v) => v as String?),
        createdUtc: $checkedConvert(
          'createdUtc',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$MeReviewToJson(MeReview instance) => <String, dynamic>{
  'id': instance.id,
  'appointmentId': instance.appointmentId,
  'rating': instance.rating,
  'comment': instance.comment,
  'createdUtc': instance.createdUtc.toIso8601String(),
};
