// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'deposit_instructions.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DepositInstructionsCWProxy {
  DepositInstructions accountHolderName(String accountHolderName);

  DepositInstructions bankName(String? bankName);

  DepositInstructions iban(String iban);

  DepositInstructions amount(Money amount);

  DepositInstructions transferCode(String transferCode);

  DepositInstructions dueUtc(DateTime dueUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DepositInstructions(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DepositInstructions(...).copyWith(id: 12, name: "My name")
  /// ```
  DepositInstructions call({
    String accountHolderName,
    String? bankName,
    String iban,
    Money amount,
    String transferCode,
    DateTime dueUtc,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfDepositInstructions.copyWith(...)` or call `instanceOfDepositInstructions.copyWith.fieldName(value)` for a single field.
class _$DepositInstructionsCWProxyImpl implements _$DepositInstructionsCWProxy {
  const _$DepositInstructionsCWProxyImpl(this._value);

  final DepositInstructions _value;

  @override
  DepositInstructions accountHolderName(String accountHolderName) =>
      call(accountHolderName: accountHolderName);

  @override
  DepositInstructions bankName(String? bankName) => call(bankName: bankName);

  @override
  DepositInstructions iban(String iban) => call(iban: iban);

  @override
  DepositInstructions amount(Money amount) => call(amount: amount);

  @override
  DepositInstructions transferCode(String transferCode) =>
      call(transferCode: transferCode);

  @override
  DepositInstructions dueUtc(DateTime dueUtc) => call(dueUtc: dueUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DepositInstructions(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DepositInstructions(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  DepositInstructions call({
    Object? accountHolderName = const $CopyWithPlaceholder(),
    Object? bankName = const $CopyWithPlaceholder(),
    Object? iban = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
    Object? transferCode = const $CopyWithPlaceholder(),
    Object? dueUtc = const $CopyWithPlaceholder(),
  }) {
    return DepositInstructions(
      accountHolderName:
          accountHolderName == const $CopyWithPlaceholder() ||
              accountHolderName == null
          ? _value.accountHolderName
          // ignore: cast_nullable_to_non_nullable
          : accountHolderName as String,
      bankName: bankName == const $CopyWithPlaceholder()
          ? _value.bankName
          // ignore: cast_nullable_to_non_nullable
          : bankName as String?,
      iban: iban == const $CopyWithPlaceholder() || iban == null
          ? _value.iban
          // ignore: cast_nullable_to_non_nullable
          : iban as String,
      amount: amount == const $CopyWithPlaceholder() || amount == null
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as Money,
      transferCode:
          transferCode == const $CopyWithPlaceholder() || transferCode == null
          ? _value.transferCode
          // ignore: cast_nullable_to_non_nullable
          : transferCode as String,
      dueUtc: dueUtc == const $CopyWithPlaceholder() || dueUtc == null
          ? _value.dueUtc
          // ignore: cast_nullable_to_non_nullable
          : dueUtc as DateTime,
    );
  }
}

extension $DepositInstructionsCopyWith on DepositInstructions {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfDepositInstructions.copyWith(...)` or `instanceOfDepositInstructions.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DepositInstructionsCWProxy get copyWith =>
      _$DepositInstructionsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DepositInstructions _$DepositInstructionsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DepositInstructions', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'accountHolderName',
          'iban',
          'amount',
          'transferCode',
          'dueUtc',
        ],
      );
      final val = DepositInstructions(
        accountHolderName: $checkedConvert(
          'accountHolderName',
          (v) => v as String,
        ),
        bankName: $checkedConvert('bankName', (v) => v as String?),
        iban: $checkedConvert('iban', (v) => v as String),
        amount: $checkedConvert(
          'amount',
          (v) => Money.fromJson(v as Map<String, dynamic>),
        ),
        transferCode: $checkedConvert('transferCode', (v) => v as String),
        dueUtc: $checkedConvert('dueUtc', (v) => DateTime.parse(v as String)),
      );
      return val;
    });

Map<String, dynamic> _$DepositInstructionsToJson(
  DepositInstructions instance,
) => <String, dynamic>{
  'accountHolderName': instance.accountHolderName,
  'bankName': ?instance.bankName,
  'iban': instance.iban,
  'amount': instance.amount.toJson(),
  'transferCode': instance.transferCode,
  'dueUtc': instance.dueUtc.toIso8601String(),
};
