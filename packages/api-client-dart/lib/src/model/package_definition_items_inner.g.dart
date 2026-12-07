// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'package_definition_items_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PackageDefinitionItemsInnerCWProxy {
  PackageDefinitionItemsInner serviceId(String serviceId);

  PackageDefinitionItemsInner serviceName(String serviceName);

  PackageDefinitionItemsInner sessionCount(int sessionCount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PackageDefinitionItemsInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PackageDefinitionItemsInner(...).copyWith(id: 12, name: "My name")
  /// ```
  PackageDefinitionItemsInner call({
    String serviceId,
    String serviceName,
    int sessionCount,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPackageDefinitionItemsInner.copyWith(...)` or call `instanceOfPackageDefinitionItemsInner.copyWith.fieldName(value)` for a single field.
class _$PackageDefinitionItemsInnerCWProxyImpl
    implements _$PackageDefinitionItemsInnerCWProxy {
  const _$PackageDefinitionItemsInnerCWProxyImpl(this._value);

  final PackageDefinitionItemsInner _value;

  @override
  PackageDefinitionItemsInner serviceId(String serviceId) =>
      call(serviceId: serviceId);

  @override
  PackageDefinitionItemsInner serviceName(String serviceName) =>
      call(serviceName: serviceName);

  @override
  PackageDefinitionItemsInner sessionCount(int sessionCount) =>
      call(sessionCount: sessionCount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PackageDefinitionItemsInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PackageDefinitionItemsInner(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PackageDefinitionItemsInner call({
    Object? serviceId = const $CopyWithPlaceholder(),
    Object? serviceName = const $CopyWithPlaceholder(),
    Object? sessionCount = const $CopyWithPlaceholder(),
  }) {
    return PackageDefinitionItemsInner(
      serviceId: serviceId == const $CopyWithPlaceholder() || serviceId == null
          ? _value.serviceId
          // ignore: cast_nullable_to_non_nullable
          : serviceId as String,
      serviceName:
          serviceName == const $CopyWithPlaceholder() || serviceName == null
          ? _value.serviceName
          // ignore: cast_nullable_to_non_nullable
          : serviceName as String,
      sessionCount:
          sessionCount == const $CopyWithPlaceholder() || sessionCount == null
          ? _value.sessionCount
          // ignore: cast_nullable_to_non_nullable
          : sessionCount as int,
    );
  }
}

extension $PackageDefinitionItemsInnerCopyWith on PackageDefinitionItemsInner {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPackageDefinitionItemsInner.copyWith(...)` or `instanceOfPackageDefinitionItemsInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PackageDefinitionItemsInnerCWProxy get copyWith =>
      _$PackageDefinitionItemsInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PackageDefinitionItemsInner _$PackageDefinitionItemsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PackageDefinitionItemsInner', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['serviceId', 'serviceName', 'sessionCount'],
  );
  final val = PackageDefinitionItemsInner(
    serviceId: $checkedConvert('serviceId', (v) => v as String),
    serviceName: $checkedConvert('serviceName', (v) => v as String),
    sessionCount: $checkedConvert('sessionCount', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$PackageDefinitionItemsInnerToJson(
  PackageDefinitionItemsInner instance,
) => <String, dynamic>{
  'serviceId': instance.serviceId,
  'serviceName': instance.serviceName,
  'sessionCount': instance.sessionCount,
};
