// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'package_item_write.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PackageItemWriteCWProxy {
  PackageItemWrite serviceId(String serviceId);

  PackageItemWrite sessionCount(int sessionCount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PackageItemWrite(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PackageItemWrite(...).copyWith(id: 12, name: "My name")
  /// ```
  PackageItemWrite call({String serviceId, int sessionCount});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPackageItemWrite.copyWith(...)` or call `instanceOfPackageItemWrite.copyWith.fieldName(value)` for a single field.
class _$PackageItemWriteCWProxyImpl implements _$PackageItemWriteCWProxy {
  const _$PackageItemWriteCWProxyImpl(this._value);

  final PackageItemWrite _value;

  @override
  PackageItemWrite serviceId(String serviceId) => call(serviceId: serviceId);

  @override
  PackageItemWrite sessionCount(int sessionCount) =>
      call(sessionCount: sessionCount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PackageItemWrite(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PackageItemWrite(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PackageItemWrite call({
    Object? serviceId = const $CopyWithPlaceholder(),
    Object? sessionCount = const $CopyWithPlaceholder(),
  }) {
    return PackageItemWrite(
      serviceId: serviceId == const $CopyWithPlaceholder() || serviceId == null
          ? _value.serviceId
          // ignore: cast_nullable_to_non_nullable
          : serviceId as String,
      sessionCount:
          sessionCount == const $CopyWithPlaceholder() || sessionCount == null
          ? _value.sessionCount
          // ignore: cast_nullable_to_non_nullable
          : sessionCount as int,
    );
  }
}

extension $PackageItemWriteCopyWith on PackageItemWrite {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPackageItemWrite.copyWith(...)` or `instanceOfPackageItemWrite.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PackageItemWriteCWProxy get copyWith => _$PackageItemWriteCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PackageItemWrite _$PackageItemWriteFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PackageItemWrite', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['serviceId', 'sessionCount']);
      final val = PackageItemWrite(
        serviceId: $checkedConvert('serviceId', (v) => v as String),
        sessionCount: $checkedConvert(
          'sessionCount',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PackageItemWriteToJson(PackageItemWrite instance) =>
    <String, dynamic>{
      'serviceId': instance.serviceId,
      'sessionCount': instance.sessionCount,
    };
