// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_brand_rating.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicBrandRatingCWProxy {
  PublicBrandRating average(num average);

  PublicBrandRating count(int count);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicBrandRating(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicBrandRating(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicBrandRating call({num average, int count});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicBrandRating.copyWith(...)` or call `instanceOfPublicBrandRating.copyWith.fieldName(value)` for a single field.
class _$PublicBrandRatingCWProxyImpl implements _$PublicBrandRatingCWProxy {
  const _$PublicBrandRatingCWProxyImpl(this._value);

  final PublicBrandRating _value;

  @override
  PublicBrandRating average(num average) => call(average: average);

  @override
  PublicBrandRating count(int count) => call(count: count);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicBrandRating(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicBrandRating(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicBrandRating call({
    Object? average = const $CopyWithPlaceholder(),
    Object? count = const $CopyWithPlaceholder(),
  }) {
    return PublicBrandRating(
      average: average == const $CopyWithPlaceholder() || average == null
          ? _value.average
          // ignore: cast_nullable_to_non_nullable
          : average as num,
      count: count == const $CopyWithPlaceholder() || count == null
          ? _value.count
          // ignore: cast_nullable_to_non_nullable
          : count as int,
    );
  }
}

extension $PublicBrandRatingCopyWith on PublicBrandRating {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicBrandRating.copyWith(...)` or `instanceOfPublicBrandRating.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicBrandRatingCWProxy get copyWith =>
      _$PublicBrandRatingCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicBrandRating _$PublicBrandRatingFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PublicBrandRating', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['average', 'count']);
      final val = PublicBrandRating(
        average: $checkedConvert('average', (v) => v as num),
        count: $checkedConvert('count', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$PublicBrandRatingToJson(PublicBrandRating instance) =>
    <String, dynamic>{'average': instance.average, 'count': instance.count};
