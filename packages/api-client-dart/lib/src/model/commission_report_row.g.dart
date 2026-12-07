// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'commission_report_row.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CommissionReportRowCWProxy {
  CommissionReportRow staffId(String staffId);

  CommissionReportRow staffName(String staffName);

  CommissionReportRow appointmentCount(int appointmentCount);

  CommissionReportRow serviceRevenueMinor(int serviceRevenueMinor);

  CommissionReportRow serviceCommissionPercent(num? serviceCommissionPercent);

  CommissionReportRow serviceCommissionMinor(int serviceCommissionMinor);

  CommissionReportRow saleCommissionMinor(int saleCommissionMinor);

  CommissionReportRow totalCommissionMinor(int totalCommissionMinor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CommissionReportRow(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CommissionReportRow(...).copyWith(id: 12, name: "My name")
  /// ```
  CommissionReportRow call({
    String staffId,
    String staffName,
    int appointmentCount,
    int serviceRevenueMinor,
    num? serviceCommissionPercent,
    int serviceCommissionMinor,
    int saleCommissionMinor,
    int totalCommissionMinor,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCommissionReportRow.copyWith(...)` or call `instanceOfCommissionReportRow.copyWith.fieldName(value)` for a single field.
class _$CommissionReportRowCWProxyImpl implements _$CommissionReportRowCWProxy {
  const _$CommissionReportRowCWProxyImpl(this._value);

  final CommissionReportRow _value;

  @override
  CommissionReportRow staffId(String staffId) => call(staffId: staffId);

  @override
  CommissionReportRow staffName(String staffName) => call(staffName: staffName);

  @override
  CommissionReportRow appointmentCount(int appointmentCount) =>
      call(appointmentCount: appointmentCount);

  @override
  CommissionReportRow serviceRevenueMinor(int serviceRevenueMinor) =>
      call(serviceRevenueMinor: serviceRevenueMinor);

  @override
  CommissionReportRow serviceCommissionPercent(num? serviceCommissionPercent) =>
      call(serviceCommissionPercent: serviceCommissionPercent);

  @override
  CommissionReportRow serviceCommissionMinor(int serviceCommissionMinor) =>
      call(serviceCommissionMinor: serviceCommissionMinor);

  @override
  CommissionReportRow saleCommissionMinor(int saleCommissionMinor) =>
      call(saleCommissionMinor: saleCommissionMinor);

  @override
  CommissionReportRow totalCommissionMinor(int totalCommissionMinor) =>
      call(totalCommissionMinor: totalCommissionMinor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CommissionReportRow(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CommissionReportRow(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CommissionReportRow call({
    Object? staffId = const $CopyWithPlaceholder(),
    Object? staffName = const $CopyWithPlaceholder(),
    Object? appointmentCount = const $CopyWithPlaceholder(),
    Object? serviceRevenueMinor = const $CopyWithPlaceholder(),
    Object? serviceCommissionPercent = const $CopyWithPlaceholder(),
    Object? serviceCommissionMinor = const $CopyWithPlaceholder(),
    Object? saleCommissionMinor = const $CopyWithPlaceholder(),
    Object? totalCommissionMinor = const $CopyWithPlaceholder(),
  }) {
    return CommissionReportRow(
      staffId: staffId == const $CopyWithPlaceholder() || staffId == null
          ? _value.staffId
          // ignore: cast_nullable_to_non_nullable
          : staffId as String,
      staffName: staffName == const $CopyWithPlaceholder() || staffName == null
          ? _value.staffName
          // ignore: cast_nullable_to_non_nullable
          : staffName as String,
      appointmentCount:
          appointmentCount == const $CopyWithPlaceholder() ||
              appointmentCount == null
          ? _value.appointmentCount
          // ignore: cast_nullable_to_non_nullable
          : appointmentCount as int,
      serviceRevenueMinor:
          serviceRevenueMinor == const $CopyWithPlaceholder() ||
              serviceRevenueMinor == null
          ? _value.serviceRevenueMinor
          // ignore: cast_nullable_to_non_nullable
          : serviceRevenueMinor as int,
      serviceCommissionPercent:
          serviceCommissionPercent == const $CopyWithPlaceholder()
          ? _value.serviceCommissionPercent
          // ignore: cast_nullable_to_non_nullable
          : serviceCommissionPercent as num?,
      serviceCommissionMinor:
          serviceCommissionMinor == const $CopyWithPlaceholder() ||
              serviceCommissionMinor == null
          ? _value.serviceCommissionMinor
          // ignore: cast_nullable_to_non_nullable
          : serviceCommissionMinor as int,
      saleCommissionMinor:
          saleCommissionMinor == const $CopyWithPlaceholder() ||
              saleCommissionMinor == null
          ? _value.saleCommissionMinor
          // ignore: cast_nullable_to_non_nullable
          : saleCommissionMinor as int,
      totalCommissionMinor:
          totalCommissionMinor == const $CopyWithPlaceholder() ||
              totalCommissionMinor == null
          ? _value.totalCommissionMinor
          // ignore: cast_nullable_to_non_nullable
          : totalCommissionMinor as int,
    );
  }
}

extension $CommissionReportRowCopyWith on CommissionReportRow {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCommissionReportRow.copyWith(...)` or `instanceOfCommissionReportRow.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CommissionReportRowCWProxy get copyWith =>
      _$CommissionReportRowCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CommissionReportRow _$CommissionReportRowFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CommissionReportRow', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'staffId',
          'staffName',
          'appointmentCount',
          'serviceRevenueMinor',
          'serviceCommissionPercent',
          'serviceCommissionMinor',
          'saleCommissionMinor',
          'totalCommissionMinor',
        ],
      );
      final val = CommissionReportRow(
        staffId: $checkedConvert('staffId', (v) => v as String),
        staffName: $checkedConvert('staffName', (v) => v as String),
        appointmentCount: $checkedConvert(
          'appointmentCount',
          (v) => (v as num).toInt(),
        ),
        serviceRevenueMinor: $checkedConvert(
          'serviceRevenueMinor',
          (v) => (v as num).toInt(),
        ),
        serviceCommissionPercent: $checkedConvert(
          'serviceCommissionPercent',
          (v) => v as num?,
        ),
        serviceCommissionMinor: $checkedConvert(
          'serviceCommissionMinor',
          (v) => (v as num).toInt(),
        ),
        saleCommissionMinor: $checkedConvert(
          'saleCommissionMinor',
          (v) => (v as num).toInt(),
        ),
        totalCommissionMinor: $checkedConvert(
          'totalCommissionMinor',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CommissionReportRowToJson(
  CommissionReportRow instance,
) => <String, dynamic>{
  'staffId': instance.staffId,
  'staffName': instance.staffName,
  'appointmentCount': instance.appointmentCount,
  'serviceRevenueMinor': instance.serviceRevenueMinor,
  'serviceCommissionPercent': instance.serviceCommissionPercent,
  'serviceCommissionMinor': instance.serviceCommissionMinor,
  'saleCommissionMinor': instance.saleCommissionMinor,
  'totalCommissionMinor': instance.totalCommissionMinor,
};
