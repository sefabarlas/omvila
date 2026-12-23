// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_brand_usage_week.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminBrandUsageWeekCWProxy {
  AdminBrandUsageWeek weekStart(DateTime weekStart);

  AdminBrandUsageWeek appointmentCount(int appointmentCount);

  AdminBrandUsageWeek onlineCount(int onlineCount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandUsageWeek(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandUsageWeek(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminBrandUsageWeek call({
    DateTime weekStart,
    int appointmentCount,
    int onlineCount,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminBrandUsageWeek.copyWith(...)` or call `instanceOfAdminBrandUsageWeek.copyWith.fieldName(value)` for a single field.
class _$AdminBrandUsageWeekCWProxyImpl implements _$AdminBrandUsageWeekCWProxy {
  const _$AdminBrandUsageWeekCWProxyImpl(this._value);

  final AdminBrandUsageWeek _value;

  @override
  AdminBrandUsageWeek weekStart(DateTime weekStart) =>
      call(weekStart: weekStart);

  @override
  AdminBrandUsageWeek appointmentCount(int appointmentCount) =>
      call(appointmentCount: appointmentCount);

  @override
  AdminBrandUsageWeek onlineCount(int onlineCount) =>
      call(onlineCount: onlineCount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandUsageWeek(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandUsageWeek(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminBrandUsageWeek call({
    Object? weekStart = const $CopyWithPlaceholder(),
    Object? appointmentCount = const $CopyWithPlaceholder(),
    Object? onlineCount = const $CopyWithPlaceholder(),
  }) {
    return AdminBrandUsageWeek(
      weekStart: weekStart == const $CopyWithPlaceholder() || weekStart == null
          ? _value.weekStart
          // ignore: cast_nullable_to_non_nullable
          : weekStart as DateTime,
      appointmentCount:
          appointmentCount == const $CopyWithPlaceholder() ||
              appointmentCount == null
          ? _value.appointmentCount
          // ignore: cast_nullable_to_non_nullable
          : appointmentCount as int,
      onlineCount:
          onlineCount == const $CopyWithPlaceholder() || onlineCount == null
          ? _value.onlineCount
          // ignore: cast_nullable_to_non_nullable
          : onlineCount as int,
    );
  }
}

extension $AdminBrandUsageWeekCopyWith on AdminBrandUsageWeek {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminBrandUsageWeek.copyWith(...)` or `instanceOfAdminBrandUsageWeek.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminBrandUsageWeekCWProxy get copyWith =>
      _$AdminBrandUsageWeekCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminBrandUsageWeek _$AdminBrandUsageWeekFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminBrandUsageWeek', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['weekStart', 'appointmentCount', 'onlineCount'],
      );
      final val = AdminBrandUsageWeek(
        weekStart: $checkedConvert(
          'weekStart',
          (v) => const DateOnlyConverter().fromJson(v as String),
        ),
        appointmentCount: $checkedConvert(
          'appointmentCount',
          (v) => (v as num).toInt(),
        ),
        onlineCount: $checkedConvert('onlineCount', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$AdminBrandUsageWeekToJson(
  AdminBrandUsageWeek instance,
) => <String, dynamic>{
  'weekStart': const DateOnlyConverter().toJson(instance.weekStart),
  'appointmentCount': instance.appointmentCount,
  'onlineCount': instance.onlineCount,
};
