// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_list_service_templates200_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageListServiceTemplates200ResponseCWProxy {
  ManageListServiceTemplates200Response items(List<ServiceTemplate> items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageListServiceTemplates200Response(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageListServiceTemplates200Response(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageListServiceTemplates200Response call({List<ServiceTemplate> items});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageListServiceTemplates200Response.copyWith(...)` or call `instanceOfManageListServiceTemplates200Response.copyWith.fieldName(value)` for a single field.
class _$ManageListServiceTemplates200ResponseCWProxyImpl
    implements _$ManageListServiceTemplates200ResponseCWProxy {
  const _$ManageListServiceTemplates200ResponseCWProxyImpl(this._value);

  final ManageListServiceTemplates200Response _value;

  @override
  ManageListServiceTemplates200Response items(List<ServiceTemplate> items) =>
      call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageListServiceTemplates200Response(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageListServiceTemplates200Response(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageListServiceTemplates200Response call({
    Object? items = const $CopyWithPlaceholder(),
  }) {
    return ManageListServiceTemplates200Response(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<ServiceTemplate>,
    );
  }
}

extension $ManageListServiceTemplates200ResponseCopyWith
    on ManageListServiceTemplates200Response {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageListServiceTemplates200Response.copyWith(...)` or `instanceOfManageListServiceTemplates200Response.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageListServiceTemplates200ResponseCWProxy get copyWith =>
      _$ManageListServiceTemplates200ResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageListServiceTemplates200Response
_$ManageListServiceTemplates200ResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ManageListServiceTemplates200Response', json, (
      $checkedConvert,
    ) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = ManageListServiceTemplates200Response(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => ServiceTemplate.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ManageListServiceTemplates200ResponseToJson(
  ManageListServiceTemplates200Response instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
