// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_import_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerImportResultCWProxy {
  CustomerImportResult importId(String importId);

  CustomerImportResult status(CustomerImportResultStatusEnum status);

  CustomerImportResult created(int created);

  CustomerImportResult merged(int merged);

  CustomerImportResult skipped(int skipped);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerImportResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerImportResult(...).copyWith(id: 12, name: "My name")
  /// ```
  CustomerImportResult call({
    String importId,
    CustomerImportResultStatusEnum status,
    int created,
    int merged,
    int skipped,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomerImportResult.copyWith(...)` or call `instanceOfCustomerImportResult.copyWith.fieldName(value)` for a single field.
class _$CustomerImportResultCWProxyImpl
    implements _$CustomerImportResultCWProxy {
  const _$CustomerImportResultCWProxyImpl(this._value);

  final CustomerImportResult _value;

  @override
  CustomerImportResult importId(String importId) => call(importId: importId);

  @override
  CustomerImportResult status(CustomerImportResultStatusEnum status) =>
      call(status: status);

  @override
  CustomerImportResult created(int created) => call(created: created);

  @override
  CustomerImportResult merged(int merged) => call(merged: merged);

  @override
  CustomerImportResult skipped(int skipped) => call(skipped: skipped);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerImportResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerImportResult(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CustomerImportResult call({
    Object? importId = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? created = const $CopyWithPlaceholder(),
    Object? merged = const $CopyWithPlaceholder(),
    Object? skipped = const $CopyWithPlaceholder(),
  }) {
    return CustomerImportResult(
      importId: importId == const $CopyWithPlaceholder() || importId == null
          ? _value.importId
          // ignore: cast_nullable_to_non_nullable
          : importId as String,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as CustomerImportResultStatusEnum,
      created: created == const $CopyWithPlaceholder() || created == null
          ? _value.created
          // ignore: cast_nullable_to_non_nullable
          : created as int,
      merged: merged == const $CopyWithPlaceholder() || merged == null
          ? _value.merged
          // ignore: cast_nullable_to_non_nullable
          : merged as int,
      skipped: skipped == const $CopyWithPlaceholder() || skipped == null
          ? _value.skipped
          // ignore: cast_nullable_to_non_nullable
          : skipped as int,
    );
  }
}

extension $CustomerImportResultCopyWith on CustomerImportResult {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomerImportResult.copyWith(...)` or `instanceOfCustomerImportResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerImportResultCWProxy get copyWith =>
      _$CustomerImportResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerImportResult _$CustomerImportResultFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerImportResult', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['importId', 'status', 'created', 'merged', 'skipped'],
  );
  final val = CustomerImportResult(
    importId: $checkedConvert('importId', (v) => v as String),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$CustomerImportResultStatusEnumEnumMap,
        v,
        unknownValue: CustomerImportResultStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    created: $checkedConvert('created', (v) => (v as num).toInt()),
    merged: $checkedConvert('merged', (v) => (v as num).toInt()),
    skipped: $checkedConvert('skipped', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$CustomerImportResultToJson(
  CustomerImportResult instance,
) => <String, dynamic>{
  'importId': instance.importId,
  'status': _$CustomerImportResultStatusEnumEnumMap[instance.status]!,
  'created': instance.created,
  'merged': instance.merged,
  'skipped': instance.skipped,
};

const _$CustomerImportResultStatusEnumEnumMap = {
  CustomerImportResultStatusEnum.committed: 'Committed',
  CustomerImportResultStatusEnum.failed: 'Failed',
  CustomerImportResultStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
