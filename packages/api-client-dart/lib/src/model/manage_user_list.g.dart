// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_user_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageUserListCWProxy {
  ManageUserList items(List<ManageUser> items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageUserList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageUserList(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageUserList call({List<ManageUser> items});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageUserList.copyWith(...)` or call `instanceOfManageUserList.copyWith.fieldName(value)` for a single field.
class _$ManageUserListCWProxyImpl implements _$ManageUserListCWProxy {
  const _$ManageUserListCWProxyImpl(this._value);

  final ManageUserList _value;

  @override
  ManageUserList items(List<ManageUser> items) => call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageUserList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageUserList(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageUserList call({Object? items = const $CopyWithPlaceholder()}) {
    return ManageUserList(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<ManageUser>,
    );
  }
}

extension $ManageUserListCopyWith on ManageUserList {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageUserList.copyWith(...)` or `instanceOfManageUserList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageUserListCWProxy get copyWith => _$ManageUserListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageUserList _$ManageUserListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ManageUserList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = ManageUserList(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => ManageUser.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ManageUserListToJson(ManageUserList instance) =>
    <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
