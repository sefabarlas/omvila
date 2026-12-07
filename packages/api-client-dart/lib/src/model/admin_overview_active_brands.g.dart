// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_overview_active_brands.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminOverviewActiveBrandsCWProxy {
  AdminOverviewActiveBrands count(int count);

  AdminOverviewActiveBrands newThisMonth(int newThisMonth);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminOverviewActiveBrands(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminOverviewActiveBrands(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminOverviewActiveBrands call({int count, int newThisMonth});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminOverviewActiveBrands.copyWith(...)` or call `instanceOfAdminOverviewActiveBrands.copyWith.fieldName(value)` for a single field.
class _$AdminOverviewActiveBrandsCWProxyImpl
    implements _$AdminOverviewActiveBrandsCWProxy {
  const _$AdminOverviewActiveBrandsCWProxyImpl(this._value);

  final AdminOverviewActiveBrands _value;

  @override
  AdminOverviewActiveBrands count(int count) => call(count: count);

  @override
  AdminOverviewActiveBrands newThisMonth(int newThisMonth) =>
      call(newThisMonth: newThisMonth);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminOverviewActiveBrands(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminOverviewActiveBrands(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminOverviewActiveBrands call({
    Object? count = const $CopyWithPlaceholder(),
    Object? newThisMonth = const $CopyWithPlaceholder(),
  }) {
    return AdminOverviewActiveBrands(
      count: count == const $CopyWithPlaceholder() || count == null
          ? _value.count
          // ignore: cast_nullable_to_non_nullable
          : count as int,
      newThisMonth:
          newThisMonth == const $CopyWithPlaceholder() || newThisMonth == null
          ? _value.newThisMonth
          // ignore: cast_nullable_to_non_nullable
          : newThisMonth as int,
    );
  }
}

extension $AdminOverviewActiveBrandsCopyWith on AdminOverviewActiveBrands {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminOverviewActiveBrands.copyWith(...)` or `instanceOfAdminOverviewActiveBrands.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminOverviewActiveBrandsCWProxy get copyWith =>
      _$AdminOverviewActiveBrandsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminOverviewActiveBrands _$AdminOverviewActiveBrandsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminOverviewActiveBrands', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['count', 'newThisMonth']);
  final val = AdminOverviewActiveBrands(
    count: $checkedConvert('count', (v) => (v as num).toInt()),
    newThisMonth: $checkedConvert('newThisMonth', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$AdminOverviewActiveBrandsToJson(
  AdminOverviewActiveBrands instance,
) => <String, dynamic>{
  'count': instance.count,
  'newThisMonth': instance.newThisMonth,
};
