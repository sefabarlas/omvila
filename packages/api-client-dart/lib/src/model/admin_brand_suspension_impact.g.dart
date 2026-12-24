// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_brand_suspension_impact.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminBrandSuspensionImpactCWProxy {
  AdminBrandSuspensionImpact upcomingAppointmentCount(
    int upcomingAppointmentCount,
  );

  AdminBrandSuspensionImpact pendingAppointmentCount(
    int pendingAppointmentCount,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandSuspensionImpact(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandSuspensionImpact(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminBrandSuspensionImpact call({
    int upcomingAppointmentCount,
    int pendingAppointmentCount,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminBrandSuspensionImpact.copyWith(...)` or call `instanceOfAdminBrandSuspensionImpact.copyWith.fieldName(value)` for a single field.
class _$AdminBrandSuspensionImpactCWProxyImpl
    implements _$AdminBrandSuspensionImpactCWProxy {
  const _$AdminBrandSuspensionImpactCWProxyImpl(this._value);

  final AdminBrandSuspensionImpact _value;

  @override
  AdminBrandSuspensionImpact upcomingAppointmentCount(
    int upcomingAppointmentCount,
  ) => call(upcomingAppointmentCount: upcomingAppointmentCount);

  @override
  AdminBrandSuspensionImpact pendingAppointmentCount(
    int pendingAppointmentCount,
  ) => call(pendingAppointmentCount: pendingAppointmentCount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandSuspensionImpact(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandSuspensionImpact(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminBrandSuspensionImpact call({
    Object? upcomingAppointmentCount = const $CopyWithPlaceholder(),
    Object? pendingAppointmentCount = const $CopyWithPlaceholder(),
  }) {
    return AdminBrandSuspensionImpact(
      upcomingAppointmentCount:
          upcomingAppointmentCount == const $CopyWithPlaceholder() ||
              upcomingAppointmentCount == null
          ? _value.upcomingAppointmentCount
          // ignore: cast_nullable_to_non_nullable
          : upcomingAppointmentCount as int,
      pendingAppointmentCount:
          pendingAppointmentCount == const $CopyWithPlaceholder() ||
              pendingAppointmentCount == null
          ? _value.pendingAppointmentCount
          // ignore: cast_nullable_to_non_nullable
          : pendingAppointmentCount as int,
    );
  }
}

extension $AdminBrandSuspensionImpactCopyWith on AdminBrandSuspensionImpact {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminBrandSuspensionImpact.copyWith(...)` or `instanceOfAdminBrandSuspensionImpact.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminBrandSuspensionImpactCWProxy get copyWith =>
      _$AdminBrandSuspensionImpactCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminBrandSuspensionImpact _$AdminBrandSuspensionImpactFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminBrandSuspensionImpact', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['upcomingAppointmentCount', 'pendingAppointmentCount'],
  );
  final val = AdminBrandSuspensionImpact(
    upcomingAppointmentCount: $checkedConvert(
      'upcomingAppointmentCount',
      (v) => (v as num).toInt(),
    ),
    pendingAppointmentCount: $checkedConvert(
      'pendingAppointmentCount',
      (v) => (v as num).toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$AdminBrandSuspensionImpactToJson(
  AdminBrandSuspensionImpact instance,
) => <String, dynamic>{
  'upcomingAppointmentCount': instance.upcomingAppointmentCount,
  'pendingAppointmentCount': instance.pendingAppointmentCount,
};
