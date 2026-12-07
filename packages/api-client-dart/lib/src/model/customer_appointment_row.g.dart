// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_appointment_row.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerAppointmentRowCWProxy {
  CustomerAppointmentRow appointmentId(String appointmentId);

  CustomerAppointmentRow branchId(String branchId);

  CustomerAppointmentRow startUtc(DateTime startUtc);

  CustomerAppointmentRow status(AppointmentStatus status);

  CustomerAppointmentRow displayStatus(DisplayStatus displayStatus);

  CustomerAppointmentRow serviceNames(List<String> serviceNames);

  CustomerAppointmentRow items(List<CustomerAppointmentRowItem>? items);

  CustomerAppointmentRow staffNames(List<String> staffNames);

  CustomerAppointmentRow staffIds(List<String>? staffIds);

  CustomerAppointmentRow total(Money total);

  CustomerAppointmentRow payable(Money? payable);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerAppointmentRow(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerAppointmentRow(...).copyWith(id: 12, name: "My name")
  /// ```
  CustomerAppointmentRow call({
    String appointmentId,
    String branchId,
    DateTime startUtc,
    AppointmentStatus status,
    DisplayStatus displayStatus,
    List<String> serviceNames,
    List<CustomerAppointmentRowItem>? items,
    List<String> staffNames,
    List<String>? staffIds,
    Money total,
    Money? payable,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomerAppointmentRow.copyWith(...)` or call `instanceOfCustomerAppointmentRow.copyWith.fieldName(value)` for a single field.
class _$CustomerAppointmentRowCWProxyImpl
    implements _$CustomerAppointmentRowCWProxy {
  const _$CustomerAppointmentRowCWProxyImpl(this._value);

  final CustomerAppointmentRow _value;

  @override
  CustomerAppointmentRow appointmentId(String appointmentId) =>
      call(appointmentId: appointmentId);

  @override
  CustomerAppointmentRow branchId(String branchId) => call(branchId: branchId);

  @override
  CustomerAppointmentRow startUtc(DateTime startUtc) =>
      call(startUtc: startUtc);

  @override
  CustomerAppointmentRow status(AppointmentStatus status) =>
      call(status: status);

  @override
  CustomerAppointmentRow displayStatus(DisplayStatus displayStatus) =>
      call(displayStatus: displayStatus);

  @override
  CustomerAppointmentRow serviceNames(List<String> serviceNames) =>
      call(serviceNames: serviceNames);

  @override
  CustomerAppointmentRow items(List<CustomerAppointmentRowItem>? items) =>
      call(items: items);

  @override
  CustomerAppointmentRow staffNames(List<String> staffNames) =>
      call(staffNames: staffNames);

  @override
  CustomerAppointmentRow staffIds(List<String>? staffIds) =>
      call(staffIds: staffIds);

  @override
  CustomerAppointmentRow total(Money total) => call(total: total);

  @override
  CustomerAppointmentRow payable(Money? payable) => call(payable: payable);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerAppointmentRow(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerAppointmentRow(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CustomerAppointmentRow call({
    Object? appointmentId = const $CopyWithPlaceholder(),
    Object? branchId = const $CopyWithPlaceholder(),
    Object? startUtc = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? displayStatus = const $CopyWithPlaceholder(),
    Object? serviceNames = const $CopyWithPlaceholder(),
    Object? items = const $CopyWithPlaceholder(),
    Object? staffNames = const $CopyWithPlaceholder(),
    Object? staffIds = const $CopyWithPlaceholder(),
    Object? total = const $CopyWithPlaceholder(),
    Object? payable = const $CopyWithPlaceholder(),
  }) {
    return CustomerAppointmentRow(
      appointmentId:
          appointmentId == const $CopyWithPlaceholder() || appointmentId == null
          ? _value.appointmentId
          // ignore: cast_nullable_to_non_nullable
          : appointmentId as String,
      branchId: branchId == const $CopyWithPlaceholder() || branchId == null
          ? _value.branchId
          // ignore: cast_nullable_to_non_nullable
          : branchId as String,
      startUtc: startUtc == const $CopyWithPlaceholder() || startUtc == null
          ? _value.startUtc
          // ignore: cast_nullable_to_non_nullable
          : startUtc as DateTime,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as AppointmentStatus,
      displayStatus:
          displayStatus == const $CopyWithPlaceholder() || displayStatus == null
          ? _value.displayStatus
          // ignore: cast_nullable_to_non_nullable
          : displayStatus as DisplayStatus,
      serviceNames:
          serviceNames == const $CopyWithPlaceholder() || serviceNames == null
          ? _value.serviceNames
          // ignore: cast_nullable_to_non_nullable
          : serviceNames as List<String>,
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<CustomerAppointmentRowItem>?,
      staffNames:
          staffNames == const $CopyWithPlaceholder() || staffNames == null
          ? _value.staffNames
          // ignore: cast_nullable_to_non_nullable
          : staffNames as List<String>,
      staffIds: staffIds == const $CopyWithPlaceholder()
          ? _value.staffIds
          // ignore: cast_nullable_to_non_nullable
          : staffIds as List<String>?,
      total: total == const $CopyWithPlaceholder() || total == null
          ? _value.total
          // ignore: cast_nullable_to_non_nullable
          : total as Money,
      payable: payable == const $CopyWithPlaceholder()
          ? _value.payable
          // ignore: cast_nullable_to_non_nullable
          : payable as Money?,
    );
  }
}

extension $CustomerAppointmentRowCopyWith on CustomerAppointmentRow {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomerAppointmentRow.copyWith(...)` or `instanceOfCustomerAppointmentRow.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerAppointmentRowCWProxy get copyWith =>
      _$CustomerAppointmentRowCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerAppointmentRow _$CustomerAppointmentRowFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerAppointmentRow', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'appointmentId',
      'branchId',
      'startUtc',
      'status',
      'displayStatus',
      'serviceNames',
      'staffNames',
      'total',
    ],
  );
  final val = CustomerAppointmentRow(
    appointmentId: $checkedConvert('appointmentId', (v) => v as String),
    branchId: $checkedConvert('branchId', (v) => v as String),
    startUtc: $checkedConvert('startUtc', (v) => DateTime.parse(v as String)),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$AppointmentStatusEnumMap,
        v,
        unknownValue: AppointmentStatus.unknownDefaultOpenApi,
      ),
    ),
    displayStatus: $checkedConvert(
      'displayStatus',
      (v) => $enumDecode(
        _$DisplayStatusEnumMap,
        v,
        unknownValue: DisplayStatus.unknownDefaultOpenApi,
      ),
    ),
    serviceNames: $checkedConvert(
      'serviceNames',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>?)
          ?.map(
            (e) =>
                CustomerAppointmentRowItem.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    staffNames: $checkedConvert(
      'staffNames',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    staffIds: $checkedConvert(
      'staffIds',
      (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
    ),
    total: $checkedConvert(
      'total',
      (v) => Money.fromJson(v as Map<String, dynamic>),
    ),
    payable: $checkedConvert(
      'payable',
      (v) => v == null ? null : Money.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$CustomerAppointmentRowToJson(
  CustomerAppointmentRow instance,
) => <String, dynamic>{
  'appointmentId': instance.appointmentId,
  'branchId': instance.branchId,
  'startUtc': instance.startUtc.toIso8601String(),
  'status': _$AppointmentStatusEnumMap[instance.status]!,
  'displayStatus': _$DisplayStatusEnumMap[instance.displayStatus]!,
  'serviceNames': instance.serviceNames,
  'items': ?instance.items?.map((e) => e.toJson()).toList(),
  'staffNames': instance.staffNames,
  'staffIds': ?instance.staffIds,
  'total': instance.total.toJson(),
  'payable': ?instance.payable?.toJson(),
};

const _$AppointmentStatusEnumMap = {
  AppointmentStatus.draft: 'Draft',
  AppointmentStatus.pendingApproval: 'PendingApproval',
  AppointmentStatus.confirmed: 'Confirmed',
  AppointmentStatus.checkedIn: 'CheckedIn',
  AppointmentStatus.completed: 'Completed',
  AppointmentStatus.cancelled: 'Cancelled',
  AppointmentStatus.noShow: 'NoShow',
  AppointmentStatus.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$DisplayStatusEnumMap = {
  DisplayStatus.pendingApproval: 'PendingApproval',
  DisplayStatus.depositPending: 'DepositPending',
  DisplayStatus.confirmed: 'Confirmed',
  DisplayStatus.checkedIn: 'CheckedIn',
  DisplayStatus.completed: 'Completed',
  DisplayStatus.cancelled: 'Cancelled',
  DisplayStatus.noShow: 'NoShow',
  DisplayStatus.unknownDefaultOpenApi: 'unknown_default_open_api',
};
