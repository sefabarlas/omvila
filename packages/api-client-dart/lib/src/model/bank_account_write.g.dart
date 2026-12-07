// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bank_account_write.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BankAccountWriteCWProxy {
  BankAccountWrite accountHolderName(String accountHolderName);

  BankAccountWrite bankName(String bankName);

  BankAccountWrite iban(String? iban);

  BankAccountWrite transferCodePrefix(String transferCodePrefix);

  BankAccountWrite transferWindowMinutes(
    BankAccountWriteTransferWindowMinutesEnum transferWindowMinutes,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BankAccountWrite(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BankAccountWrite(...).copyWith(id: 12, name: "My name")
  /// ```
  BankAccountWrite call({
    String accountHolderName,
    String bankName,
    String? iban,
    String transferCodePrefix,
    BankAccountWriteTransferWindowMinutesEnum transferWindowMinutes,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfBankAccountWrite.copyWith(...)` or call `instanceOfBankAccountWrite.copyWith.fieldName(value)` for a single field.
class _$BankAccountWriteCWProxyImpl implements _$BankAccountWriteCWProxy {
  const _$BankAccountWriteCWProxyImpl(this._value);

  final BankAccountWrite _value;

  @override
  BankAccountWrite accountHolderName(String accountHolderName) =>
      call(accountHolderName: accountHolderName);

  @override
  BankAccountWrite bankName(String bankName) => call(bankName: bankName);

  @override
  BankAccountWrite iban(String? iban) => call(iban: iban);

  @override
  BankAccountWrite transferCodePrefix(String transferCodePrefix) =>
      call(transferCodePrefix: transferCodePrefix);

  @override
  BankAccountWrite transferWindowMinutes(
    BankAccountWriteTransferWindowMinutesEnum transferWindowMinutes,
  ) => call(transferWindowMinutes: transferWindowMinutes);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BankAccountWrite(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BankAccountWrite(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  BankAccountWrite call({
    Object? accountHolderName = const $CopyWithPlaceholder(),
    Object? bankName = const $CopyWithPlaceholder(),
    Object? iban = const $CopyWithPlaceholder(),
    Object? transferCodePrefix = const $CopyWithPlaceholder(),
    Object? transferWindowMinutes = const $CopyWithPlaceholder(),
  }) {
    return BankAccountWrite(
      accountHolderName:
          accountHolderName == const $CopyWithPlaceholder() ||
              accountHolderName == null
          ? _value.accountHolderName
          // ignore: cast_nullable_to_non_nullable
          : accountHolderName as String,
      bankName: bankName == const $CopyWithPlaceholder() || bankName == null
          ? _value.bankName
          // ignore: cast_nullable_to_non_nullable
          : bankName as String,
      iban: iban == const $CopyWithPlaceholder()
          ? _value.iban
          // ignore: cast_nullable_to_non_nullable
          : iban as String?,
      transferCodePrefix:
          transferCodePrefix == const $CopyWithPlaceholder() ||
              transferCodePrefix == null
          ? _value.transferCodePrefix
          // ignore: cast_nullable_to_non_nullable
          : transferCodePrefix as String,
      transferWindowMinutes:
          transferWindowMinutes == const $CopyWithPlaceholder() ||
              transferWindowMinutes == null
          ? _value.transferWindowMinutes
          // ignore: cast_nullable_to_non_nullable
          : transferWindowMinutes as BankAccountWriteTransferWindowMinutesEnum,
    );
  }
}

extension $BankAccountWriteCopyWith on BankAccountWrite {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfBankAccountWrite.copyWith(...)` or `instanceOfBankAccountWrite.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BankAccountWriteCWProxy get copyWith => _$BankAccountWriteCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BankAccountWrite _$BankAccountWriteFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BankAccountWrite', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'accountHolderName',
          'bankName',
          'transferCodePrefix',
          'transferWindowMinutes',
        ],
      );
      final val = BankAccountWrite(
        accountHolderName: $checkedConvert(
          'accountHolderName',
          (v) => v as String,
        ),
        bankName: $checkedConvert('bankName', (v) => v as String),
        iban: $checkedConvert('iban', (v) => v as String?),
        transferCodePrefix: $checkedConvert(
          'transferCodePrefix',
          (v) => v as String,
        ),
        transferWindowMinutes: $checkedConvert(
          'transferWindowMinutes',
          (v) => $enumDecode(
            _$BankAccountWriteTransferWindowMinutesEnumEnumMap,
            v,
            unknownValue:
                BankAccountWriteTransferWindowMinutesEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$BankAccountWriteToJson(BankAccountWrite instance) =>
    <String, dynamic>{
      'accountHolderName': instance.accountHolderName,
      'bankName': instance.bankName,
      'iban': ?instance.iban,
      'transferCodePrefix': instance.transferCodePrefix,
      'transferWindowMinutes':
          _$BankAccountWriteTransferWindowMinutesEnumEnumMap[instance
              .transferWindowMinutes]!,
    };

const _$BankAccountWriteTransferWindowMinutesEnumEnumMap = {
  BankAccountWriteTransferWindowMinutesEnum.number60: 60,
  BankAccountWriteTransferWindowMinutesEnum.number120: 120,
  BankAccountWriteTransferWindowMinutesEnum.number240: 240,
  BankAccountWriteTransferWindowMinutesEnum.unknownDefaultOpenApi: 11184809,
};
