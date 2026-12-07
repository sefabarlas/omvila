// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_brand_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeBrandListCWProxy {
  MeBrandList items(List<MeBrand> items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeBrandList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeBrandList(...).copyWith(id: 12, name: "My name")
  /// ```
  MeBrandList call({List<MeBrand> items});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMeBrandList.copyWith(...)` or call `instanceOfMeBrandList.copyWith.fieldName(value)` for a single field.
class _$MeBrandListCWProxyImpl implements _$MeBrandListCWProxy {
  const _$MeBrandListCWProxyImpl(this._value);

  final MeBrandList _value;

  @override
  MeBrandList items(List<MeBrand> items) => call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeBrandList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeBrandList(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MeBrandList call({Object? items = const $CopyWithPlaceholder()}) {
    return MeBrandList(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<MeBrand>,
    );
  }
}

extension $MeBrandListCopyWith on MeBrandList {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMeBrandList.copyWith(...)` or `instanceOfMeBrandList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeBrandListCWProxy get copyWith => _$MeBrandListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeBrandList _$MeBrandListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MeBrandList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = MeBrandList(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => MeBrand.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$MeBrandListToJson(MeBrandList instance) =>
    <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
