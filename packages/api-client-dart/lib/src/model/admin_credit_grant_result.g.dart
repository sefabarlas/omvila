// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_credit_grant_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminCreditGrantResultCWProxy {
  AdminCreditGrantResult transaction(AdminCreditTransaction transaction);

  AdminCreditGrantResult balance(int balance);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminCreditGrantResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminCreditGrantResult(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminCreditGrantResult call({
    AdminCreditTransaction transaction,
    int balance,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminCreditGrantResult.copyWith(...)` or call `instanceOfAdminCreditGrantResult.copyWith.fieldName(value)` for a single field.
class _$AdminCreditGrantResultCWProxyImpl
    implements _$AdminCreditGrantResultCWProxy {
  const _$AdminCreditGrantResultCWProxyImpl(this._value);

  final AdminCreditGrantResult _value;

  @override
  AdminCreditGrantResult transaction(AdminCreditTransaction transaction) =>
      call(transaction: transaction);

  @override
  AdminCreditGrantResult balance(int balance) => call(balance: balance);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminCreditGrantResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminCreditGrantResult(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminCreditGrantResult call({
    Object? transaction = const $CopyWithPlaceholder(),
    Object? balance = const $CopyWithPlaceholder(),
  }) {
    return AdminCreditGrantResult(
      transaction:
          transaction == const $CopyWithPlaceholder() || transaction == null
          ? _value.transaction
          // ignore: cast_nullable_to_non_nullable
          : transaction as AdminCreditTransaction,
      balance: balance == const $CopyWithPlaceholder() || balance == null
          ? _value.balance
          // ignore: cast_nullable_to_non_nullable
          : balance as int,
    );
  }
}

extension $AdminCreditGrantResultCopyWith on AdminCreditGrantResult {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminCreditGrantResult.copyWith(...)` or `instanceOfAdminCreditGrantResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminCreditGrantResultCWProxy get copyWith =>
      _$AdminCreditGrantResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminCreditGrantResult _$AdminCreditGrantResultFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminCreditGrantResult', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['transaction', 'balance']);
  final val = AdminCreditGrantResult(
    transaction: $checkedConvert(
      'transaction',
      (v) => AdminCreditTransaction.fromJson(v as Map<String, dynamic>),
    ),
    balance: $checkedConvert('balance', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$AdminCreditGrantResultToJson(
  AdminCreditGrantResult instance,
) => <String, dynamic>{
  'transaction': instance.transaction.toJson(),
  'balance': instance.balance,
};
