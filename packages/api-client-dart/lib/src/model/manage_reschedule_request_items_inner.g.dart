// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_reschedule_request_items_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageRescheduleRequestItemsInnerCWProxy {
  ManageRescheduleRequestItemsInner itemId(String itemId);

  ManageRescheduleRequestItemsInner staffId(String staffId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageRescheduleRequestItemsInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageRescheduleRequestItemsInner(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageRescheduleRequestItemsInner call({String itemId, String staffId});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageRescheduleRequestItemsInner.copyWith(...)` or call `instanceOfManageRescheduleRequestItemsInner.copyWith.fieldName(value)` for a single field.
class _$ManageRescheduleRequestItemsInnerCWProxyImpl
    implements _$ManageRescheduleRequestItemsInnerCWProxy {
  const _$ManageRescheduleRequestItemsInnerCWProxyImpl(this._value);

  final ManageRescheduleRequestItemsInner _value;

  @override
  ManageRescheduleRequestItemsInner itemId(String itemId) =>
      call(itemId: itemId);

  @override
  ManageRescheduleRequestItemsInner staffId(String staffId) =>
      call(staffId: staffId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageRescheduleRequestItemsInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageRescheduleRequestItemsInner(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageRescheduleRequestItemsInner call({
    Object? itemId = const $CopyWithPlaceholder(),
    Object? staffId = const $CopyWithPlaceholder(),
  }) {
    return ManageRescheduleRequestItemsInner(
      itemId: itemId == const $CopyWithPlaceholder() || itemId == null
          ? _value.itemId
          // ignore: cast_nullable_to_non_nullable
          : itemId as String,
      staffId: staffId == const $CopyWithPlaceholder() || staffId == null
          ? _value.staffId
          // ignore: cast_nullable_to_non_nullable
          : staffId as String,
    );
  }
}

extension $ManageRescheduleRequestItemsInnerCopyWith
    on ManageRescheduleRequestItemsInner {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageRescheduleRequestItemsInner.copyWith(...)` or `instanceOfManageRescheduleRequestItemsInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageRescheduleRequestItemsInnerCWProxy get copyWith =>
      _$ManageRescheduleRequestItemsInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageRescheduleRequestItemsInner _$ManageRescheduleRequestItemsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ManageRescheduleRequestItemsInner', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['itemId', 'staffId']);
  final val = ManageRescheduleRequestItemsInner(
    itemId: $checkedConvert('itemId', (v) => v as String),
    staffId: $checkedConvert('staffId', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$ManageRescheduleRequestItemsInnerToJson(
  ManageRescheduleRequestItemsInner instance,
) => <String, dynamic>{'itemId': instance.itemId, 'staffId': instance.staffId};
