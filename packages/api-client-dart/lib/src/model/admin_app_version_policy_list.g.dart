// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_app_version_policy_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminAppVersionPolicyListCWProxy {
  AdminAppVersionPolicyList items(List<AdminAppVersionPolicy> items);

  AdminAppVersionPolicyList deviceWindowDays(int deviceWindowDays);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminAppVersionPolicyList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminAppVersionPolicyList(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminAppVersionPolicyList call({
    List<AdminAppVersionPolicy> items,
    int deviceWindowDays,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminAppVersionPolicyList.copyWith(...)` or call `instanceOfAdminAppVersionPolicyList.copyWith.fieldName(value)` for a single field.
class _$AdminAppVersionPolicyListCWProxyImpl
    implements _$AdminAppVersionPolicyListCWProxy {
  const _$AdminAppVersionPolicyListCWProxyImpl(this._value);

  final AdminAppVersionPolicyList _value;

  @override
  AdminAppVersionPolicyList items(List<AdminAppVersionPolicy> items) =>
      call(items: items);

  @override
  AdminAppVersionPolicyList deviceWindowDays(int deviceWindowDays) =>
      call(deviceWindowDays: deviceWindowDays);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminAppVersionPolicyList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminAppVersionPolicyList(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminAppVersionPolicyList call({
    Object? items = const $CopyWithPlaceholder(),
    Object? deviceWindowDays = const $CopyWithPlaceholder(),
  }) {
    return AdminAppVersionPolicyList(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<AdminAppVersionPolicy>,
      deviceWindowDays:
          deviceWindowDays == const $CopyWithPlaceholder() ||
              deviceWindowDays == null
          ? _value.deviceWindowDays
          // ignore: cast_nullable_to_non_nullable
          : deviceWindowDays as int,
    );
  }
}

extension $AdminAppVersionPolicyListCopyWith on AdminAppVersionPolicyList {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminAppVersionPolicyList.copyWith(...)` or `instanceOfAdminAppVersionPolicyList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminAppVersionPolicyListCWProxy get copyWith =>
      _$AdminAppVersionPolicyListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminAppVersionPolicyList _$AdminAppVersionPolicyListFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminAppVersionPolicyList', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items', 'deviceWindowDays']);
  final val = AdminAppVersionPolicyList(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map((e) => AdminAppVersionPolicy.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    deviceWindowDays: $checkedConvert(
      'deviceWindowDays',
      (v) => (v as num).toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$AdminAppVersionPolicyListToJson(
  AdminAppVersionPolicyList instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'deviceWindowDays': instance.deviceWindowDays,
};
