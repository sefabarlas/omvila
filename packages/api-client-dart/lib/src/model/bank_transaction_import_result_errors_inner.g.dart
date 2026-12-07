// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bank_transaction_import_result_errors_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BankTransactionImportResultErrorsInnerCWProxy {
  BankTransactionImportResultErrorsInner rowNumber(int rowNumber);

  BankTransactionImportResultErrorsInner column(String column);

  BankTransactionImportResultErrorsInner code(String code);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BankTransactionImportResultErrorsInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BankTransactionImportResultErrorsInner(...).copyWith(id: 12, name: "My name")
  /// ```
  BankTransactionImportResultErrorsInner call({
    int rowNumber,
    String column,
    String code,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfBankTransactionImportResultErrorsInner.copyWith(...)` or call `instanceOfBankTransactionImportResultErrorsInner.copyWith.fieldName(value)` for a single field.
class _$BankTransactionImportResultErrorsInnerCWProxyImpl
    implements _$BankTransactionImportResultErrorsInnerCWProxy {
  const _$BankTransactionImportResultErrorsInnerCWProxyImpl(this._value);

  final BankTransactionImportResultErrorsInner _value;

  @override
  BankTransactionImportResultErrorsInner rowNumber(int rowNumber) =>
      call(rowNumber: rowNumber);

  @override
  BankTransactionImportResultErrorsInner column(String column) =>
      call(column: column);

  @override
  BankTransactionImportResultErrorsInner code(String code) => call(code: code);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BankTransactionImportResultErrorsInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BankTransactionImportResultErrorsInner(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  BankTransactionImportResultErrorsInner call({
    Object? rowNumber = const $CopyWithPlaceholder(),
    Object? column = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
  }) {
    return BankTransactionImportResultErrorsInner(
      rowNumber: rowNumber == const $CopyWithPlaceholder() || rowNumber == null
          ? _value.rowNumber
          // ignore: cast_nullable_to_non_nullable
          : rowNumber as int,
      column: column == const $CopyWithPlaceholder() || column == null
          ? _value.column
          // ignore: cast_nullable_to_non_nullable
          : column as String,
      code: code == const $CopyWithPlaceholder() || code == null
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
    );
  }
}

extension $BankTransactionImportResultErrorsInnerCopyWith
    on BankTransactionImportResultErrorsInner {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfBankTransactionImportResultErrorsInner.copyWith(...)` or `instanceOfBankTransactionImportResultErrorsInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BankTransactionImportResultErrorsInnerCWProxy get copyWith =>
      _$BankTransactionImportResultErrorsInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BankTransactionImportResultErrorsInner
_$BankTransactionImportResultErrorsInnerFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BankTransactionImportResultErrorsInner', json, (
      $checkedConvert,
    ) {
      $checkKeys(json, requiredKeys: const ['rowNumber', 'column', 'code']);
      final val = BankTransactionImportResultErrorsInner(
        rowNumber: $checkedConvert('rowNumber', (v) => (v as num).toInt()),
        column: $checkedConvert('column', (v) => v as String),
        code: $checkedConvert('code', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$BankTransactionImportResultErrorsInnerToJson(
  BankTransactionImportResultErrorsInner instance,
) => <String, dynamic>{
  'rowNumber': instance.rowNumber,
  'column': instance.column,
  'code': instance.code,
};
