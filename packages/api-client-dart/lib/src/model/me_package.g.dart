// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_package.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MePackageCWProxy {
  MePackage id(String id);

  MePackage brand(MeBrandRef brand);

  MePackage branchName(String? branchName);

  MePackage isAvailableAllBranches(bool isAvailableAllBranches);

  MePackage packageName(String packageName);

  MePackage status(CustomerPackageStatus status);

  MePackage items(List<CustomerPackageItemView> items);

  MePackage totalSessions(int totalSessions);

  MePackage remainingSessions(int remainingSessions);

  MePackage expiresOn(DateTime expiresOn);

  MePackage isUsable(bool isUsable);

  MePackage isRunningLow(bool isRunningLow);

  MePackage finishedOn(DateTime? finishedOn);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MePackage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MePackage(...).copyWith(id: 12, name: "My name")
  /// ```
  MePackage call({
    String id,
    MeBrandRef brand,
    String? branchName,
    bool isAvailableAllBranches,
    String packageName,
    CustomerPackageStatus status,
    List<CustomerPackageItemView> items,
    int totalSessions,
    int remainingSessions,
    DateTime expiresOn,
    bool isUsable,
    bool isRunningLow,
    DateTime? finishedOn,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMePackage.copyWith(...)` or call `instanceOfMePackage.copyWith.fieldName(value)` for a single field.
class _$MePackageCWProxyImpl implements _$MePackageCWProxy {
  const _$MePackageCWProxyImpl(this._value);

  final MePackage _value;

  @override
  MePackage id(String id) => call(id: id);

  @override
  MePackage brand(MeBrandRef brand) => call(brand: brand);

  @override
  MePackage branchName(String? branchName) => call(branchName: branchName);

  @override
  MePackage isAvailableAllBranches(bool isAvailableAllBranches) =>
      call(isAvailableAllBranches: isAvailableAllBranches);

  @override
  MePackage packageName(String packageName) => call(packageName: packageName);

  @override
  MePackage status(CustomerPackageStatus status) => call(status: status);

  @override
  MePackage items(List<CustomerPackageItemView> items) => call(items: items);

  @override
  MePackage totalSessions(int totalSessions) =>
      call(totalSessions: totalSessions);

  @override
  MePackage remainingSessions(int remainingSessions) =>
      call(remainingSessions: remainingSessions);

  @override
  MePackage expiresOn(DateTime expiresOn) => call(expiresOn: expiresOn);

  @override
  MePackage isUsable(bool isUsable) => call(isUsable: isUsable);

  @override
  MePackage isRunningLow(bool isRunningLow) => call(isRunningLow: isRunningLow);

  @override
  MePackage finishedOn(DateTime? finishedOn) => call(finishedOn: finishedOn);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MePackage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MePackage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MePackage call({
    Object? id = const $CopyWithPlaceholder(),
    Object? brand = const $CopyWithPlaceholder(),
    Object? branchName = const $CopyWithPlaceholder(),
    Object? isAvailableAllBranches = const $CopyWithPlaceholder(),
    Object? packageName = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? items = const $CopyWithPlaceholder(),
    Object? totalSessions = const $CopyWithPlaceholder(),
    Object? remainingSessions = const $CopyWithPlaceholder(),
    Object? expiresOn = const $CopyWithPlaceholder(),
    Object? isUsable = const $CopyWithPlaceholder(),
    Object? isRunningLow = const $CopyWithPlaceholder(),
    Object? finishedOn = const $CopyWithPlaceholder(),
  }) {
    return MePackage(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      brand: brand == const $CopyWithPlaceholder() || brand == null
          ? _value.brand
          // ignore: cast_nullable_to_non_nullable
          : brand as MeBrandRef,
      branchName: branchName == const $CopyWithPlaceholder()
          ? _value.branchName
          // ignore: cast_nullable_to_non_nullable
          : branchName as String?,
      isAvailableAllBranches:
          isAvailableAllBranches == const $CopyWithPlaceholder() ||
              isAvailableAllBranches == null
          ? _value.isAvailableAllBranches
          // ignore: cast_nullable_to_non_nullable
          : isAvailableAllBranches as bool,
      packageName:
          packageName == const $CopyWithPlaceholder() || packageName == null
          ? _value.packageName
          // ignore: cast_nullable_to_non_nullable
          : packageName as String,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as CustomerPackageStatus,
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<CustomerPackageItemView>,
      totalSessions:
          totalSessions == const $CopyWithPlaceholder() || totalSessions == null
          ? _value.totalSessions
          // ignore: cast_nullable_to_non_nullable
          : totalSessions as int,
      remainingSessions:
          remainingSessions == const $CopyWithPlaceholder() ||
              remainingSessions == null
          ? _value.remainingSessions
          // ignore: cast_nullable_to_non_nullable
          : remainingSessions as int,
      expiresOn: expiresOn == const $CopyWithPlaceholder() || expiresOn == null
          ? _value.expiresOn
          // ignore: cast_nullable_to_non_nullable
          : expiresOn as DateTime,
      isUsable: isUsable == const $CopyWithPlaceholder() || isUsable == null
          ? _value.isUsable
          // ignore: cast_nullable_to_non_nullable
          : isUsable as bool,
      isRunningLow:
          isRunningLow == const $CopyWithPlaceholder() || isRunningLow == null
          ? _value.isRunningLow
          // ignore: cast_nullable_to_non_nullable
          : isRunningLow as bool,
      finishedOn: finishedOn == const $CopyWithPlaceholder()
          ? _value.finishedOn
          // ignore: cast_nullable_to_non_nullable
          : finishedOn as DateTime?,
    );
  }
}

extension $MePackageCopyWith on MePackage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMePackage.copyWith(...)` or `instanceOfMePackage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MePackageCWProxy get copyWith => _$MePackageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MePackage _$MePackageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MePackage', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'brand',
          'branchName',
          'isAvailableAllBranches',
          'packageName',
          'status',
          'items',
          'totalSessions',
          'remainingSessions',
          'expiresOn',
          'isUsable',
          'isRunningLow',
          'finishedOn',
        ],
      );
      final val = MePackage(
        id: $checkedConvert('id', (v) => v as String),
        brand: $checkedConvert(
          'brand',
          (v) => MeBrandRef.fromJson(v as Map<String, dynamic>),
        ),
        branchName: $checkedConvert('branchName', (v) => v as String?),
        isAvailableAllBranches: $checkedConvert(
          'isAvailableAllBranches',
          (v) => v as bool,
        ),
        packageName: $checkedConvert('packageName', (v) => v as String),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(
            _$CustomerPackageStatusEnumMap,
            v,
            unknownValue: CustomerPackageStatus.unknownDefaultOpenApi,
          ),
        ),
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map(
                (e) =>
                    CustomerPackageItemView.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
        totalSessions: $checkedConvert(
          'totalSessions',
          (v) => (v as num).toInt(),
        ),
        remainingSessions: $checkedConvert(
          'remainingSessions',
          (v) => (v as num).toInt(),
        ),
        expiresOn: $checkedConvert(
          'expiresOn',
          (v) => const DateOnlyConverter().fromJson(v as String),
        ),
        isUsable: $checkedConvert('isUsable', (v) => v as bool),
        isRunningLow: $checkedConvert('isRunningLow', (v) => v as bool),
        finishedOn: $checkedConvert(
          'finishedOn',
          (v) => _$JsonConverterFromJson<String, DateTime>(
            v,
            const DateOnlyConverter().fromJson,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$MePackageToJson(MePackage instance) => <String, dynamic>{
  'id': instance.id,
  'brand': instance.brand.toJson(),
  'branchName': instance.branchName,
  'isAvailableAllBranches': instance.isAvailableAllBranches,
  'packageName': instance.packageName,
  'status': _$CustomerPackageStatusEnumMap[instance.status]!,
  'items': instance.items.map((e) => e.toJson()).toList(),
  'totalSessions': instance.totalSessions,
  'remainingSessions': instance.remainingSessions,
  'expiresOn': const DateOnlyConverter().toJson(instance.expiresOn),
  'isUsable': instance.isUsable,
  'isRunningLow': instance.isRunningLow,
  'finishedOn': _$JsonConverterToJson<String, DateTime>(
    instance.finishedOn,
    const DateOnlyConverter().toJson,
  ),
};

const _$CustomerPackageStatusEnumMap = {
  CustomerPackageStatus.active: 'Active',
  CustomerPackageStatus.expired: 'Expired',
  CustomerPackageStatus.refunded: 'Refunded',
  CustomerPackageStatus.transferred: 'Transferred',
  CustomerPackageStatus.unknownDefaultOpenApi: 'unknown_default_open_api',
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
