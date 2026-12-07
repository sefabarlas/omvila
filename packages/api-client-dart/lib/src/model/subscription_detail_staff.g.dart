// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_detail_staff.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SubscriptionDetailStaffCWProxy {
  SubscriptionDetailStaff count(int count);

  SubscriptionDetailStaff limit(int? limit);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SubscriptionDetailStaff(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SubscriptionDetailStaff(...).copyWith(id: 12, name: "My name")
  /// ```
  SubscriptionDetailStaff call({int count, int? limit});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfSubscriptionDetailStaff.copyWith(...)` or call `instanceOfSubscriptionDetailStaff.copyWith.fieldName(value)` for a single field.
class _$SubscriptionDetailStaffCWProxyImpl
    implements _$SubscriptionDetailStaffCWProxy {
  const _$SubscriptionDetailStaffCWProxyImpl(this._value);

  final SubscriptionDetailStaff _value;

  @override
  SubscriptionDetailStaff count(int count) => call(count: count);

  @override
  SubscriptionDetailStaff limit(int? limit) => call(limit: limit);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SubscriptionDetailStaff(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SubscriptionDetailStaff(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  SubscriptionDetailStaff call({
    Object? count = const $CopyWithPlaceholder(),
    Object? limit = const $CopyWithPlaceholder(),
  }) {
    return SubscriptionDetailStaff(
      count: count == const $CopyWithPlaceholder() || count == null
          ? _value.count
          // ignore: cast_nullable_to_non_nullable
          : count as int,
      limit: limit == const $CopyWithPlaceholder()
          ? _value.limit
          // ignore: cast_nullable_to_non_nullable
          : limit as int?,
    );
  }
}

extension $SubscriptionDetailStaffCopyWith on SubscriptionDetailStaff {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfSubscriptionDetailStaff.copyWith(...)` or `instanceOfSubscriptionDetailStaff.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SubscriptionDetailStaffCWProxy get copyWith =>
      _$SubscriptionDetailStaffCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubscriptionDetailStaff _$SubscriptionDetailStaffFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SubscriptionDetailStaff', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['count', 'limit']);
  final val = SubscriptionDetailStaff(
    count: $checkedConvert('count', (v) => (v as num).toInt()),
    limit: $checkedConvert('limit', (v) => (v as num?)?.toInt()),
  );
  return val;
});

Map<String, dynamic> _$SubscriptionDetailStaffToJson(
  SubscriptionDetailStaff instance,
) => <String, dynamic>{'count': instance.count, 'limit': instance.limit};
