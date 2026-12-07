// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_list_my_packages200_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicListMyPackages200ResponseCWProxy {
  PublicListMyPackages200Response items(List<UsablePackageItem> items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicListMyPackages200Response(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicListMyPackages200Response(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicListMyPackages200Response call({List<UsablePackageItem> items});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicListMyPackages200Response.copyWith(...)` or call `instanceOfPublicListMyPackages200Response.copyWith.fieldName(value)` for a single field.
class _$PublicListMyPackages200ResponseCWProxyImpl
    implements _$PublicListMyPackages200ResponseCWProxy {
  const _$PublicListMyPackages200ResponseCWProxyImpl(this._value);

  final PublicListMyPackages200Response _value;

  @override
  PublicListMyPackages200Response items(List<UsablePackageItem> items) =>
      call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicListMyPackages200Response(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicListMyPackages200Response(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicListMyPackages200Response call({
    Object? items = const $CopyWithPlaceholder(),
  }) {
    return PublicListMyPackages200Response(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<UsablePackageItem>,
    );
  }
}

extension $PublicListMyPackages200ResponseCopyWith
    on PublicListMyPackages200Response {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicListMyPackages200Response.copyWith(...)` or `instanceOfPublicListMyPackages200Response.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicListMyPackages200ResponseCWProxy get copyWith =>
      _$PublicListMyPackages200ResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicListMyPackages200Response _$PublicListMyPackages200ResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PublicListMyPackages200Response', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items']);
  final val = PublicListMyPackages200Response(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map((e) => UsablePackageItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$PublicListMyPackages200ResponseToJson(
  PublicListMyPackages200Response instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
