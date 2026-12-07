// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_brand_page_counts.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminBrandPageCountsCWProxy {
  AdminBrandPageCounts active(int active);

  AdminBrandPageCounts trialing(int trialing);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandPageCounts(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandPageCounts(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminBrandPageCounts call({int active, int trialing});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminBrandPageCounts.copyWith(...)` or call `instanceOfAdminBrandPageCounts.copyWith.fieldName(value)` for a single field.
class _$AdminBrandPageCountsCWProxyImpl
    implements _$AdminBrandPageCountsCWProxy {
  const _$AdminBrandPageCountsCWProxyImpl(this._value);

  final AdminBrandPageCounts _value;

  @override
  AdminBrandPageCounts active(int active) => call(active: active);

  @override
  AdminBrandPageCounts trialing(int trialing) => call(trialing: trialing);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandPageCounts(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandPageCounts(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminBrandPageCounts call({
    Object? active = const $CopyWithPlaceholder(),
    Object? trialing = const $CopyWithPlaceholder(),
  }) {
    return AdminBrandPageCounts(
      active: active == const $CopyWithPlaceholder() || active == null
          ? _value.active
          // ignore: cast_nullable_to_non_nullable
          : active as int,
      trialing: trialing == const $CopyWithPlaceholder() || trialing == null
          ? _value.trialing
          // ignore: cast_nullable_to_non_nullable
          : trialing as int,
    );
  }
}

extension $AdminBrandPageCountsCopyWith on AdminBrandPageCounts {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminBrandPageCounts.copyWith(...)` or `instanceOfAdminBrandPageCounts.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminBrandPageCountsCWProxy get copyWith =>
      _$AdminBrandPageCountsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminBrandPageCounts _$AdminBrandPageCountsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminBrandPageCounts', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['active', 'trialing']);
  final val = AdminBrandPageCounts(
    active: $checkedConvert('active', (v) => (v as num).toInt()),
    trialing: $checkedConvert('trialing', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$AdminBrandPageCountsToJson(
  AdminBrandPageCounts instance,
) => <String, dynamic>{
  'active': instance.active,
  'trialing': instance.trialing,
};
