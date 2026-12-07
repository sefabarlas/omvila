// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_create_services_from_templates201_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageCreateServicesFromTemplates201ResponseCWProxy {
  ManageCreateServicesFromTemplates201Response items(List<Service> items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageCreateServicesFromTemplates201Response(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageCreateServicesFromTemplates201Response(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageCreateServicesFromTemplates201Response call({List<Service> items});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageCreateServicesFromTemplates201Response.copyWith(...)` or call `instanceOfManageCreateServicesFromTemplates201Response.copyWith.fieldName(value)` for a single field.
class _$ManageCreateServicesFromTemplates201ResponseCWProxyImpl
    implements _$ManageCreateServicesFromTemplates201ResponseCWProxy {
  const _$ManageCreateServicesFromTemplates201ResponseCWProxyImpl(this._value);

  final ManageCreateServicesFromTemplates201Response _value;

  @override
  ManageCreateServicesFromTemplates201Response items(List<Service> items) =>
      call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageCreateServicesFromTemplates201Response(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageCreateServicesFromTemplates201Response(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageCreateServicesFromTemplates201Response call({
    Object? items = const $CopyWithPlaceholder(),
  }) {
    return ManageCreateServicesFromTemplates201Response(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<Service>,
    );
  }
}

extension $ManageCreateServicesFromTemplates201ResponseCopyWith
    on ManageCreateServicesFromTemplates201Response {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageCreateServicesFromTemplates201Response.copyWith(...)` or `instanceOfManageCreateServicesFromTemplates201Response.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageCreateServicesFromTemplates201ResponseCWProxy get copyWith =>
      _$ManageCreateServicesFromTemplates201ResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageCreateServicesFromTemplates201Response
_$ManageCreateServicesFromTemplates201ResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ManageCreateServicesFromTemplates201Response', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['items']);
  final val = ManageCreateServicesFromTemplates201Response(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map((e) => Service.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$ManageCreateServicesFromTemplates201ResponseToJson(
  ManageCreateServicesFromTemplates201Response instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
