// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'service_template.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ServiceTemplateCWProxy {
  ServiceTemplate id(String id);

  ServiceTemplate categoryName(String categoryName);

  ServiceTemplate name(String name);

  ServiceTemplate defaultDurationMinutes(int defaultDurationMinutes);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ServiceTemplate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ServiceTemplate(...).copyWith(id: 12, name: "My name")
  /// ```
  ServiceTemplate call({
    String id,
    String categoryName,
    String name,
    int defaultDurationMinutes,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfServiceTemplate.copyWith(...)` or call `instanceOfServiceTemplate.copyWith.fieldName(value)` for a single field.
class _$ServiceTemplateCWProxyImpl implements _$ServiceTemplateCWProxy {
  const _$ServiceTemplateCWProxyImpl(this._value);

  final ServiceTemplate _value;

  @override
  ServiceTemplate id(String id) => call(id: id);

  @override
  ServiceTemplate categoryName(String categoryName) =>
      call(categoryName: categoryName);

  @override
  ServiceTemplate name(String name) => call(name: name);

  @override
  ServiceTemplate defaultDurationMinutes(int defaultDurationMinutes) =>
      call(defaultDurationMinutes: defaultDurationMinutes);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ServiceTemplate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ServiceTemplate(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ServiceTemplate call({
    Object? id = const $CopyWithPlaceholder(),
    Object? categoryName = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? defaultDurationMinutes = const $CopyWithPlaceholder(),
  }) {
    return ServiceTemplate(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      categoryName:
          categoryName == const $CopyWithPlaceholder() || categoryName == null
          ? _value.categoryName
          // ignore: cast_nullable_to_non_nullable
          : categoryName as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      defaultDurationMinutes:
          defaultDurationMinutes == const $CopyWithPlaceholder() ||
              defaultDurationMinutes == null
          ? _value.defaultDurationMinutes
          // ignore: cast_nullable_to_non_nullable
          : defaultDurationMinutes as int,
    );
  }
}

extension $ServiceTemplateCopyWith on ServiceTemplate {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfServiceTemplate.copyWith(...)` or `instanceOfServiceTemplate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ServiceTemplateCWProxy get copyWith => _$ServiceTemplateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ServiceTemplate _$ServiceTemplateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ServiceTemplate', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'categoryName',
          'name',
          'defaultDurationMinutes',
        ],
      );
      final val = ServiceTemplate(
        id: $checkedConvert('id', (v) => v as String),
        categoryName: $checkedConvert('categoryName', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        defaultDurationMinutes: $checkedConvert(
          'defaultDurationMinutes',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ServiceTemplateToJson(ServiceTemplate instance) =>
    <String, dynamic>{
      'id': instance.id,
      'categoryName': instance.categoryName,
      'name': instance.name,
      'defaultDurationMinutes': instance.defaultDurationMinutes,
    };
