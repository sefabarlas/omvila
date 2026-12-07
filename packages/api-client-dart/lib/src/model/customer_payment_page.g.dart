// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_payment_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerPaymentPageCWProxy {
  CustomerPaymentPage items(List<PaymentView> items);

  CustomerPaymentPage nextCursor(String? nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerPaymentPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerPaymentPage(...).copyWith(id: 12, name: "My name")
  /// ```
  CustomerPaymentPage call({List<PaymentView> items, String? nextCursor});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomerPaymentPage.copyWith(...)` or call `instanceOfCustomerPaymentPage.copyWith.fieldName(value)` for a single field.
class _$CustomerPaymentPageCWProxyImpl implements _$CustomerPaymentPageCWProxy {
  const _$CustomerPaymentPageCWProxyImpl(this._value);

  final CustomerPaymentPage _value;

  @override
  CustomerPaymentPage items(List<PaymentView> items) => call(items: items);

  @override
  CustomerPaymentPage nextCursor(String? nextCursor) =>
      call(nextCursor: nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerPaymentPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerPaymentPage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CustomerPaymentPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return CustomerPaymentPage(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<PaymentView>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $CustomerPaymentPageCopyWith on CustomerPaymentPage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomerPaymentPage.copyWith(...)` or `instanceOfCustomerPaymentPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerPaymentPageCWProxy get copyWith =>
      _$CustomerPaymentPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerPaymentPage _$CustomerPaymentPageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CustomerPaymentPage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
      final val = CustomerPaymentPage(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => PaymentView.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CustomerPaymentPageToJson(
  CustomerPaymentPage instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': instance.nextCursor,
};
