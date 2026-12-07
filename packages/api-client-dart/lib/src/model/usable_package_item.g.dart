// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'usable_package_item.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$UsablePackageItemCWProxy {
  UsablePackageItem customerPackageItemId(String customerPackageItemId);

  UsablePackageItem serviceId(String serviceId);

  UsablePackageItem packageName(String packageName);

  UsablePackageItem remainingSessions(int remainingSessions);

  UsablePackageItem totalSessions(int totalSessions);

  UsablePackageItem expiresOn(DateTime? expiresOn);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `UsablePackageItem(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// UsablePackageItem(...).copyWith(id: 12, name: "My name")
  /// ```
  UsablePackageItem call({
    String customerPackageItemId,
    String serviceId,
    String packageName,
    int remainingSessions,
    int totalSessions,
    DateTime? expiresOn,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfUsablePackageItem.copyWith(...)` or call `instanceOfUsablePackageItem.copyWith.fieldName(value)` for a single field.
class _$UsablePackageItemCWProxyImpl implements _$UsablePackageItemCWProxy {
  const _$UsablePackageItemCWProxyImpl(this._value);

  final UsablePackageItem _value;

  @override
  UsablePackageItem customerPackageItemId(String customerPackageItemId) =>
      call(customerPackageItemId: customerPackageItemId);

  @override
  UsablePackageItem serviceId(String serviceId) => call(serviceId: serviceId);

  @override
  UsablePackageItem packageName(String packageName) =>
      call(packageName: packageName);

  @override
  UsablePackageItem remainingSessions(int remainingSessions) =>
      call(remainingSessions: remainingSessions);

  @override
  UsablePackageItem totalSessions(int totalSessions) =>
      call(totalSessions: totalSessions);

  @override
  UsablePackageItem expiresOn(DateTime? expiresOn) =>
      call(expiresOn: expiresOn);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `UsablePackageItem(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// UsablePackageItem(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  UsablePackageItem call({
    Object? customerPackageItemId = const $CopyWithPlaceholder(),
    Object? serviceId = const $CopyWithPlaceholder(),
    Object? packageName = const $CopyWithPlaceholder(),
    Object? remainingSessions = const $CopyWithPlaceholder(),
    Object? totalSessions = const $CopyWithPlaceholder(),
    Object? expiresOn = const $CopyWithPlaceholder(),
  }) {
    return UsablePackageItem(
      customerPackageItemId:
          customerPackageItemId == const $CopyWithPlaceholder() ||
              customerPackageItemId == null
          ? _value.customerPackageItemId
          // ignore: cast_nullable_to_non_nullable
          : customerPackageItemId as String,
      serviceId: serviceId == const $CopyWithPlaceholder() || serviceId == null
          ? _value.serviceId
          // ignore: cast_nullable_to_non_nullable
          : serviceId as String,
      packageName:
          packageName == const $CopyWithPlaceholder() || packageName == null
          ? _value.packageName
          // ignore: cast_nullable_to_non_nullable
          : packageName as String,
      remainingSessions:
          remainingSessions == const $CopyWithPlaceholder() ||
              remainingSessions == null
          ? _value.remainingSessions
          // ignore: cast_nullable_to_non_nullable
          : remainingSessions as int,
      totalSessions:
          totalSessions == const $CopyWithPlaceholder() || totalSessions == null
          ? _value.totalSessions
          // ignore: cast_nullable_to_non_nullable
          : totalSessions as int,
      expiresOn: expiresOn == const $CopyWithPlaceholder()
          ? _value.expiresOn
          // ignore: cast_nullable_to_non_nullable
          : expiresOn as DateTime?,
    );
  }
}

extension $UsablePackageItemCopyWith on UsablePackageItem {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfUsablePackageItem.copyWith(...)` or `instanceOfUsablePackageItem.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$UsablePackageItemCWProxy get copyWith =>
      _$UsablePackageItemCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UsablePackageItem _$UsablePackageItemFromJson(Map<String, dynamic> json) =>
    $checkedCreate('UsablePackageItem', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'customerPackageItemId',
          'serviceId',
          'packageName',
          'remainingSessions',
          'totalSessions',
        ],
      );
      final val = UsablePackageItem(
        customerPackageItemId: $checkedConvert(
          'customerPackageItemId',
          (v) => v as String,
        ),
        serviceId: $checkedConvert('serviceId', (v) => v as String),
        packageName: $checkedConvert('packageName', (v) => v as String),
        remainingSessions: $checkedConvert(
          'remainingSessions',
          (v) => (v as num).toInt(),
        ),
        totalSessions: $checkedConvert(
          'totalSessions',
          (v) => (v as num).toInt(),
        ),
        expiresOn: $checkedConvert(
          'expiresOn',
          (v) => _$JsonConverterFromJson<String, DateTime>(
            v,
            const DateOnlyConverter().fromJson,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$UsablePackageItemToJson(UsablePackageItem instance) =>
    <String, dynamic>{
      'customerPackageItemId': instance.customerPackageItemId,
      'serviceId': instance.serviceId,
      'packageName': instance.packageName,
      'remainingSessions': instance.remainingSessions,
      'totalSessions': instance.totalSessions,
      'expiresOn': ?_$JsonConverterToJson<String, DateTime>(
        instance.expiresOn,
        const DateOnlyConverter().toJson,
      ),
    };

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
