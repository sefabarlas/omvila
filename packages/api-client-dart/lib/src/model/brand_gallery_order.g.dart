// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brand_gallery_order.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BrandGalleryOrderCWProxy {
  BrandGalleryOrder photoIds(List<String> photoIds);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BrandGalleryOrder(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BrandGalleryOrder(...).copyWith(id: 12, name: "My name")
  /// ````
  BrandGalleryOrder call({List<String> photoIds});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfBrandGalleryOrder.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfBrandGalleryOrder.copyWith.fieldName(...)`
class _$BrandGalleryOrderCWProxyImpl implements _$BrandGalleryOrderCWProxy {
  const _$BrandGalleryOrderCWProxyImpl(this._value);

  final BrandGalleryOrder _value;

  @override
  BrandGalleryOrder photoIds(List<String> photoIds) => this(photoIds: photoIds);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BrandGalleryOrder(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BrandGalleryOrder(...).copyWith(id: 12, name: "My name")
  /// ````
  BrandGalleryOrder call({Object? photoIds = const $CopyWithPlaceholder()}) {
    return BrandGalleryOrder(
      photoIds: photoIds == const $CopyWithPlaceholder()
          ? _value.photoIds
          // ignore: cast_nullable_to_non_nullable
          : photoIds as List<String>,
    );
  }
}

extension $BrandGalleryOrderCopyWith on BrandGalleryOrder {
  /// Returns a callable class that can be used as follows: `instanceOfBrandGalleryOrder.copyWith(...)` or like so:`instanceOfBrandGalleryOrder.copyWith.fieldName(...)`.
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
