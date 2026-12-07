// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_list_service_categories200_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageListServiceCategories200ResponseCWProxy {
  ManageListServiceCategories200Response items(List<ServiceCategory> items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageListServiceCategories200Response(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageListServiceCategories200Response(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageListServiceCategories200Response call({List<ServiceCategory> items});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageListServiceCategories200Response.copyWith(...)` or call `instanceOfManageListServiceCategories200Response.copyWith.fieldName(value)` for a single field.
class _$ManageListServiceCategories200ResponseCWProxyImpl
    implements _$ManageListServiceCategories200ResponseCWProxy {
  const _$ManageListServiceCategories200ResponseCWProxyImpl(this._value);

  final ManageListServiceCategories200Response _value;

  @override
  ManageListServiceCategories200Response items(List<ServiceCategory> items) =>
      call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageListServiceCategories200Response(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageListServiceCategories200Response(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageListServiceCategories200Response call({
    Object? items = const $CopyWithPlaceholder(),
  }) {
    return ManageListServiceCategories200Response(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<ServiceCategory>,
    );
  }
}

extension $ManageListServiceCategories200ResponseCopyWith
    on ManageListServiceCategories200Response {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageListServiceCategories200Response.copyWith(...)` or `instanceOfManageListServiceCategories200Response.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageListServiceCategories200ResponseCWProxy get copyWith =>
      _$ManageListServiceCategories200ResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageListServiceCategories200Response
_$ManageListServiceCategories200ResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ManageListServiceCategories200Response', json, (
      $checkedConvert,
    ) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = ManageListServiceCategories200Response(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => ServiceCategory.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ManageListServiceCategories200ResponseToJson(
  ManageListServiceCategories200Response instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
