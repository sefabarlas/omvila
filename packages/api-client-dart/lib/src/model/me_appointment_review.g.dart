// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_appointment_review.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeAppointmentReviewCWProxy {
  MeAppointmentReview rating(int rating);

  MeAppointmentReview createdUtc(DateTime createdUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeAppointmentReview(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeAppointmentReview(...).copyWith(id: 12, name: "My name")
  /// ```
  MeAppointmentReview call({int rating, DateTime createdUtc});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMeAppointmentReview.copyWith(...)` or call `instanceOfMeAppointmentReview.copyWith.fieldName(value)` for a single field.
class _$MeAppointmentReviewCWProxyImpl implements _$MeAppointmentReviewCWProxy {
  const _$MeAppointmentReviewCWProxyImpl(this._value);

  final MeAppointmentReview _value;

  @override
  MeAppointmentReview rating(int rating) => call(rating: rating);

  @override
  MeAppointmentReview createdUtc(DateTime createdUtc) =>
      call(createdUtc: createdUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeAppointmentReview(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeAppointmentReview(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MeAppointmentReview call({
    Object? rating = const $CopyWithPlaceholder(),
    Object? createdUtc = const $CopyWithPlaceholder(),
  }) {
    return MeAppointmentReview(
      rating: rating == const $CopyWithPlaceholder() || rating == null
          ? _value.rating
          // ignore: cast_nullable_to_non_nullable
          : rating as int,
      createdUtc:
          createdUtc == const $CopyWithPlaceholder() || createdUtc == null
          ? _value.createdUtc
          // ignore: cast_nullable_to_non_nullable
          : createdUtc as DateTime,
    );
  }
}

extension $MeAppointmentReviewCopyWith on MeAppointmentReview {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMeAppointmentReview.copyWith(...)` or `instanceOfMeAppointmentReview.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeAppointmentReviewCWProxy get copyWith =>
      _$MeAppointmentReviewCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeAppointmentReview _$MeAppointmentReviewFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MeAppointmentReview', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['rating', 'createdUtc']);
      final val = MeAppointmentReview(
        rating: $checkedConvert('rating', (v) => (v as num).toInt()),
        createdUtc: $checkedConvert(
          'createdUtc',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$MeAppointmentReviewToJson(
  MeAppointmentReview instance,
) => <String, dynamic>{
  'rating': instance.rating,
  'createdUtc': instance.createdUtc.toIso8601String(),
};
