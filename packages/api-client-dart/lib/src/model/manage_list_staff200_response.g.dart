// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_list_staff200_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageListStaff200ResponseCWProxy {
  ManageListStaff200Response items(List<StaffSummary> items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageListStaff200Response(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageListStaff200Response(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageListStaff200Response call({List<StaffSummary> items});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageListStaff200Response.copyWith(...)` or call `instanceOfManageListStaff200Response.copyWith.fieldName(value)` for a single field.
class _$ManageListStaff200ResponseCWProxyImpl
    implements _$ManageListStaff200ResponseCWProxy {
  const _$ManageListStaff200ResponseCWProxyImpl(this._value);

  final ManageListStaff200Response _value;

  @override
  ManageListStaff200Response items(List<StaffSummary> items) =>
      call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageListStaff200Response(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageListStaff200Response(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageListStaff200Response call({
    Object? items = const $CopyWithPlaceholder(),
  }) {
    return ManageListStaff200Response(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<StaffSummary>,
    );
  }
}

extension $ManageListStaff200ResponseCopyWith on ManageListStaff200Response {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageListStaff200Response.copyWith(...)` or `instanceOfManageListStaff200Response.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageListStaff200ResponseCWProxy get copyWith =>
      _$ManageListStaff200ResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageListStaff200Response _$ManageListStaff200ResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ManageListStaff200Response', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items']);
  final val = ManageListStaff200Response(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map((e) => StaffSummary.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$ManageListStaff200ResponseToJson(
  ManageListStaff200Response instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
