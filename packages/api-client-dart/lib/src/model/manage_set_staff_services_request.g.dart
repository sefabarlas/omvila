// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_set_staff_services_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageSetStaffServicesRequestCWProxy {
  ManageSetStaffServicesRequest items(List<StaffServiceAssignment> items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageSetStaffServicesRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageSetStaffServicesRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageSetStaffServicesRequest call({List<StaffServiceAssignment> items});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageSetStaffServicesRequest.copyWith(...)` or call `instanceOfManageSetStaffServicesRequest.copyWith.fieldName(value)` for a single field.
class _$ManageSetStaffServicesRequestCWProxyImpl
    implements _$ManageSetStaffServicesRequestCWProxy {
  const _$ManageSetStaffServicesRequestCWProxyImpl(this._value);

  final ManageSetStaffServicesRequest _value;

  @override
  ManageSetStaffServicesRequest items(List<StaffServiceAssignment> items) =>
      call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageSetStaffServicesRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageSetStaffServicesRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageSetStaffServicesRequest call({
    Object? items = const $CopyWithPlaceholder(),
  }) {
    return ManageSetStaffServicesRequest(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<StaffServiceAssignment>,
    );
  }
}

extension $ManageSetStaffServicesRequestCopyWith
    on ManageSetStaffServicesRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageSetStaffServicesRequest.copyWith(...)` or `instanceOfManageSetStaffServicesRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageSetStaffServicesRequestCWProxy get copyWith =>
      _$ManageSetStaffServicesRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageSetStaffServicesRequest _$ManageSetStaffServicesRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ManageSetStaffServicesRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items']);
  final val = ManageSetStaffServicesRequest(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map(
            (e) => StaffServiceAssignment.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$ManageSetStaffServicesRequestToJson(
  ManageSetStaffServicesRequest instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
