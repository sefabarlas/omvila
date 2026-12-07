// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_review_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerReviewPageCWProxy {
  CustomerReviewPage items(List<ReviewView> items);

  CustomerReviewPage nextCursor(String? nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerReviewPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerReviewPage(...).copyWith(id: 12, name: "My name")
  /// ```
  CustomerReviewPage call({List<ReviewView> items, String? nextCursor});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomerReviewPage.copyWith(...)` or call `instanceOfCustomerReviewPage.copyWith.fieldName(value)` for a single field.
class _$CustomerReviewPageCWProxyImpl implements _$CustomerReviewPageCWProxy {
  const _$CustomerReviewPageCWProxyImpl(this._value);

  final CustomerReviewPage _value;

  @override
  CustomerReviewPage items(List<ReviewView> items) => call(items: items);

  @override
  CustomerReviewPage nextCursor(String? nextCursor) =>
      call(nextCursor: nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerReviewPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerReviewPage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CustomerReviewPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return CustomerReviewPage(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<ReviewView>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $CustomerReviewPageCopyWith on CustomerReviewPage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomerReviewPage.copyWith(...)` or `instanceOfCustomerReviewPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerReviewPageCWProxy get copyWith =>
      _$CustomerReviewPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerReviewPage _$CustomerReviewPageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CustomerReviewPage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
      final val = CustomerReviewPage(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => ReviewView.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CustomerReviewPageToJson(CustomerReviewPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextCursor': instance.nextCursor,
    };
