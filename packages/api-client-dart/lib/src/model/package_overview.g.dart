// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'package_overview.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PackageOverviewCWProxy {
  PackageOverview activeCustomerPackages(int activeCustomerPackages);

  PackageOverview remainingSessions(int remainingSessions);

  PackageOverview soldThisMonth(int soldThisMonth);

  PackageOverview soldThisMonthAmount(Money soldThisMonthAmount);

  PackageOverview expiringSoon(int expiringSoon);

  PackageOverview usageRatePercent(num? usageRatePercent);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PackageOverview(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PackageOverview(...).copyWith(id: 12, name: "My name")
  /// ```
  PackageOverview call({
    int activeCustomerPackages,
    int remainingSessions,
    int soldThisMonth,
    Money soldThisMonthAmount,
    int expiringSoon,
    num? usageRatePercent,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPackageOverview.copyWith(...)` or call `instanceOfPackageOverview.copyWith.fieldName(value)` for a single field.
class _$PackageOverviewCWProxyImpl implements _$PackageOverviewCWProxy {
  const _$PackageOverviewCWProxyImpl(this._value);

  final PackageOverview _value;

  @override
  PackageOverview activeCustomerPackages(int activeCustomerPackages) =>
      call(activeCustomerPackages: activeCustomerPackages);

  @override
  PackageOverview remainingSessions(int remainingSessions) =>
      call(remainingSessions: remainingSessions);

  @override
  PackageOverview soldThisMonth(int soldThisMonth) =>
      call(soldThisMonth: soldThisMonth);

  @override
  PackageOverview soldThisMonthAmount(Money soldThisMonthAmount) =>
      call(soldThisMonthAmount: soldThisMonthAmount);

  @override
  PackageOverview expiringSoon(int expiringSoon) =>
      call(expiringSoon: expiringSoon);

  @override
  PackageOverview usageRatePercent(num? usageRatePercent) =>
      call(usageRatePercent: usageRatePercent);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PackageOverview(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PackageOverview(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PackageOverview call({
    Object? activeCustomerPackages = const $CopyWithPlaceholder(),
    Object? remainingSessions = const $CopyWithPlaceholder(),
    Object? soldThisMonth = const $CopyWithPlaceholder(),
    Object? soldThisMonthAmount = const $CopyWithPlaceholder(),
    Object? expiringSoon = const $CopyWithPlaceholder(),
    Object? usageRatePercent = const $CopyWithPlaceholder(),
  }) {
    return PackageOverview(
      activeCustomerPackages:
          activeCustomerPackages == const $CopyWithPlaceholder() ||
              activeCustomerPackages == null
          ? _value.activeCustomerPackages
          // ignore: cast_nullable_to_non_nullable
          : activeCustomerPackages as int,
      remainingSessions:
          remainingSessions == const $CopyWithPlaceholder() ||
              remainingSessions == null
          ? _value.remainingSessions
          // ignore: cast_nullable_to_non_nullable
          : remainingSessions as int,
      soldThisMonth:
          soldThisMonth == const $CopyWithPlaceholder() || soldThisMonth == null
          ? _value.soldThisMonth
          // ignore: cast_nullable_to_non_nullable
          : soldThisMonth as int,
      soldThisMonthAmount:
          soldThisMonthAmount == const $CopyWithPlaceholder() ||
              soldThisMonthAmount == null
          ? _value.soldThisMonthAmount
          // ignore: cast_nullable_to_non_nullable
          : soldThisMonthAmount as Money,
      expiringSoon:
          expiringSoon == const $CopyWithPlaceholder() || expiringSoon == null
          ? _value.expiringSoon
          // ignore: cast_nullable_to_non_nullable
          : expiringSoon as int,
      usageRatePercent: usageRatePercent == const $CopyWithPlaceholder()
          ? _value.usageRatePercent
          // ignore: cast_nullable_to_non_nullable
          : usageRatePercent as num?,
    );
  }
}

extension $PackageOverviewCopyWith on PackageOverview {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPackageOverview.copyWith(...)` or `instanceOfPackageOverview.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PackageOverviewCWProxy get copyWith => _$PackageOverviewCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PackageOverview _$PackageOverviewFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PackageOverview', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'activeCustomerPackages',
      'remainingSessions',
      'soldThisMonth',
      'soldThisMonthAmount',
      'expiringSoon',
    ],
  );
  final val = PackageOverview(
    activeCustomerPackages: $checkedConvert(
      'activeCustomerPackages',
      (v) => (v as num).toInt(),
    ),
    remainingSessions: $checkedConvert(
      'remainingSessions',
      (v) => (v as num).toInt(),
    ),
    soldThisMonth: $checkedConvert('soldThisMonth', (v) => (v as num).toInt()),
    soldThisMonthAmount: $checkedConvert(
      'soldThisMonthAmount',
      (v) => Money.fromJson(v as Map<String, dynamic>),
    ),
    expiringSoon: $checkedConvert('expiringSoon', (v) => (v as num).toInt()),
    usageRatePercent: $checkedConvert('usageRatePercent', (v) => v as num?),
  );
  return val;
});

Map<String, dynamic> _$PackageOverviewToJson(PackageOverview instance) =>
    <String, dynamic>{
      'activeCustomerPackages': instance.activeCustomerPackages,
      'remainingSessions': instance.remainingSessions,
      'soldThisMonth': instance.soldThisMonth,
      'soldThisMonthAmount': instance.soldThisMonthAmount.toJson(),
      'expiringSoon': instance.expiringSoon,
      'usageRatePercent': ?instance.usageRatePercent,
    };
