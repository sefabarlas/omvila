// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'omvila_bank_account.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OmvilaBankAccountCWProxy {
  OmvilaBankAccount accountHolderName(String accountHolderName);

  OmvilaBankAccount iban(String iban);

  OmvilaBankAccount bankName(String? bankName);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OmvilaBankAccount(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OmvilaBankAccount(...).copyWith(id: 12, name: "My name")
  /// ```
  OmvilaBankAccount call({
    String accountHolderName,
    String iban,
    String? bankName,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfOmvilaBankAccount.copyWith(...)` or call `instanceOfOmvilaBankAccount.copyWith.fieldName(value)` for a single field.
class _$OmvilaBankAccountCWProxyImpl implements _$OmvilaBankAccountCWProxy {
  const _$OmvilaBankAccountCWProxyImpl(this._value);

  final OmvilaBankAccount _value;

  @override
  OmvilaBankAccount accountHolderName(String accountHolderName) =>
      call(accountHolderName: accountHolderName);

  @override
  OmvilaBankAccount iban(String iban) => call(iban: iban);

  @override
  OmvilaBankAccount bankName(String? bankName) => call(bankName: bankName);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OmvilaBankAccount(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OmvilaBankAccount(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  OmvilaBankAccount call({
    Object? accountHolderName = const $CopyWithPlaceholder(),
    Object? iban = const $CopyWithPlaceholder(),
    Object? bankName = const $CopyWithPlaceholder(),
  }) {
    return OmvilaBankAccount(
      accountHolderName:
          accountHolderName == const $CopyWithPlaceholder() ||
              accountHolderName == null
          ? _value.accountHolderName
          // ignore: cast_nullable_to_non_nullable
          : accountHolderName as String,
      iban: iban == const $CopyWithPlaceholder() || iban == null
          ? _value.iban
          // ignore: cast_nullable_to_non_nullable
          : iban as String,
      bankName: bankName == const $CopyWithPlaceholder()
          ? _value.bankName
          // ignore: cast_nullable_to_non_nullable
          : bankName as String?,
    );
  }
}

extension $OmvilaBankAccountCopyWith on OmvilaBankAccount {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfOmvilaBankAccount.copyWith(...)` or `instanceOfOmvilaBankAccount.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OmvilaBankAccountCWProxy get copyWith =>
      _$OmvilaBankAccountCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OmvilaBankAccount _$OmvilaBankAccountFromJson(Map<String, dynamic> json) =>
    $checkedCreate('OmvilaBankAccount', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['accountHolderName', 'iban']);
      final val = OmvilaBankAccount(
        accountHolderName: $checkedConvert(
          'accountHolderName',
          (v) => v as String,
        ),
        iban: $checkedConvert('iban', (v) => v as String),
        bankName: $checkedConvert('bankName', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$OmvilaBankAccountToJson(OmvilaBankAccount instance) =>
    <String, dynamic>{
      'accountHolderName': instance.accountHolderName,
      'iban': instance.iban,
      'bankName': ?instance.bankName,
    };
