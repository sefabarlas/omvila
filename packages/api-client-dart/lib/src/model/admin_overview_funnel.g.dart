// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_overview_funnel.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminOverviewFunnelCWProxy {
  AdminOverviewFunnel windowDays(int windowDays);

  AdminOverviewFunnel signedUp(int signedUp);

  AdminOverviewFunnel addedServices(int addedServices);

  AdminOverviewFunnel setWorkingHours(int setWorkingHours);

  AdminOverviewFunnel firstOnlineAppointment(int firstOnlineAppointment);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminOverviewFunnel(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminOverviewFunnel(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminOverviewFunnel call({
    int windowDays,
    int signedUp,
    int addedServices,
    int setWorkingHours,
    int firstOnlineAppointment,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminOverviewFunnel.copyWith(...)` or call `instanceOfAdminOverviewFunnel.copyWith.fieldName(value)` for a single field.
class _$AdminOverviewFunnelCWProxyImpl implements _$AdminOverviewFunnelCWProxy {
  const _$AdminOverviewFunnelCWProxyImpl(this._value);

  final AdminOverviewFunnel _value;

  @override
  AdminOverviewFunnel windowDays(int windowDays) =>
      call(windowDays: windowDays);

  @override
  AdminOverviewFunnel signedUp(int signedUp) => call(signedUp: signedUp);

  @override
  AdminOverviewFunnel addedServices(int addedServices) =>
      call(addedServices: addedServices);

  @override
  AdminOverviewFunnel setWorkingHours(int setWorkingHours) =>
      call(setWorkingHours: setWorkingHours);

  @override
  AdminOverviewFunnel firstOnlineAppointment(int firstOnlineAppointment) =>
      call(firstOnlineAppointment: firstOnlineAppointment);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminOverviewFunnel(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminOverviewFunnel(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminOverviewFunnel call({
    Object? windowDays = const $CopyWithPlaceholder(),
    Object? signedUp = const $CopyWithPlaceholder(),
    Object? addedServices = const $CopyWithPlaceholder(),
    Object? setWorkingHours = const $CopyWithPlaceholder(),
    Object? firstOnlineAppointment = const $CopyWithPlaceholder(),
  }) {
    return AdminOverviewFunnel(
      windowDays:
          windowDays == const $CopyWithPlaceholder() || windowDays == null
          ? _value.windowDays
          // ignore: cast_nullable_to_non_nullable
          : windowDays as int,
      signedUp: signedUp == const $CopyWithPlaceholder() || signedUp == null
          ? _value.signedUp
          // ignore: cast_nullable_to_non_nullable
          : signedUp as int,
      addedServices:
          addedServices == const $CopyWithPlaceholder() || addedServices == null
          ? _value.addedServices
          // ignore: cast_nullable_to_non_nullable
          : addedServices as int,
      setWorkingHours:
          setWorkingHours == const $CopyWithPlaceholder() ||
              setWorkingHours == null
          ? _value.setWorkingHours
          // ignore: cast_nullable_to_non_nullable
          : setWorkingHours as int,
      firstOnlineAppointment:
          firstOnlineAppointment == const $CopyWithPlaceholder() ||
              firstOnlineAppointment == null
          ? _value.firstOnlineAppointment
          // ignore: cast_nullable_to_non_nullable
          : firstOnlineAppointment as int,
    );
  }
}

extension $AdminOverviewFunnelCopyWith on AdminOverviewFunnel {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminOverviewFunnel.copyWith(...)` or `instanceOfAdminOverviewFunnel.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminOverviewFunnelCWProxy get copyWith =>
      _$AdminOverviewFunnelCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminOverviewFunnel _$AdminOverviewFunnelFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminOverviewFunnel', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'windowDays',
          'signedUp',
          'addedServices',
          'setWorkingHours',
          'firstOnlineAppointment',
        ],
      );
      final val = AdminOverviewFunnel(
        windowDays: $checkedConvert('windowDays', (v) => (v as num).toInt()),
        signedUp: $checkedConvert('signedUp', (v) => (v as num).toInt()),
        addedServices: $checkedConvert(
          'addedServices',
          (v) => (v as num).toInt(),
        ),
        setWorkingHours: $checkedConvert(
          'setWorkingHours',
          (v) => (v as num).toInt(),
        ),
        firstOnlineAppointment: $checkedConvert(
          'firstOnlineAppointment',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AdminOverviewFunnelToJson(
  AdminOverviewFunnel instance,
) => <String, dynamic>{
  'windowDays': instance.windowDays,
  'signedUp': instance.signedUp,
  'addedServices': instance.addedServices,
  'setWorkingHours': instance.setWorkingHours,
  'firstOnlineAppointment': instance.firstOnlineAppointment,
};
