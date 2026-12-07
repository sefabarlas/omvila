// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_brand_detail_appointments_this_month.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminBrandDetailAppointmentsThisMonthCWProxy {
  AdminBrandDetailAppointmentsThisMonth count(int count);

  AdminBrandDetailAppointmentsThisMonth onlinePercent(num? onlinePercent);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandDetailAppointmentsThisMonth(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandDetailAppointmentsThisMonth(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminBrandDetailAppointmentsThisMonth call({int count, num? onlinePercent});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminBrandDetailAppointmentsThisMonth.copyWith(...)` or call `instanceOfAdminBrandDetailAppointmentsThisMonth.copyWith.fieldName(value)` for a single field.
class _$AdminBrandDetailAppointmentsThisMonthCWProxyImpl
    implements _$AdminBrandDetailAppointmentsThisMonthCWProxy {
  const _$AdminBrandDetailAppointmentsThisMonthCWProxyImpl(this._value);

  final AdminBrandDetailAppointmentsThisMonth _value;

  @override
  AdminBrandDetailAppointmentsThisMonth count(int count) => call(count: count);

  @override
  AdminBrandDetailAppointmentsThisMonth onlinePercent(num? onlinePercent) =>
      call(onlinePercent: onlinePercent);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandDetailAppointmentsThisMonth(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandDetailAppointmentsThisMonth(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminBrandDetailAppointmentsThisMonth call({
    Object? count = const $CopyWithPlaceholder(),
    Object? onlinePercent = const $CopyWithPlaceholder(),
  }) {
    return AdminBrandDetailAppointmentsThisMonth(
      count: count == const $CopyWithPlaceholder() || count == null
          ? _value.count
          // ignore: cast_nullable_to_non_nullable
          : count as int,
      onlinePercent: onlinePercent == const $CopyWithPlaceholder()
          ? _value.onlinePercent
          // ignore: cast_nullable_to_non_nullable
          : onlinePercent as num?,
    );
  }
}

extension $AdminBrandDetailAppointmentsThisMonthCopyWith
    on AdminBrandDetailAppointmentsThisMonth {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminBrandDetailAppointmentsThisMonth.copyWith(...)` or `instanceOfAdminBrandDetailAppointmentsThisMonth.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminBrandDetailAppointmentsThisMonthCWProxy get copyWith =>
      _$AdminBrandDetailAppointmentsThisMonthCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminBrandDetailAppointmentsThisMonth
_$AdminBrandDetailAppointmentsThisMonthFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminBrandDetailAppointmentsThisMonth', json, (
      $checkedConvert,
    ) {
      $checkKeys(json, requiredKeys: const ['count', 'onlinePercent']);
      final val = AdminBrandDetailAppointmentsThisMonth(
        count: $checkedConvert('count', (v) => (v as num).toInt()),
        onlinePercent: $checkedConvert('onlinePercent', (v) => v as num?),
      );
      return val;
    });

Map<String, dynamic> _$AdminBrandDetailAppointmentsThisMonthToJson(
  AdminBrandDetailAppointmentsThisMonth instance,
) => <String, dynamic>{
  'count': instance.count,
  'onlinePercent': instance.onlinePercent,
};
