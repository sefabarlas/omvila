// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bank_transaction.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BankTransactionCWProxy {
  BankTransaction id(String id);

  BankTransaction valueDate(DateTime valueDate);

  BankTransaction receivedUtc(DateTime? receivedUtc);

  BankTransaction amount(Money amount);

  BankTransaction senderName(String senderName);

  BankTransaction description(String? description);

  BankTransaction bankReference(String bankReference);

  BankTransaction source_(BankTransactionSource_Enum source_);

  BankTransaction matchedNoticeId(String? matchedNoticeId);

  BankTransaction matchedBrandName(String? matchedBrandName);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BankTransaction(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BankTransaction(...).copyWith(id: 12, name: "My name")
  /// ```
  BankTransaction call({
    String id,
    DateTime valueDate,
    DateTime? receivedUtc,
    Money amount,
    String senderName,
    String? description,
    String bankReference,
    BankTransactionSource_Enum source_,
    String? matchedNoticeId,
    String? matchedBrandName,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfBankTransaction.copyWith(...)` or call `instanceOfBankTransaction.copyWith.fieldName(value)` for a single field.
class _$BankTransactionCWProxyImpl implements _$BankTransactionCWProxy {
  const _$BankTransactionCWProxyImpl(this._value);

  final BankTransaction _value;

  @override
  BankTransaction id(String id) => call(id: id);

  @override
  BankTransaction valueDate(DateTime valueDate) => call(valueDate: valueDate);

  @override
  BankTransaction receivedUtc(DateTime? receivedUtc) =>
      call(receivedUtc: receivedUtc);

  @override
  BankTransaction amount(Money amount) => call(amount: amount);

  @override
  BankTransaction senderName(String senderName) => call(senderName: senderName);

  @override
  BankTransaction description(String? description) =>
      call(description: description);

  @override
  BankTransaction bankReference(String bankReference) =>
      call(bankReference: bankReference);

  @override
  BankTransaction source_(BankTransactionSource_Enum source_) =>
      call(source_: source_);

  @override
  BankTransaction matchedNoticeId(String? matchedNoticeId) =>
      call(matchedNoticeId: matchedNoticeId);

  @override
  BankTransaction matchedBrandName(String? matchedBrandName) =>
      call(matchedBrandName: matchedBrandName);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BankTransaction(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BankTransaction(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  BankTransaction call({
    Object? id = const $CopyWithPlaceholder(),
    Object? valueDate = const $CopyWithPlaceholder(),
    Object? receivedUtc = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
    Object? senderName = const $CopyWithPlaceholder(),
    Object? description = const $CopyWithPlaceholder(),
    Object? bankReference = const $CopyWithPlaceholder(),
    Object? source_ = const $CopyWithPlaceholder(),
    Object? matchedNoticeId = const $CopyWithPlaceholder(),
    Object? matchedBrandName = const $CopyWithPlaceholder(),
  }) {
    return BankTransaction(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      valueDate: valueDate == const $CopyWithPlaceholder() || valueDate == null
          ? _value.valueDate
          // ignore: cast_nullable_to_non_nullable
          : valueDate as DateTime,
      receivedUtc: receivedUtc == const $CopyWithPlaceholder()
          ? _value.receivedUtc
          // ignore: cast_nullable_to_non_nullable
          : receivedUtc as DateTime?,
      amount: amount == const $CopyWithPlaceholder() || amount == null
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as Money,
      senderName:
          senderName == const $CopyWithPlaceholder() || senderName == null
          ? _value.senderName
          // ignore: cast_nullable_to_non_nullable
          : senderName as String,
      description: description == const $CopyWithPlaceholder()
          ? _value.description
          // ignore: cast_nullable_to_non_nullable
          : description as String?,
      bankReference:
          bankReference == const $CopyWithPlaceholder() || bankReference == null
          ? _value.bankReference
          // ignore: cast_nullable_to_non_nullable
          : bankReference as String,
      source_: source_ == const $CopyWithPlaceholder() || source_ == null
          ? _value.source_
          // ignore: cast_nullable_to_non_nullable
          : source_ as BankTransactionSource_Enum,
      matchedNoticeId: matchedNoticeId == const $CopyWithPlaceholder()
          ? _value.matchedNoticeId
          // ignore: cast_nullable_to_non_nullable
          : matchedNoticeId as String?,
      matchedBrandName: matchedBrandName == const $CopyWithPlaceholder()
          ? _value.matchedBrandName
          // ignore: cast_nullable_to_non_nullable
          : matchedBrandName as String?,
    );
  }
}

extension $BankTransactionCopyWith on BankTransaction {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfBankTransaction.copyWith(...)` or `instanceOfBankTransaction.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BankTransactionCWProxy get copyWith => _$BankTransactionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BankTransaction _$BankTransactionFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BankTransaction', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'valueDate',
      'receivedUtc',
      'amount',
      'senderName',
      'description',
      'bankReference',
      'source',
      'matchedNoticeId',
      'matchedBrandName',
    ],
  );
  final val = BankTransaction(
    id: $checkedConvert('id', (v) => v as String),
    valueDate: $checkedConvert(
      'valueDate',
      (v) => const DateOnlyConverter().fromJson(v as String),
    ),
    receivedUtc: $checkedConvert(
      'receivedUtc',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    amount: $checkedConvert(
      'amount',
      (v) => Money.fromJson(v as Map<String, dynamic>),
    ),
    senderName: $checkedConvert('senderName', (v) => v as String),
    description: $checkedConvert('description', (v) => v as String?),
    bankReference: $checkedConvert('bankReference', (v) => v as String),
    source_: $checkedConvert(
      'source',
      (v) => $enumDecode(
        _$BankTransactionSource_EnumEnumMap,
        v,
        unknownValue: BankTransactionSource_Enum.unknownDefaultOpenApi,
      ),
    ),
    matchedNoticeId: $checkedConvert('matchedNoticeId', (v) => v as String?),
    matchedBrandName: $checkedConvert('matchedBrandName', (v) => v as String?),
  );
  return val;
}, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$BankTransactionToJson(BankTransaction instance) =>
    <String, dynamic>{
      'id': instance.id,
      'valueDate': const DateOnlyConverter().toJson(instance.valueDate),
      'receivedUtc': instance.receivedUtc?.toIso8601String(),
      'amount': instance.amount.toJson(),
      'senderName': instance.senderName,
      'description': instance.description,
      'bankReference': instance.bankReference,
      'source': _$BankTransactionSource_EnumEnumMap[instance.source_]!,
      'matchedNoticeId': instance.matchedNoticeId,
      'matchedBrandName': instance.matchedBrandName,
    };

const _$BankTransactionSource_EnumEnumMap = {
  BankTransactionSource_Enum.import_: 'Import',
  BankTransactionSource_Enum.manual: 'Manual',
  BankTransactionSource_Enum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
