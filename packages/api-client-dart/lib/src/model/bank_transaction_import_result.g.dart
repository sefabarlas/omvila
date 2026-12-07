// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bank_transaction_import_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BankTransactionImportResultCWProxy {
  BankTransactionImportResult dryRun(bool dryRun);

  BankTransactionImportResult fileName(String fileName);

  BankTransactionImportResult totalRows(int totalRows);

  BankTransactionImportResult imported(int imported);

  BankTransactionImportResult duplicates(int duplicates);

  BankTransactionImportResult skippedOutgoing(int skippedOutgoing);

  BankTransactionImportResult invalidRows(int invalidRows);

  BankTransactionImportResult errors(
    List<BankTransactionImportResultErrorsInner> errors,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BankTransactionImportResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BankTransactionImportResult(...).copyWith(id: 12, name: "My name")
  /// ```
  BankTransactionImportResult call({
    bool dryRun,
    String fileName,
    int totalRows,
    int imported,
    int duplicates,
    int skippedOutgoing,
    int invalidRows,
    List<BankTransactionImportResultErrorsInner> errors,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfBankTransactionImportResult.copyWith(...)` or call `instanceOfBankTransactionImportResult.copyWith.fieldName(value)` for a single field.
class _$BankTransactionImportResultCWProxyImpl
    implements _$BankTransactionImportResultCWProxy {
  const _$BankTransactionImportResultCWProxyImpl(this._value);

  final BankTransactionImportResult _value;

  @override
  BankTransactionImportResult dryRun(bool dryRun) => call(dryRun: dryRun);

  @override
  BankTransactionImportResult fileName(String fileName) =>
      call(fileName: fileName);

  @override
  BankTransactionImportResult totalRows(int totalRows) =>
      call(totalRows: totalRows);

  @override
  BankTransactionImportResult imported(int imported) =>
      call(imported: imported);

  @override
  BankTransactionImportResult duplicates(int duplicates) =>
      call(duplicates: duplicates);

  @override
  BankTransactionImportResult skippedOutgoing(int skippedOutgoing) =>
      call(skippedOutgoing: skippedOutgoing);

  @override
  BankTransactionImportResult invalidRows(int invalidRows) =>
      call(invalidRows: invalidRows);

  @override
  BankTransactionImportResult errors(
    List<BankTransactionImportResultErrorsInner> errors,
  ) => call(errors: errors);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BankTransactionImportResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BankTransactionImportResult(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  BankTransactionImportResult call({
    Object? dryRun = const $CopyWithPlaceholder(),
    Object? fileName = const $CopyWithPlaceholder(),
    Object? totalRows = const $CopyWithPlaceholder(),
    Object? imported = const $CopyWithPlaceholder(),
    Object? duplicates = const $CopyWithPlaceholder(),
    Object? skippedOutgoing = const $CopyWithPlaceholder(),
    Object? invalidRows = const $CopyWithPlaceholder(),
    Object? errors = const $CopyWithPlaceholder(),
  }) {
    return BankTransactionImportResult(
      dryRun: dryRun == const $CopyWithPlaceholder() || dryRun == null
          ? _value.dryRun
          // ignore: cast_nullable_to_non_nullable
          : dryRun as bool,
      fileName: fileName == const $CopyWithPlaceholder() || fileName == null
          ? _value.fileName
          // ignore: cast_nullable_to_non_nullable
          : fileName as String,
      totalRows: totalRows == const $CopyWithPlaceholder() || totalRows == null
          ? _value.totalRows
          // ignore: cast_nullable_to_non_nullable
          : totalRows as int,
      imported: imported == const $CopyWithPlaceholder() || imported == null
          ? _value.imported
          // ignore: cast_nullable_to_non_nullable
          : imported as int,
      duplicates:
          duplicates == const $CopyWithPlaceholder() || duplicates == null
          ? _value.duplicates
          // ignore: cast_nullable_to_non_nullable
          : duplicates as int,
      skippedOutgoing:
          skippedOutgoing == const $CopyWithPlaceholder() ||
              skippedOutgoing == null
          ? _value.skippedOutgoing
          // ignore: cast_nullable_to_non_nullable
          : skippedOutgoing as int,
      invalidRows:
          invalidRows == const $CopyWithPlaceholder() || invalidRows == null
          ? _value.invalidRows
          // ignore: cast_nullable_to_non_nullable
          : invalidRows as int,
      errors: errors == const $CopyWithPlaceholder() || errors == null
          ? _value.errors
          // ignore: cast_nullable_to_non_nullable
          : errors as List<BankTransactionImportResultErrorsInner>,
    );
  }
}

extension $BankTransactionImportResultCopyWith on BankTransactionImportResult {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfBankTransactionImportResult.copyWith(...)` or `instanceOfBankTransactionImportResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BankTransactionImportResultCWProxy get copyWith =>
      _$BankTransactionImportResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BankTransactionImportResult _$BankTransactionImportResultFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BankTransactionImportResult', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'dryRun',
      'fileName',
      'totalRows',
      'imported',
      'duplicates',
      'skippedOutgoing',
      'invalidRows',
      'errors',
    ],
  );
  final val = BankTransactionImportResult(
    dryRun: $checkedConvert('dryRun', (v) => v as bool),
    fileName: $checkedConvert('fileName', (v) => v as String),
    totalRows: $checkedConvert('totalRows', (v) => (v as num).toInt()),
    imported: $checkedConvert('imported', (v) => (v as num).toInt()),
    duplicates: $checkedConvert('duplicates', (v) => (v as num).toInt()),
    skippedOutgoing: $checkedConvert(
      'skippedOutgoing',
      (v) => (v as num).toInt(),
    ),
    invalidRows: $checkedConvert('invalidRows', (v) => (v as num).toInt()),
    errors: $checkedConvert(
      'errors',
      (v) => (v as List<dynamic>)
          .map(
            (e) => BankTransactionImportResultErrorsInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$BankTransactionImportResultToJson(
  BankTransactionImportResult instance,
) => <String, dynamic>{
  'dryRun': instance.dryRun,
  'fileName': instance.fileName,
  'totalRows': instance.totalRows,
  'imported': instance.imported,
  'duplicates': instance.duplicates,
  'skippedOutgoing': instance.skippedOutgoing,
  'invalidRows': instance.invalidRows,
  'errors': instance.errors.map((e) => e.toJson()).toList(),
};
