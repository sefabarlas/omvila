// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'service_category.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ServiceCategoryCWProxy {
  ServiceCategory id(String id);

  ServiceCategory name(String name);

  ServiceCategory sortOrder(int sortOrder);

  ServiceCategory isActive(bool isActive);

  ServiceCategory serviceCount(int serviceCount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ServiceCategory(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ServiceCategory(...).copyWith(id: 12, name: "My name")
  /// ```
  ServiceCategory call({
    String id,
    String name,
    int sortOrder,
    bool isActive,
    int serviceCount,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfServiceCategory.copyWith(...)` or call `instanceOfServiceCategory.copyWith.fieldName(value)` for a single field.
class _$ServiceCategoryCWProxyImpl implements _$ServiceCategoryCWProxy {
  const _$ServiceCategoryCWProxyImpl(this._value);

  final ServiceCategory _value;

  @override
  ServiceCategory id(String id) => call(id: id);

  @override
  ServiceCategory name(String name) => call(name: name);

  @override
  ServiceCategory sortOrder(int sortOrder) => call(sortOrder: sortOrder);

  @override
  ServiceCategory isActive(bool isActive) => call(isActive: isActive);

  @override
  ServiceCategory serviceCount(int serviceCount) =>
      call(serviceCount: serviceCount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ServiceCategory(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ServiceCategory(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ServiceCategory call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? sortOrder = const $CopyWithPlaceholder(),
    Object? isActive = const $CopyWithPlaceholder(),
    Object? serviceCount = const $CopyWithPlaceholder(),
  }) {
    return ServiceCategory(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      sortOrder: sortOrder == const $CopyWithPlaceholder() || sortOrder == null
          ? _value.sortOrder
          // ignore: cast_nullable_to_non_nullable
          : sortOrder as int,
      isActive: isActive == const $CopyWithPlaceholder() || isActive == null
          ? _value.isActive
          // ignore: cast_nullable_to_non_nullable
          : isActive as bool,
      serviceCount:
          serviceCount == const $CopyWithPlaceholder() || serviceCount == null
          ? _value.serviceCount
          // ignore: cast_nullable_to_non_nullable
          : serviceCount as int,
    );
  }
}

extension $ServiceCategoryCopyWith on ServiceCategory {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfServiceCategory.copyWith(...)` or `instanceOfServiceCategory.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ServiceCategoryCWProxy get copyWith => _$ServiceCategoryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ServiceCategory _$ServiceCategoryFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ServiceCategory', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'name', 'sortOrder', 'isActive', 'serviceCount'],
  );
  final val = ServiceCategory(
    id: $checkedConvert('id', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    sortOrder: $checkedConvert('sortOrder', (v) => (v as num).toInt()),
    isActive: $checkedConvert('isActive', (v) => v as bool),
    serviceCount: $checkedConvert('serviceCount', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$ServiceCategoryToJson(ServiceCategory instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'sortOrder': instance.sortOrder,
      'isActive': instance.isActive,
      'serviceCount': instance.serviceCount,
    };
