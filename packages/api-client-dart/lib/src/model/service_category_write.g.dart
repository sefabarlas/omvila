// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'service_category_write.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ServiceCategoryWriteCWProxy {
  ServiceCategoryWrite name(String name);

  ServiceCategoryWrite sortOrder(int? sortOrder);

  ServiceCategoryWrite isActive(bool? isActive);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ServiceCategoryWrite(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ServiceCategoryWrite(...).copyWith(id: 12, name: "My name")
  /// ```
  ServiceCategoryWrite call({String name, int? sortOrder, bool? isActive});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfServiceCategoryWrite.copyWith(...)` or call `instanceOfServiceCategoryWrite.copyWith.fieldName(value)` for a single field.
class _$ServiceCategoryWriteCWProxyImpl
    implements _$ServiceCategoryWriteCWProxy {
  const _$ServiceCategoryWriteCWProxyImpl(this._value);

  final ServiceCategoryWrite _value;

  @override
  ServiceCategoryWrite name(String name) => call(name: name);

  @override
  ServiceCategoryWrite sortOrder(int? sortOrder) => call(sortOrder: sortOrder);

  @override
  ServiceCategoryWrite isActive(bool? isActive) => call(isActive: isActive);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ServiceCategoryWrite(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ServiceCategoryWrite(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ServiceCategoryWrite call({
    Object? name = const $CopyWithPlaceholder(),
    Object? sortOrder = const $CopyWithPlaceholder(),
    Object? isActive = const $CopyWithPlaceholder(),
  }) {
    return ServiceCategoryWrite(
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      sortOrder: sortOrder == const $CopyWithPlaceholder()
          ? _value.sortOrder
          // ignore: cast_nullable_to_non_nullable
          : sortOrder as int?,
      isActive: isActive == const $CopyWithPlaceholder()
          ? _value.isActive
          // ignore: cast_nullable_to_non_nullable
          : isActive as bool?,
    );
  }
}

extension $ServiceCategoryWriteCopyWith on ServiceCategoryWrite {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfServiceCategoryWrite.copyWith(...)` or `instanceOfServiceCategoryWrite.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ServiceCategoryWriteCWProxy get copyWith =>
      _$ServiceCategoryWriteCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ServiceCategoryWrite _$ServiceCategoryWriteFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ServiceCategoryWrite', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['name']);
  final val = ServiceCategoryWrite(
    name: $checkedConvert('name', (v) => v as String),
    sortOrder: $checkedConvert('sortOrder', (v) => (v as num?)?.toInt()),
    isActive: $checkedConvert('isActive', (v) => v as bool?),
  );
  return val;
});

Map<String, dynamic> _$ServiceCategoryWriteToJson(
  ServiceCategoryWrite instance,
) => <String, dynamic>{
  'name': instance.name,
  'sortOrder': ?instance.sortOrder,
  'isActive': ?instance.isActive,
};
