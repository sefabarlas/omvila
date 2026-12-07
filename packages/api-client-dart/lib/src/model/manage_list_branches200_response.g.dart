// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_list_branches200_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageListBranches200ResponseCWProxy {
  ManageListBranches200Response items(List<Branch> items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageListBranches200Response(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageListBranches200Response(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageListBranches200Response call({List<Branch> items});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageListBranches200Response.copyWith(...)` or call `instanceOfManageListBranches200Response.copyWith.fieldName(value)` for a single field.
class _$ManageListBranches200ResponseCWProxyImpl
    implements _$ManageListBranches200ResponseCWProxy {
  const _$ManageListBranches200ResponseCWProxyImpl(this._value);

  final ManageListBranches200Response _value;

  @override
  ManageListBranches200Response items(List<Branch> items) => call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageListBranches200Response(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageListBranches200Response(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageListBranches200Response call({
    Object? items = const $CopyWithPlaceholder(),
  }) {
    return ManageListBranches200Response(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<Branch>,
    );
  }
}

extension $ManageListBranches200ResponseCopyWith
    on ManageListBranches200Response {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageListBranches200Response.copyWith(...)` or `instanceOfManageListBranches200Response.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageListBranches200ResponseCWProxy get copyWith =>
      _$ManageListBranches200ResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageListBranches200Response _$ManageListBranches200ResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ManageListBranches200Response', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items']);
  final val = ManageListBranches200Response(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map((e) => Branch.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$ManageListBranches200ResponseToJson(
  ManageListBranches200Response instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
