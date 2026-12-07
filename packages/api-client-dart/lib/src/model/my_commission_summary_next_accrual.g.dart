// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_commission_summary_next_accrual.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MyCommissionSummaryNextAccrualCWProxy {
  MyCommissionSummaryNextAccrual appointmentId(String appointmentId);

  MyCommissionSummaryNextAccrual customerName(String customerName);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MyCommissionSummaryNextAccrual(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MyCommissionSummaryNextAccrual(...).copyWith(id: 12, name: "My name")
  /// ```
  MyCommissionSummaryNextAccrual call({
    String appointmentId,
    String customerName,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMyCommissionSummaryNextAccrual.copyWith(...)` or call `instanceOfMyCommissionSummaryNextAccrual.copyWith.fieldName(value)` for a single field.
class _$MyCommissionSummaryNextAccrualCWProxyImpl
    implements _$MyCommissionSummaryNextAccrualCWProxy {
  const _$MyCommissionSummaryNextAccrualCWProxyImpl(this._value);

  final MyCommissionSummaryNextAccrual _value;

  @override
  MyCommissionSummaryNextAccrual appointmentId(String appointmentId) =>
      call(appointmentId: appointmentId);

  @override
  MyCommissionSummaryNextAccrual customerName(String customerName) =>
      call(customerName: customerName);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MyCommissionSummaryNextAccrual(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MyCommissionSummaryNextAccrual(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MyCommissionSummaryNextAccrual call({
    Object? appointmentId = const $CopyWithPlaceholder(),
    Object? customerName = const $CopyWithPlaceholder(),
  }) {
    return MyCommissionSummaryNextAccrual(
      appointmentId:
          appointmentId == const $CopyWithPlaceholder() || appointmentId == null
          ? _value.appointmentId
          // ignore: cast_nullable_to_non_nullable
          : appointmentId as String,
      customerName:
          customerName == const $CopyWithPlaceholder() || customerName == null
          ? _value.customerName
          // ignore: cast_nullable_to_non_nullable
          : customerName as String,
    );
  }
}

extension $MyCommissionSummaryNextAccrualCopyWith
    on MyCommissionSummaryNextAccrual {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMyCommissionSummaryNextAccrual.copyWith(...)` or `instanceOfMyCommissionSummaryNextAccrual.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MyCommissionSummaryNextAccrualCWProxy get copyWith =>
      _$MyCommissionSummaryNextAccrualCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MyCommissionSummaryNextAccrual _$MyCommissionSummaryNextAccrualFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MyCommissionSummaryNextAccrual', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['appointmentId', 'customerName']);
  final val = MyCommissionSummaryNextAccrual(
    appointmentId: $checkedConvert('appointmentId', (v) => v as String),
    customerName: $checkedConvert('customerName', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$MyCommissionSummaryNextAccrualToJson(
  MyCommissionSummaryNextAccrual instance,
) => <String, dynamic>{
  'appointmentId': instance.appointmentId,
  'customerName': instance.customerName,
};
