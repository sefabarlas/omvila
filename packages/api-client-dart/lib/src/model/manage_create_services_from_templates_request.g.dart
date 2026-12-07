// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_create_services_from_templates_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageCreateServicesFromTemplatesRequestCWProxy {
  ManageCreateServicesFromTemplatesRequest items(
    List<ManageCreateServicesFromTemplatesRequestItemsInner> items,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageCreateServicesFromTemplatesRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageCreateServicesFromTemplatesRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageCreateServicesFromTemplatesRequest call({
    List<ManageCreateServicesFromTemplatesRequestItemsInner> items,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageCreateServicesFromTemplatesRequest.copyWith(...)` or call `instanceOfManageCreateServicesFromTemplatesRequest.copyWith.fieldName(value)` for a single field.
class _$ManageCreateServicesFromTemplatesRequestCWProxyImpl
    implements _$ManageCreateServicesFromTemplatesRequestCWProxy {
  const _$ManageCreateServicesFromTemplatesRequestCWProxyImpl(this._value);

  final ManageCreateServicesFromTemplatesRequest _value;

  @override
  ManageCreateServicesFromTemplatesRequest items(
    List<ManageCreateServicesFromTemplatesRequestItemsInner> items,
  ) => call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageCreateServicesFromTemplatesRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageCreateServicesFromTemplatesRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageCreateServicesFromTemplatesRequest call({
    Object? items = const $CopyWithPlaceholder(),
  }) {
    return ManageCreateServicesFromTemplatesRequest(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<ManageCreateServicesFromTemplatesRequestItemsInner>,
    );
  }
}

extension $ManageCreateServicesFromTemplatesRequestCopyWith
    on ManageCreateServicesFromTemplatesRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageCreateServicesFromTemplatesRequest.copyWith(...)` or `instanceOfManageCreateServicesFromTemplatesRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageCreateServicesFromTemplatesRequestCWProxy get copyWith =>
      _$ManageCreateServicesFromTemplatesRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageCreateServicesFromTemplatesRequest
_$ManageCreateServicesFromTemplatesRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ManageCreateServicesFromTemplatesRequest', json, (
      $checkedConvert,
    ) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = ManageCreateServicesFromTemplatesRequest(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map(
                (e) =>
                    ManageCreateServicesFromTemplatesRequestItemsInner.fromJson(
                      e as Map<String, dynamic>,
                    ),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ManageCreateServicesFromTemplatesRequestToJson(
  ManageCreateServicesFromTemplatesRequest instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
