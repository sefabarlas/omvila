// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_brand_session_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminBrandSessionPageCWProxy {
  AdminBrandSessionPage items(List<AdminBrandSession> items);

  AdminBrandSessionPage nextCursor(String? nextCursor);

  AdminBrandSessionPage devices(List<AdminBrandDevice> devices);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandSessionPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandSessionPage(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminBrandSessionPage call({
    List<AdminBrandSession> items,
    String? nextCursor,
    List<AdminBrandDevice> devices,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminBrandSessionPage.copyWith(...)` or call `instanceOfAdminBrandSessionPage.copyWith.fieldName(value)` for a single field.
class _$AdminBrandSessionPageCWProxyImpl
    implements _$AdminBrandSessionPageCWProxy {
  const _$AdminBrandSessionPageCWProxyImpl(this._value);

  final AdminBrandSessionPage _value;

  @override
  AdminBrandSessionPage items(List<AdminBrandSession> items) =>
      call(items: items);

  @override
  AdminBrandSessionPage nextCursor(String? nextCursor) =>
      call(nextCursor: nextCursor);

  @override
  AdminBrandSessionPage devices(List<AdminBrandDevice> devices) =>
      call(devices: devices);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandSessionPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandSessionPage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminBrandSessionPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
    Object? devices = const $CopyWithPlaceholder(),
  }) {
    return AdminBrandSessionPage(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<AdminBrandSession>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
      devices: devices == const $CopyWithPlaceholder() || devices == null
          ? _value.devices
          // ignore: cast_nullable_to_non_nullable
          : devices as List<AdminBrandDevice>,
    );
  }
}

extension $AdminBrandSessionPageCopyWith on AdminBrandSessionPage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminBrandSessionPage.copyWith(...)` or `instanceOfAdminBrandSessionPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminBrandSessionPageCWProxy get copyWith =>
      _$AdminBrandSessionPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminBrandSessionPage _$AdminBrandSessionPageFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminBrandSessionPage', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items', 'nextCursor', 'devices']);
  final val = AdminBrandSessionPage(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map((e) => AdminBrandSession.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
    devices: $checkedConvert(
      'devices',
      (v) => (v as List<dynamic>)
          .map((e) => AdminBrandDevice.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$AdminBrandSessionPageToJson(
  AdminBrandSessionPage instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': instance.nextCursor,
  'devices': instance.devices.map((e) => e.toJson()).toList(),
};
