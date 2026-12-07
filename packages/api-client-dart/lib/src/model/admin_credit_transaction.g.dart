// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_credit_transaction.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminCreditTransactionCWProxy {
  AdminCreditTransaction id(String id);

  AdminCreditTransaction occurredUtc(DateTime occurredUtc);

  AdminCreditTransaction type(CreditTransactionType type);

  AdminCreditTransaction credits(int credits);

  AdminCreditTransaction balanceAfter(int balanceAfter);

  AdminCreditTransaction note(String? note);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminCreditTransaction(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminCreditTransaction(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminCreditTransaction call({
    String id,
    DateTime occurredUtc,
    CreditTransactionType type,
    int credits,
    int balanceAfter,
    String? note,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminCreditTransaction.copyWith(...)` or call `instanceOfAdminCreditTransaction.copyWith.fieldName(value)` for a single field.
class _$AdminCreditTransactionCWProxyImpl
    implements _$AdminCreditTransactionCWProxy {
  const _$AdminCreditTransactionCWProxyImpl(this._value);

  final AdminCreditTransaction _value;

  @override
  AdminCreditTransaction id(String id) => call(id: id);

  @override
  AdminCreditTransaction occurredUtc(DateTime occurredUtc) =>
      call(occurredUtc: occurredUtc);

  @override
  AdminCreditTransaction type(CreditTransactionType type) => call(type: type);

  @override
  AdminCreditTransaction credits(int credits) => call(credits: credits);

  @override
  AdminCreditTransaction balanceAfter(int balanceAfter) =>
      call(balanceAfter: balanceAfter);

  @override
  AdminCreditTransaction note(String? note) => call(note: note);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminCreditTransaction(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminCreditTransaction(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminCreditTransaction call({
    Object? id = const $CopyWithPlaceholder(),
    Object? occurredUtc = const $CopyWithPlaceholder(),
    Object? type = const $CopyWithPlaceholder(),
    Object? credits = const $CopyWithPlaceholder(),
    Object? balanceAfter = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
  }) {
    return AdminCreditTransaction(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      occurredUtc:
          occurredUtc == const $CopyWithPlaceholder() || occurredUtc == null
          ? _value.occurredUtc
          // ignore: cast_nullable_to_non_nullable
          : occurredUtc as DateTime,
      type: type == const $CopyWithPlaceholder() || type == null
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as CreditTransactionType,
      credits: credits == const $CopyWithPlaceholder() || credits == null
          ? _value.credits
          // ignore: cast_nullable_to_non_nullable
          : credits as int,
      balanceAfter:
          balanceAfter == const $CopyWithPlaceholder() || balanceAfter == null
          ? _value.balanceAfter
          // ignore: cast_nullable_to_non_nullable
          : balanceAfter as int,
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
    );
  }
}

extension $AdminCreditTransactionCopyWith on AdminCreditTransaction {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminCreditTransaction.copyWith(...)` or `instanceOfAdminCreditTransaction.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminCreditTransactionCWProxy get copyWith =>
      _$AdminCreditTransactionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminCreditTransaction _$AdminCreditTransactionFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminCreditTransaction', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'occurredUtc',
      'type',
      'credits',
      'balanceAfter',
      'note',
    ],
  );
  final val = AdminCreditTransaction(
    id: $checkedConvert('id', (v) => v as String),
    occurredUtc: $checkedConvert(
      'occurredUtc',
      (v) => DateTime.parse(v as String),
    ),
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(
        _$CreditTransactionTypeEnumMap,
        v,
        unknownValue: CreditTransactionType.unknownDefaultOpenApi,
      ),
    ),
    credits: $checkedConvert('credits', (v) => (v as num).toInt()),
    balanceAfter: $checkedConvert('balanceAfter', (v) => (v as num).toInt()),
    note: $checkedConvert('note', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$AdminCreditTransactionToJson(
  AdminCreditTransaction instance,
) => <String, dynamic>{
  'id': instance.id,
  'occurredUtc': instance.occurredUtc.toIso8601String(),
  'type': _$CreditTransactionTypeEnumMap[instance.type]!,
  'credits': instance.credits,
  'balanceAfter': instance.balanceAfter,
  'note': instance.note,
};

const _$CreditTransactionTypeEnumMap = {
  CreditTransactionType.purchase: 'Purchase',
  CreditTransactionType.usage: 'Usage',
  CreditTransactionType.trialGift: 'TrialGift',
  CreditTransactionType.grant: 'Grant',
  CreditTransactionType.refund: 'Refund',
  CreditTransactionType.unknownDefaultOpenApi: 'unknown_default_open_api',
};
