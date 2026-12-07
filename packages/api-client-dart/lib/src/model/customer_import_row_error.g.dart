// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_import_row_error.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerImportRowErrorCWProxy {
  CustomerImportRowError rowNumber(int rowNumber);

  CustomerImportRowError column(String? column);

  CustomerImportRowError code(CustomerImportRowErrorCodeEnum code);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerImportRowError(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerImportRowError(...).copyWith(id: 12, name: "My name")
  /// ```
  CustomerImportRowError call({
    int rowNumber,
    String? column,
    CustomerImportRowErrorCodeEnum code,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomerImportRowError.copyWith(...)` or call `instanceOfCustomerImportRowError.copyWith.fieldName(value)` for a single field.
class _$CustomerImportRowErrorCWProxyImpl
    implements _$CustomerImportRowErrorCWProxy {
  const _$CustomerImportRowErrorCWProxyImpl(this._value);

  final CustomerImportRowError _value;

  @override
  CustomerImportRowError rowNumber(int rowNumber) => call(rowNumber: rowNumber);

  @override
  CustomerImportRowError column(String? column) => call(column: column);

  @override
  CustomerImportRowError code(CustomerImportRowErrorCodeEnum code) =>
      call(code: code);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerImportRowError(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerImportRowError(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CustomerImportRowError call({
    Object? rowNumber = const $CopyWithPlaceholder(),
    Object? column = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
  }) {
    return CustomerImportRowError(
      rowNumber: rowNumber == const $CopyWithPlaceholder() || rowNumber == null
          ? _value.rowNumber
          // ignore: cast_nullable_to_non_nullable
          : rowNumber as int,
      column: column == const $CopyWithPlaceholder()
          ? _value.column
          // ignore: cast_nullable_to_non_nullable
          : column as String?,
      code: code == const $CopyWithPlaceholder() || code == null
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as CustomerImportRowErrorCodeEnum,
    );
  }
}

extension $CustomerImportRowErrorCopyWith on CustomerImportRowError {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomerImportRowError.copyWith(...)` or `instanceOfCustomerImportRowError.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerImportRowErrorCWProxy get copyWith =>
      _$CustomerImportRowErrorCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerImportRowError _$CustomerImportRowErrorFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerImportRowError', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['rowNumber', 'code']);
  final val = CustomerImportRowError(
    rowNumber: $checkedConvert('rowNumber', (v) => (v as num).toInt()),
    column: $checkedConvert('column', (v) => v as String?),
    code: $checkedConvert(
      'code',
      (v) => $enumDecode(
        _$CustomerImportRowErrorCodeEnumEnumMap,
        v,
        unknownValue: CustomerImportRowErrorCodeEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$CustomerImportRowErrorToJson(
  CustomerImportRowError instance,
) => <String, dynamic>{
  'rowNumber': instance.rowNumber,
  'column': ?instance.column,
  'code': _$CustomerImportRowErrorCodeEnumEnumMap[instance.code]!,
};

const _$CustomerImportRowErrorCodeEnumEnumMap = {
  CustomerImportRowErrorCodeEnum.invalidPhone: 'invalid_phone',
  CustomerImportRowErrorCodeEnum.missingName: 'missing_name',
  CustomerImportRowErrorCodeEnum.duplicateInFile: 'duplicate_in_file',
  CustomerImportRowErrorCodeEnum.tooLong: 'too_long',
  CustomerImportRowErrorCodeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
