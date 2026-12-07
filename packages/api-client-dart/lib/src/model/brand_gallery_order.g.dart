// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brand_gallery_order.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BrandGalleryOrderCWProxy {
  BrandGalleryOrder photoIds(List<String> photoIds);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BrandGalleryOrder(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BrandGalleryOrder(...).copyWith(id: 12, name: "My name")
  /// ```
  BrandGalleryOrder call({List<String> photoIds});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfBrandGalleryOrder.copyWith(...)` or call `instanceOfBrandGalleryOrder.copyWith.fieldName(value)` for a single field.
class _$BrandGalleryOrderCWProxyImpl implements _$BrandGalleryOrderCWProxy {
  const _$BrandGalleryOrderCWProxyImpl(this._value);

  final BrandGalleryOrder _value;

  @override
  BrandGalleryOrder photoIds(List<String> photoIds) => call(photoIds: photoIds);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BrandGalleryOrder(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BrandGalleryOrder(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  BrandGalleryOrder call({Object? photoIds = const $CopyWithPlaceholder()}) {
    return BrandGalleryOrder(
      photoIds: photoIds == const $CopyWithPlaceholder() || photoIds == null
          ? _value.photoIds
          // ignore: cast_nullable_to_non_nullable
          : photoIds as List<String>,
    );
  }
}

extension $BrandGalleryOrderCopyWith on BrandGalleryOrder {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfBrandGalleryOrder.copyWith(...)` or `instanceOfBrandGalleryOrder.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BrandGalleryOrderCWProxy get copyWith =>
      _$BrandGalleryOrderCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BrandGalleryOrder _$BrandGalleryOrderFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BrandGalleryOrder', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['photoIds']);
      final val = BrandGalleryOrder(
        photoIds: $checkedConvert(
          'photoIds',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$BrandGalleryOrderToJson(BrandGalleryOrder instance) =>
    <String, dynamic>{'photoIds': instance.photoIds};
