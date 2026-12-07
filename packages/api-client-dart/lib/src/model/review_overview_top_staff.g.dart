// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review_overview_top_staff.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ReviewOverviewTopStaffCWProxy {
  ReviewOverviewTopStaff staffId(String staffId);

  ReviewOverviewTopStaff fullName(String fullName);

  ReviewOverviewTopStaff averageRating(num averageRating);

  ReviewOverviewTopStaff count(int count);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ReviewOverviewTopStaff(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ReviewOverviewTopStaff(...).copyWith(id: 12, name: "My name")
  /// ```
  ReviewOverviewTopStaff call({
    String staffId,
    String fullName,
    num averageRating,
    int count,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfReviewOverviewTopStaff.copyWith(...)` or call `instanceOfReviewOverviewTopStaff.copyWith.fieldName(value)` for a single field.
class _$ReviewOverviewTopStaffCWProxyImpl
    implements _$ReviewOverviewTopStaffCWProxy {
  const _$ReviewOverviewTopStaffCWProxyImpl(this._value);

  final ReviewOverviewTopStaff _value;

  @override
  ReviewOverviewTopStaff staffId(String staffId) => call(staffId: staffId);

  @override
  ReviewOverviewTopStaff fullName(String fullName) => call(fullName: fullName);

  @override
  ReviewOverviewTopStaff averageRating(num averageRating) =>
      call(averageRating: averageRating);

  @override
  ReviewOverviewTopStaff count(int count) => call(count: count);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ReviewOverviewTopStaff(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ReviewOverviewTopStaff(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ReviewOverviewTopStaff call({
    Object? staffId = const $CopyWithPlaceholder(),
    Object? fullName = const $CopyWithPlaceholder(),
    Object? averageRating = const $CopyWithPlaceholder(),
    Object? count = const $CopyWithPlaceholder(),
  }) {
    return ReviewOverviewTopStaff(
      staffId: staffId == const $CopyWithPlaceholder() || staffId == null
          ? _value.staffId
          // ignore: cast_nullable_to_non_nullable
          : staffId as String,
      fullName: fullName == const $CopyWithPlaceholder() || fullName == null
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String,
      averageRating:
          averageRating == const $CopyWithPlaceholder() || averageRating == null
          ? _value.averageRating
          // ignore: cast_nullable_to_non_nullable
          : averageRating as num,
      count: count == const $CopyWithPlaceholder() || count == null
          ? _value.count
          // ignore: cast_nullable_to_non_nullable
          : count as int,
    );
  }
}

extension $ReviewOverviewTopStaffCopyWith on ReviewOverviewTopStaff {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfReviewOverviewTopStaff.copyWith(...)` or `instanceOfReviewOverviewTopStaff.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ReviewOverviewTopStaffCWProxy get copyWith =>
      _$ReviewOverviewTopStaffCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReviewOverviewTopStaff _$ReviewOverviewTopStaffFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ReviewOverviewTopStaff', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['staffId', 'fullName', 'averageRating', 'count'],
  );
  final val = ReviewOverviewTopStaff(
    staffId: $checkedConvert('staffId', (v) => v as String),
    fullName: $checkedConvert('fullName', (v) => v as String),
    averageRating: $checkedConvert('averageRating', (v) => v as num),
    count: $checkedConvert('count', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$ReviewOverviewTopStaffToJson(
  ReviewOverviewTopStaff instance,
) => <String, dynamic>{
  'staffId': instance.staffId,
  'fullName': instance.fullName,
  'averageRating': instance.averageRating,
  'count': instance.count,
};
