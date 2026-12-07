// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_list_time_off200_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageListTimeOff200ResponseCWProxy {
  ManageListTimeOff200Response items(List<TimeOff> items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageListTimeOff200Response(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageListTimeOff200Response(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageListTimeOff200Response call({List<TimeOff> items});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageListTimeOff200Response.copyWith(...)` or call `instanceOfManageListTimeOff200Response.copyWith.fieldName(value)` for a single field.
class _$ManageListTimeOff200ResponseCWProxyImpl
    implements _$ManageListTimeOff200ResponseCWProxy {
  const _$ManageListTimeOff200ResponseCWProxyImpl(this._value);

  final ManageListTimeOff200Response _value;

  @override
  ManageListTimeOff200Response items(List<TimeOff> items) => call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageListTimeOff200Response(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageListTimeOff200Response(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageListTimeOff200Response call({
    Object? items = const $CopyWithPlaceholder(),
  }) {
    return ManageListTimeOff200Response(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<TimeOff>,
    );
  }
}

extension $ManageListTimeOff200ResponseCopyWith
    on ManageListTimeOff200Response {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageListTimeOff200Response.copyWith(...)` or `instanceOfManageListTimeOff200Response.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageListTimeOff200ResponseCWProxy get copyWith =>
      _$ManageListTimeOff200ResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageListTimeOff200Response _$ManageListTimeOff200ResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ManageListTimeOff200Response', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items']);
  final val = ManageListTimeOff200Response(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map((e) => TimeOff.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$ManageListTimeOff200ResponseToJson(
  ManageListTimeOff200Response instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
