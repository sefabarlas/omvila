// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'package_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PackageListCWProxy {
  PackageList items(List<PackageDefinition> items);

  PackageList overview(PackageOverview overview);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PackageList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PackageList(...).copyWith(id: 12, name: "My name")
  /// ```
  PackageList call({List<PackageDefinition> items, PackageOverview overview});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPackageList.copyWith(...)` or call `instanceOfPackageList.copyWith.fieldName(value)` for a single field.
class _$PackageListCWProxyImpl implements _$PackageListCWProxy {
  const _$PackageListCWProxyImpl(this._value);

  final PackageList _value;

  @override
  PackageList items(List<PackageDefinition> items) => call(items: items);

  @override
  PackageList overview(PackageOverview overview) => call(overview: overview);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PackageList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PackageList(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PackageList call({
    Object? items = const $CopyWithPlaceholder(),
    Object? overview = const $CopyWithPlaceholder(),
  }) {
    return PackageList(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<PackageDefinition>,
      overview: overview == const $CopyWithPlaceholder() || overview == null
          ? _value.overview
          // ignore: cast_nullable_to_non_nullable
          : overview as PackageOverview,
    );
  }
}

extension $PackageListCopyWith on PackageList {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPackageList.copyWith(...)` or `instanceOfPackageList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PackageListCWProxy get copyWith => _$PackageListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PackageList _$PackageListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PackageList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'overview']);
      final val = PackageList(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => PackageDefinition.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        overview: $checkedConvert(
          'overview',
          (v) => PackageOverview.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PackageListToJson(PackageList instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'overview': instance.overview.toJson(),
    };
