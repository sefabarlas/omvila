// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_deletion_request_view.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DataDeletionRequestViewCWProxy {
  DataDeletionRequestView id(String id);

  DataDeletionRequestView brandCustomerId(String? brandCustomerId);

  DataDeletionRequestView customerDisplayName(String customerDisplayName);

  DataDeletionRequestView requestedVia(
    DataDeletionRequestViewRequestedViaEnum requestedVia,
  );

  DataDeletionRequestView requestedUtc(DateTime requestedUtc);

  DataDeletionRequestView dueOn(DateTime dueOn);

  DataDeletionRequestView status(DataDeletionRequestViewStatusEnum status);

  DataDeletionRequestView completedUtc(DateTime? completedUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DataDeletionRequestView(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DataDeletionRequestView(...).copyWith(id: 12, name: "My name")
  /// ```
  DataDeletionRequestView call({
    String id,
    String? brandCustomerId,
    String customerDisplayName,
    DataDeletionRequestViewRequestedViaEnum requestedVia,
    DateTime requestedUtc,
    DateTime dueOn,
    DataDeletionRequestViewStatusEnum status,
    DateTime? completedUtc,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfDataDeletionRequestView.copyWith(...)` or call `instanceOfDataDeletionRequestView.copyWith.fieldName(value)` for a single field.
class _$DataDeletionRequestViewCWProxyImpl
    implements _$DataDeletionRequestViewCWProxy {
  const _$DataDeletionRequestViewCWProxyImpl(this._value);

  final DataDeletionRequestView _value;

  @override
  DataDeletionRequestView id(String id) => call(id: id);

  @override
  DataDeletionRequestView brandCustomerId(String? brandCustomerId) =>
      call(brandCustomerId: brandCustomerId);

  @override
  DataDeletionRequestView customerDisplayName(String customerDisplayName) =>
      call(customerDisplayName: customerDisplayName);

  @override
  DataDeletionRequestView requestedVia(
    DataDeletionRequestViewRequestedViaEnum requestedVia,
  ) => call(requestedVia: requestedVia);

  @override
  DataDeletionRequestView requestedUtc(DateTime requestedUtc) =>
      call(requestedUtc: requestedUtc);

  @override
  DataDeletionRequestView dueOn(DateTime dueOn) => call(dueOn: dueOn);

  @override
  DataDeletionRequestView status(DataDeletionRequestViewStatusEnum status) =>
      call(status: status);

  @override
  DataDeletionRequestView completedUtc(DateTime? completedUtc) =>
      call(completedUtc: completedUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DataDeletionRequestView(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DataDeletionRequestView(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  DataDeletionRequestView call({
    Object? id = const $CopyWithPlaceholder(),
    Object? brandCustomerId = const $CopyWithPlaceholder(),
    Object? customerDisplayName = const $CopyWithPlaceholder(),
    Object? requestedVia = const $CopyWithPlaceholder(),
    Object? requestedUtc = const $CopyWithPlaceholder(),
    Object? dueOn = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? completedUtc = const $CopyWithPlaceholder(),
  }) {
    return DataDeletionRequestView(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      brandCustomerId: brandCustomerId == const $CopyWithPlaceholder()
          ? _value.brandCustomerId
          // ignore: cast_nullable_to_non_nullable
          : brandCustomerId as String?,
      customerDisplayName:
          customerDisplayName == const $CopyWithPlaceholder() ||
              customerDisplayName == null
          ? _value.customerDisplayName
          // ignore: cast_nullable_to_non_nullable
          : customerDisplayName as String,
      requestedVia:
          requestedVia == const $CopyWithPlaceholder() || requestedVia == null
          ? _value.requestedVia
          // ignore: cast_nullable_to_non_nullable
          : requestedVia as DataDeletionRequestViewRequestedViaEnum,
      requestedUtc:
          requestedUtc == const $CopyWithPlaceholder() || requestedUtc == null
          ? _value.requestedUtc
          // ignore: cast_nullable_to_non_nullable
          : requestedUtc as DateTime,
      dueOn: dueOn == const $CopyWithPlaceholder() || dueOn == null
          ? _value.dueOn
          // ignore: cast_nullable_to_non_nullable
          : dueOn as DateTime,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as DataDeletionRequestViewStatusEnum,
      completedUtc: completedUtc == const $CopyWithPlaceholder()
          ? _value.completedUtc
          // ignore: cast_nullable_to_non_nullable
          : completedUtc as DateTime?,
    );
  }
}

extension $DataDeletionRequestViewCopyWith on DataDeletionRequestView {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfDataDeletionRequestView.copyWith(...)` or `instanceOfDataDeletionRequestView.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DataDeletionRequestViewCWProxy get copyWith =>
      _$DataDeletionRequestViewCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DataDeletionRequestView _$DataDeletionRequestViewFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DataDeletionRequestView', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'customerDisplayName',
      'requestedVia',
      'requestedUtc',
      'dueOn',
      'status',
    ],
  );
  final val = DataDeletionRequestView(
    id: $checkedConvert('id', (v) => v as String),
    brandCustomerId: $checkedConvert('brandCustomerId', (v) => v as String?),
    customerDisplayName: $checkedConvert(
      'customerDisplayName',
      (v) => v as String,
    ),
    requestedVia: $checkedConvert(
      'requestedVia',
      (v) => $enumDecode(
        _$DataDeletionRequestViewRequestedViaEnumEnumMap,
        v,
        unknownValue:
            DataDeletionRequestViewRequestedViaEnum.unknownDefaultOpenApi,
      ),
    ),
    requestedUtc: $checkedConvert(
      'requestedUtc',
      (v) => DateTime.parse(v as String),
    ),
    dueOn: $checkedConvert(
      'dueOn',
      (v) => const DateOnlyConverter().fromJson(v as String),
    ),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$DataDeletionRequestViewStatusEnumEnumMap,
        v,
        unknownValue: DataDeletionRequestViewStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    completedUtc: $checkedConvert(
      'completedUtc',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$DataDeletionRequestViewToJson(
  DataDeletionRequestView instance,
) => <String, dynamic>{
  'id': instance.id,
  'brandCustomerId': ?instance.brandCustomerId,
  'customerDisplayName': instance.customerDisplayName,
  'requestedVia':
      _$DataDeletionRequestViewRequestedViaEnumEnumMap[instance.requestedVia]!,
  'requestedUtc': instance.requestedUtc.toIso8601String(),
  'dueOn': const DateOnlyConverter().toJson(instance.dueOn),
  'status': _$DataDeletionRequestViewStatusEnumEnumMap[instance.status]!,
  'completedUtc': ?instance.completedUtc?.toIso8601String(),
};

const _$DataDeletionRequestViewRequestedViaEnumEnumMap = {
  DataDeletionRequestViewRequestedViaEnum.customerApp: 'CustomerApp',
  DataDeletionRequestViewRequestedViaEnum.panel: 'Panel',
  DataDeletionRequestViewRequestedViaEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$DataDeletionRequestViewStatusEnumEnumMap = {
  DataDeletionRequestViewStatusEnum.pending: 'Pending',
  DataDeletionRequestViewStatusEnum.completed: 'Completed',
  DataDeletionRequestViewStatusEnum.rejected: 'Rejected',
  DataDeletionRequestViewStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
