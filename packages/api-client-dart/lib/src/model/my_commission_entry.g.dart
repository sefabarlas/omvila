// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_commission_entry.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MyCommissionEntryCWProxy {
  MyCommissionEntry id(String id);

  MyCommissionEntry type(CommissionEntryType type);

  MyCommissionEntry amountMinor(int amountMinor);

  MyCommissionEntry status(CommissionEntryStatus status);

  MyCommissionEntry occurredUtc(DateTime occurredUtc);

  MyCommissionEntry customerName(String customerName);

  MyCommissionEntry description(String description);

  MyCommissionEntry appointmentId(String? appointmentId);

  MyCommissionEntry customerPackageId(String? customerPackageId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MyCommissionEntry(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MyCommissionEntry(...).copyWith(id: 12, name: "My name")
  /// ```
  MyCommissionEntry call({
    String id,
    CommissionEntryType type,
    int amountMinor,
    CommissionEntryStatus status,
    DateTime occurredUtc,
    String customerName,
    String description,
    String? appointmentId,
    String? customerPackageId,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMyCommissionEntry.copyWith(...)` or call `instanceOfMyCommissionEntry.copyWith.fieldName(value)` for a single field.
class _$MyCommissionEntryCWProxyImpl implements _$MyCommissionEntryCWProxy {
  const _$MyCommissionEntryCWProxyImpl(this._value);

  final MyCommissionEntry _value;

  @override
  MyCommissionEntry id(String id) => call(id: id);

  @override
  MyCommissionEntry type(CommissionEntryType type) => call(type: type);

  @override
  MyCommissionEntry amountMinor(int amountMinor) =>
      call(amountMinor: amountMinor);

  @override
  MyCommissionEntry status(CommissionEntryStatus status) =>
      call(status: status);

  @override
  MyCommissionEntry occurredUtc(DateTime occurredUtc) =>
      call(occurredUtc: occurredUtc);

  @override
  MyCommissionEntry customerName(String customerName) =>
      call(customerName: customerName);

  @override
  MyCommissionEntry description(String description) =>
      call(description: description);

  @override
  MyCommissionEntry appointmentId(String? appointmentId) =>
      call(appointmentId: appointmentId);

  @override
  MyCommissionEntry customerPackageId(String? customerPackageId) =>
      call(customerPackageId: customerPackageId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MyCommissionEntry(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MyCommissionEntry(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MyCommissionEntry call({
    Object? id = const $CopyWithPlaceholder(),
    Object? type = const $CopyWithPlaceholder(),
    Object? amountMinor = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? occurredUtc = const $CopyWithPlaceholder(),
    Object? customerName = const $CopyWithPlaceholder(),
    Object? description = const $CopyWithPlaceholder(),
    Object? appointmentId = const $CopyWithPlaceholder(),
    Object? customerPackageId = const $CopyWithPlaceholder(),
  }) {
    return MyCommissionEntry(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      type: type == const $CopyWithPlaceholder() || type == null
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as CommissionEntryType,
      amountMinor:
          amountMinor == const $CopyWithPlaceholder() || amountMinor == null
          ? _value.amountMinor
          // ignore: cast_nullable_to_non_nullable
          : amountMinor as int,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as CommissionEntryStatus,
      occurredUtc:
          occurredUtc == const $CopyWithPlaceholder() || occurredUtc == null
          ? _value.occurredUtc
          // ignore: cast_nullable_to_non_nullable
          : occurredUtc as DateTime,
      customerName:
          customerName == const $CopyWithPlaceholder() || customerName == null
          ? _value.customerName
          // ignore: cast_nullable_to_non_nullable
          : customerName as String,
      description:
          description == const $CopyWithPlaceholder() || description == null
          ? _value.description
          // ignore: cast_nullable_to_non_nullable
          : description as String,
      appointmentId: appointmentId == const $CopyWithPlaceholder()
          ? _value.appointmentId
          // ignore: cast_nullable_to_non_nullable
          : appointmentId as String?,
      customerPackageId: customerPackageId == const $CopyWithPlaceholder()
          ? _value.customerPackageId
          // ignore: cast_nullable_to_non_nullable
          : customerPackageId as String?,
    );
  }
}

extension $MyCommissionEntryCopyWith on MyCommissionEntry {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMyCommissionEntry.copyWith(...)` or `instanceOfMyCommissionEntry.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MyCommissionEntryCWProxy get copyWith =>
      _$MyCommissionEntryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MyCommissionEntry _$MyCommissionEntryFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MyCommissionEntry', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'type',
          'amountMinor',
          'status',
          'occurredUtc',
          'customerName',
          'description',
        ],
      );
      final val = MyCommissionEntry(
        id: $checkedConvert('id', (v) => v as String),
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(
            _$CommissionEntryTypeEnumMap,
            v,
            unknownValue: CommissionEntryType.unknownDefaultOpenApi,
          ),
        ),
        amountMinor: $checkedConvert('amountMinor', (v) => (v as num).toInt()),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(
            _$CommissionEntryStatusEnumMap,
            v,
            unknownValue: CommissionEntryStatus.unknownDefaultOpenApi,
          ),
        ),
        occurredUtc: $checkedConvert(
          'occurredUtc',
          (v) => DateTime.parse(v as String),
        ),
        customerName: $checkedConvert('customerName', (v) => v as String),
        description: $checkedConvert('description', (v) => v as String),
        appointmentId: $checkedConvert('appointmentId', (v) => v as String?),
        customerPackageId: $checkedConvert(
          'customerPackageId',
          (v) => v as String?,
        ),
      );
      return val;
    });

Map<String, dynamic> _$MyCommissionEntryToJson(MyCommissionEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$CommissionEntryTypeEnumMap[instance.type]!,
      'amountMinor': instance.amountMinor,
      'status': _$CommissionEntryStatusEnumMap[instance.status]!,
      'occurredUtc': instance.occurredUtc.toIso8601String(),
      'customerName': instance.customerName,
      'description': instance.description,
      'appointmentId': ?instance.appointmentId,
      'customerPackageId': ?instance.customerPackageId,
    };

const _$CommissionEntryTypeEnumMap = {
  CommissionEntryType.service: 'Service',
  CommissionEntryType.sale: 'Sale',
  CommissionEntryType.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$CommissionEntryStatusEnumMap = {
  CommissionEntryStatus.accrued: 'Accrued',
  CommissionEntryStatus.approved: 'Approved',
  CommissionEntryStatus.paid: 'Paid',
  CommissionEntryStatus.reversed: 'Reversed',
  CommissionEntryStatus.unknownDefaultOpenApi: 'unknown_default_open_api',
};
