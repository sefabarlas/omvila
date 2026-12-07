// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_credit_transaction_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminCreditTransactionPageCWProxy {
  AdminCreditTransactionPage items(List<AdminCreditTransaction> items);

  AdminCreditTransactionPage nextCursor(String? nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminCreditTransactionPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminCreditTransactionPage(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminCreditTransactionPage call({
    List<AdminCreditTransaction> items,
    String? nextCursor,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminCreditTransactionPage.copyWith(...)` or call `instanceOfAdminCreditTransactionPage.copyWith.fieldName(value)` for a single field.
class _$AdminCreditTransactionPageCWProxyImpl
    implements _$AdminCreditTransactionPageCWProxy {
  const _$AdminCreditTransactionPageCWProxyImpl(this._value);

  final AdminCreditTransactionPage _value;

  @override
  AdminCreditTransactionPage items(List<AdminCreditTransaction> items) =>
      call(items: items);

  @override
  AdminCreditTransactionPage nextCursor(String? nextCursor) =>
      call(nextCursor: nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminCreditTransactionPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminCreditTransactionPage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminCreditTransactionPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return AdminCreditTransactionPage(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<AdminCreditTransaction>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $AdminCreditTransactionPageCopyWith on AdminCreditTransactionPage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminCreditTransactionPage.copyWith(...)` or `instanceOfAdminCreditTransactionPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminCreditTransactionPageCWProxy get copyWith =>
      _$AdminCreditTransactionPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminCreditTransactionPage _$AdminCreditTransactionPageFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminCreditTransactionPage', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
  final val = AdminCreditTransactionPage(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map(
            (e) => AdminCreditTransaction.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$AdminCreditTransactionPageToJson(
  AdminCreditTransactionPage instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': instance.nextCursor,
};
