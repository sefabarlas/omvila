// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bank_transaction_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BankTransactionPageCWProxy {
  BankTransactionPage items(List<BankTransaction> items);

  BankTransactionPage nextCursor(String? nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BankTransactionPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BankTransactionPage(...).copyWith(id: 12, name: "My name")
  /// ```
  BankTransactionPage call({List<BankTransaction> items, String? nextCursor});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfBankTransactionPage.copyWith(...)` or call `instanceOfBankTransactionPage.copyWith.fieldName(value)` for a single field.
class _$BankTransactionPageCWProxyImpl implements _$BankTransactionPageCWProxy {
  const _$BankTransactionPageCWProxyImpl(this._value);

  final BankTransactionPage _value;

  @override
  BankTransactionPage items(List<BankTransaction> items) => call(items: items);

  @override
  BankTransactionPage nextCursor(String? nextCursor) =>
      call(nextCursor: nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BankTransactionPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BankTransactionPage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  BankTransactionPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return BankTransactionPage(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<BankTransaction>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $BankTransactionPageCopyWith on BankTransactionPage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfBankTransactionPage.copyWith(...)` or `instanceOfBankTransactionPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BankTransactionPageCWProxy get copyWith =>
      _$BankTransactionPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BankTransactionPage _$BankTransactionPageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BankTransactionPage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
      final val = BankTransactionPage(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => BankTransaction.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$BankTransactionPageToJson(
  BankTransactionPage instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': instance.nextCursor,
};
