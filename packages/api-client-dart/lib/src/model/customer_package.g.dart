// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_package.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerPackageCWProxy {
  CustomerPackage id(String id);

  CustomerPackage customer(CustomerRef customer);

  CustomerPackage packageId(String packageId);

  CustomerPackage packageName(String packageName);

  CustomerPackage branchId(String branchId);

  CustomerPackage isAvailableAllBranches(bool isAvailableAllBranches);

  CustomerPackage isTransferable(bool isTransferable);

  CustomerPackage price(Money price);

  CustomerPackage purchasedUtc(DateTime purchasedUtc);

  CustomerPackage expiresOn(DateTime expiresOn);

  CustomerPackage soldByStaffId(String? soldByStaffId);

  CustomerPackage soldByStaffName(String? soldByStaffName);

  CustomerPackage status(CustomerPackageStatus status);

  CustomerPackage items(List<CustomerPackageItemView> items);

  CustomerPackage totalSessions(int totalSessions);

  CustomerPackage remainingSessions(int remainingSessions);

  CustomerPackage refundedAmount(Money? refundedAmount);

  CustomerPackage refundedUtc(DateTime? refundedUtc);

  CustomerPackage transferredTo(CustomerRef? transferredTo);

  CustomerPackage transferredFrom(CustomerRef? transferredFrom);

  CustomerPackage transferredSessions(int? transferredSessions);

  CustomerPackage transferredUtc(DateTime? transferredUtc);

  CustomerPackage usages(List<PackageSessionUsageView>? usages);

  CustomerPackage version(String version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerPackage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerPackage(...).copyWith(id: 12, name: "My name")
  /// ```
  CustomerPackage call({
    String id,
    CustomerRef customer,
    String packageId,
    String packageName,
    String branchId,
    bool isAvailableAllBranches,
    bool isTransferable,
    Money price,
    DateTime purchasedUtc,
    DateTime expiresOn,
    String? soldByStaffId,
    String? soldByStaffName,
    CustomerPackageStatus status,
    List<CustomerPackageItemView> items,
    int totalSessions,
    int remainingSessions,
    Money? refundedAmount,
    DateTime? refundedUtc,
    CustomerRef? transferredTo,
    CustomerRef? transferredFrom,
    int? transferredSessions,
    DateTime? transferredUtc,
    List<PackageSessionUsageView>? usages,
    String version,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomerPackage.copyWith(...)` or call `instanceOfCustomerPackage.copyWith.fieldName(value)` for a single field.
class _$CustomerPackageCWProxyImpl implements _$CustomerPackageCWProxy {
  const _$CustomerPackageCWProxyImpl(this._value);

  final CustomerPackage _value;

  @override
  CustomerPackage id(String id) => call(id: id);

  @override
  CustomerPackage customer(CustomerRef customer) => call(customer: customer);

  @override
  CustomerPackage packageId(String packageId) => call(packageId: packageId);

  @override
  CustomerPackage packageName(String packageName) =>
      call(packageName: packageName);

  @override
  CustomerPackage branchId(String branchId) => call(branchId: branchId);

  @override
  CustomerPackage isAvailableAllBranches(bool isAvailableAllBranches) =>
      call(isAvailableAllBranches: isAvailableAllBranches);

  @override
  CustomerPackage isTransferable(bool isTransferable) =>
      call(isTransferable: isTransferable);

  @override
  CustomerPackage price(Money price) => call(price: price);

  @override
  CustomerPackage purchasedUtc(DateTime purchasedUtc) =>
      call(purchasedUtc: purchasedUtc);

  @override
  CustomerPackage expiresOn(DateTime expiresOn) => call(expiresOn: expiresOn);

  @override
  CustomerPackage soldByStaffId(String? soldByStaffId) =>
      call(soldByStaffId: soldByStaffId);

  @override
  CustomerPackage soldByStaffName(String? soldByStaffName) =>
      call(soldByStaffName: soldByStaffName);

  @override
  CustomerPackage status(CustomerPackageStatus status) => call(status: status);

  @override
  CustomerPackage items(List<CustomerPackageItemView> items) =>
      call(items: items);

  @override
  CustomerPackage totalSessions(int totalSessions) =>
      call(totalSessions: totalSessions);

  @override
  CustomerPackage remainingSessions(int remainingSessions) =>
      call(remainingSessions: remainingSessions);

  @override
  CustomerPackage refundedAmount(Money? refundedAmount) =>
      call(refundedAmount: refundedAmount);

  @override
  CustomerPackage refundedUtc(DateTime? refundedUtc) =>
      call(refundedUtc: refundedUtc);

  @override
  CustomerPackage transferredTo(CustomerRef? transferredTo) =>
      call(transferredTo: transferredTo);

  @override
  CustomerPackage transferredFrom(CustomerRef? transferredFrom) =>
      call(transferredFrom: transferredFrom);

  @override
  CustomerPackage transferredSessions(int? transferredSessions) =>
      call(transferredSessions: transferredSessions);

  @override
  CustomerPackage transferredUtc(DateTime? transferredUtc) =>
      call(transferredUtc: transferredUtc);

  @override
  CustomerPackage usages(List<PackageSessionUsageView>? usages) =>
      call(usages: usages);

  @override
  CustomerPackage version(String version) => call(version: version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerPackage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerPackage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CustomerPackage call({
    Object? id = const $CopyWithPlaceholder(),
    Object? customer = const $CopyWithPlaceholder(),
    Object? packageId = const $CopyWithPlaceholder(),
    Object? packageName = const $CopyWithPlaceholder(),
    Object? branchId = const $CopyWithPlaceholder(),
    Object? isAvailableAllBranches = const $CopyWithPlaceholder(),
    Object? isTransferable = const $CopyWithPlaceholder(),
    Object? price = const $CopyWithPlaceholder(),
    Object? purchasedUtc = const $CopyWithPlaceholder(),
    Object? expiresOn = const $CopyWithPlaceholder(),
    Object? soldByStaffId = const $CopyWithPlaceholder(),
    Object? soldByStaffName = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? items = const $CopyWithPlaceholder(),
    Object? totalSessions = const $CopyWithPlaceholder(),
    Object? remainingSessions = const $CopyWithPlaceholder(),
    Object? refundedAmount = const $CopyWithPlaceholder(),
    Object? refundedUtc = const $CopyWithPlaceholder(),
    Object? transferredTo = const $CopyWithPlaceholder(),
    Object? transferredFrom = const $CopyWithPlaceholder(),
    Object? transferredSessions = const $CopyWithPlaceholder(),
    Object? transferredUtc = const $CopyWithPlaceholder(),
    Object? usages = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return CustomerPackage(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      customer: customer == const $CopyWithPlaceholder() || customer == null
          ? _value.customer
          // ignore: cast_nullable_to_non_nullable
          : customer as CustomerRef,
      packageId: packageId == const $CopyWithPlaceholder() || packageId == null
          ? _value.packageId
          // ignore: cast_nullable_to_non_nullable
          : packageId as String,
      packageName:
          packageName == const $CopyWithPlaceholder() || packageName == null
          ? _value.packageName
          // ignore: cast_nullable_to_non_nullable
          : packageName as String,
      branchId: branchId == const $CopyWithPlaceholder() || branchId == null
          ? _value.branchId
          // ignore: cast_nullable_to_non_nullable
          : branchId as String,
      isAvailableAllBranches:
          isAvailableAllBranches == const $CopyWithPlaceholder() ||
              isAvailableAllBranches == null
          ? _value.isAvailableAllBranches
          // ignore: cast_nullable_to_non_nullable
          : isAvailableAllBranches as bool,
      isTransferable:
          isTransferable == const $CopyWithPlaceholder() ||
              isTransferable == null
          ? _value.isTransferable
          // ignore: cast_nullable_to_non_nullable
          : isTransferable as bool,
      price: price == const $CopyWithPlaceholder() || price == null
          ? _value.price
          // ignore: cast_nullable_to_non_nullable
          : price as Money,
      purchasedUtc:
          purchasedUtc == const $CopyWithPlaceholder() || purchasedUtc == null
          ? _value.purchasedUtc
          // ignore: cast_nullable_to_non_nullable
          : purchasedUtc as DateTime,
      expiresOn: expiresOn == const $CopyWithPlaceholder() || expiresOn == null
          ? _value.expiresOn
          // ignore: cast_nullable_to_non_nullable
          : expiresOn as DateTime,
      soldByStaffId: soldByStaffId == const $CopyWithPlaceholder()
          ? _value.soldByStaffId
          // ignore: cast_nullable_to_non_nullable
          : soldByStaffId as String?,
      soldByStaffName: soldByStaffName == const $CopyWithPlaceholder()
          ? _value.soldByStaffName
          // ignore: cast_nullable_to_non_nullable
          : soldByStaffName as String?,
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
      refundedAmount: refundedAmount == const $CopyWithPlaceholder()
          ? _value.refundedAmount
          // ignore: cast_nullable_to_non_nullable
          : refundedAmount as Money?,
      refundedUtc: refundedUtc == const $CopyWithPlaceholder()
          ? _value.refundedUtc
          // ignore: cast_nullable_to_non_nullable
          : refundedUtc as DateTime?,
      transferredTo: transferredTo == const $CopyWithPlaceholder()
          ? _value.transferredTo
          // ignore: cast_nullable_to_non_nullable
          : transferredTo as CustomerRef?,
      transferredFrom: transferredFrom == const $CopyWithPlaceholder()
          ? _value.transferredFrom
          // ignore: cast_nullable_to_non_nullable
          : transferredFrom as CustomerRef?,
      transferredSessions: transferredSessions == const $CopyWithPlaceholder()
          ? _value.transferredSessions
          // ignore: cast_nullable_to_non_nullable
          : transferredSessions as int?,
      transferredUtc: transferredUtc == const $CopyWithPlaceholder()
          ? _value.transferredUtc
          // ignore: cast_nullable_to_non_nullable
          : transferredUtc as DateTime?,
      usages: usages == const $CopyWithPlaceholder()
          ? _value.usages
          // ignore: cast_nullable_to_non_nullable
          : usages as List<PackageSessionUsageView>?,
      version: version == const $CopyWithPlaceholder() || version == null
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
    );
  }
}

extension $CustomerPackageCopyWith on CustomerPackage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomerPackage.copyWith(...)` or `instanceOfCustomerPackage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerPackageCWProxy get copyWith => _$CustomerPackageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerPackage _$CustomerPackageFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerPackage', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'customer',
      'packageId',
      'packageName',
      'branchId',
      'isAvailableAllBranches',
      'isTransferable',
      'price',
      'purchasedUtc',
      'expiresOn',
      'status',
      'items',
      'totalSessions',
      'remainingSessions',
      'version',
    ],
  );
  final val = CustomerPackage(
    id: $checkedConvert('id', (v) => v as String),
    customer: $checkedConvert(
      'customer',
      (v) => CustomerRef.fromJson(v as Map<String, dynamic>),
    ),
    packageId: $checkedConvert('packageId', (v) => v as String),
    packageName: $checkedConvert('packageName', (v) => v as String),
    branchId: $checkedConvert('branchId', (v) => v as String),
    isAvailableAllBranches: $checkedConvert(
      'isAvailableAllBranches',
      (v) => v as bool,
    ),
    isTransferable: $checkedConvert('isTransferable', (v) => v as bool),
    price: $checkedConvert(
      'price',
      (v) => Money.fromJson(v as Map<String, dynamic>),
    ),
    purchasedUtc: $checkedConvert(
      'purchasedUtc',
      (v) => DateTime.parse(v as String),
    ),
    expiresOn: $checkedConvert(
      'expiresOn',
      (v) => const DateOnlyConverter().fromJson(v as String),
    ),
    soldByStaffId: $checkedConvert('soldByStaffId', (v) => v as String?),
    soldByStaffName: $checkedConvert('soldByStaffName', (v) => v as String?),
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
            (e) => CustomerPackageItemView.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    totalSessions: $checkedConvert('totalSessions', (v) => (v as num).toInt()),
    remainingSessions: $checkedConvert(
      'remainingSessions',
      (v) => (v as num).toInt(),
    ),
    refundedAmount: $checkedConvert(
      'refundedAmount',
      (v) => v == null ? null : Money.fromJson(v as Map<String, dynamic>),
    ),
    refundedUtc: $checkedConvert(
      'refundedUtc',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    transferredTo: $checkedConvert(
      'transferredTo',
      (v) => v == null ? null : CustomerRef.fromJson(v as Map<String, dynamic>),
    ),
    transferredFrom: $checkedConvert(
      'transferredFrom',
      (v) => v == null ? null : CustomerRef.fromJson(v as Map<String, dynamic>),
    ),
    transferredSessions: $checkedConvert(
      'transferredSessions',
      (v) => (v as num?)?.toInt(),
    ),
    transferredUtc: $checkedConvert(
      'transferredUtc',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    usages: $checkedConvert(
      'usages',
      (v) => (v as List<dynamic>?)
          ?.map(
            (e) => PackageSessionUsageView.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    version: $checkedConvert('version', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$CustomerPackageToJson(CustomerPackage instance) =>
    <String, dynamic>{
      'id': instance.id,
      'customer': instance.customer.toJson(),
      'packageId': instance.packageId,
      'packageName': instance.packageName,
      'branchId': instance.branchId,
      'isAvailableAllBranches': instance.isAvailableAllBranches,
      'isTransferable': instance.isTransferable,
      'price': instance.price.toJson(),
      'purchasedUtc': instance.purchasedUtc.toIso8601String(),
      'expiresOn': const DateOnlyConverter().toJson(instance.expiresOn),
      'soldByStaffId': ?instance.soldByStaffId,
      'soldByStaffName': ?instance.soldByStaffName,
      'status': _$CustomerPackageStatusEnumMap[instance.status]!,
      'items': instance.items.map((e) => e.toJson()).toList(),
      'totalSessions': instance.totalSessions,
      'remainingSessions': instance.remainingSessions,
      'refundedAmount': ?instance.refundedAmount?.toJson(),
      'refundedUtc': ?instance.refundedUtc?.toIso8601String(),
      'transferredTo': ?instance.transferredTo?.toJson(),
      'transferredFrom': ?instance.transferredFrom?.toJson(),
      'transferredSessions': ?instance.transferredSessions,
      'transferredUtc': ?instance.transferredUtc?.toIso8601String(),
      'usages': ?instance.usages?.map((e) => e.toJson()).toList(),
      'version': instance.version,
    };

const _$CustomerPackageStatusEnumMap = {
  CustomerPackageStatus.active: 'Active',
  CustomerPackageStatus.expired: 'Expired',
  CustomerPackageStatus.refunded: 'Refunded',
  CustomerPackageStatus.transferred: 'Transferred',
  CustomerPackageStatus.unknownDefaultOpenApi: 'unknown_default_open_api',
};
