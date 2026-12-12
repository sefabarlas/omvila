// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ProductPageCWProxy {
  ProductPage items(List<ProductSummary> items);

  ProductPage nextCursor(String? nextCursor);

  ProductPage summary(ProductListSummary summary);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductPage(...).copyWith(id: 12, name: "My name")
  /// ```
  ProductPage call({
    List<ProductSummary> items,
    String? nextCursor,
    ProductListSummary summary,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfProductPage.copyWith(...)` or call `instanceOfProductPage.copyWith.fieldName(value)` for a single field.
class _$ProductPageCWProxyImpl implements _$ProductPageCWProxy {
  const _$ProductPageCWProxyImpl(this._value);

  final ProductPage _value;

  @override
  ProductPage items(List<ProductSummary> items) => call(items: items);

  @override
  ProductPage nextCursor(String? nextCursor) => call(nextCursor: nextCursor);

  @override
  ProductPage summary(ProductListSummary summary) => call(summary: summary);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductPage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ProductPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
    Object? summary = const $CopyWithPlaceholder(),
  }) {
    return ProductPage(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<ProductSummary>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
      summary: summary == const $CopyWithPlaceholder() || summary == null
          ? _value.summary
          // ignore: cast_nullable_to_non_nullable
          : summary as ProductListSummary,
    );
  }
}

extension $ProductPageCopyWith on ProductPage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfProductPage.copyWith(...)` or `instanceOfProductPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ProductPageCWProxy get copyWith => _$ProductPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductPage _$ProductPageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ProductPage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'nextCursor', 'summary']);
      final val = ProductPage(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => ProductSummary.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
        summary: $checkedConvert(
          'summary',
          (v) => ProductListSummary.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ProductPageToJson(ProductPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextCursor': instance.nextCursor,
      'summary': instance.summary.toJson(),
    };
