// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_invoice_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SubscriptionInvoicePageCWProxy {
  SubscriptionInvoicePage items(List<SubscriptionInvoice> items);

  SubscriptionInvoicePage nextCursor(String? nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SubscriptionInvoicePage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SubscriptionInvoicePage(...).copyWith(id: 12, name: "My name")
  /// ```
  SubscriptionInvoicePage call({
    List<SubscriptionInvoice> items,
    String? nextCursor,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfSubscriptionInvoicePage.copyWith(...)` or call `instanceOfSubscriptionInvoicePage.copyWith.fieldName(value)` for a single field.
class _$SubscriptionInvoicePageCWProxyImpl
    implements _$SubscriptionInvoicePageCWProxy {
  const _$SubscriptionInvoicePageCWProxyImpl(this._value);

  final SubscriptionInvoicePage _value;

  @override
  SubscriptionInvoicePage items(List<SubscriptionInvoice> items) =>
      call(items: items);

  @override
  SubscriptionInvoicePage nextCursor(String? nextCursor) =>
      call(nextCursor: nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SubscriptionInvoicePage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SubscriptionInvoicePage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  SubscriptionInvoicePage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return SubscriptionInvoicePage(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<SubscriptionInvoice>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $SubscriptionInvoicePageCopyWith on SubscriptionInvoicePage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfSubscriptionInvoicePage.copyWith(...)` or `instanceOfSubscriptionInvoicePage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SubscriptionInvoicePageCWProxy get copyWith =>
      _$SubscriptionInvoicePageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubscriptionInvoicePage _$SubscriptionInvoicePageFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SubscriptionInvoicePage', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
  final val = SubscriptionInvoicePage(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map((e) => SubscriptionInvoice.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$SubscriptionInvoicePageToJson(
  SubscriptionInvoicePage instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': instance.nextCursor,
};
