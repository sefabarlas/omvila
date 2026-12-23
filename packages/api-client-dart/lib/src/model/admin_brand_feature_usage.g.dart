// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_brand_feature_usage.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminBrandFeatureUsageCWProxy {
  AdminBrandFeatureUsage feature(AdminBrandFeature feature);

  AdminBrandFeatureUsage inUse(bool inUse);

  AdminBrandFeatureUsage configured(bool configured);

  AdminBrandFeatureUsage count(int count);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandFeatureUsage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandFeatureUsage(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminBrandFeatureUsage call({
    AdminBrandFeature feature,
    bool inUse,
    bool configured,
    int count,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminBrandFeatureUsage.copyWith(...)` or call `instanceOfAdminBrandFeatureUsage.copyWith.fieldName(value)` for a single field.
class _$AdminBrandFeatureUsageCWProxyImpl
    implements _$AdminBrandFeatureUsageCWProxy {
  const _$AdminBrandFeatureUsageCWProxyImpl(this._value);

  final AdminBrandFeatureUsage _value;

  @override
  AdminBrandFeatureUsage feature(AdminBrandFeature feature) =>
      call(feature: feature);

  @override
  AdminBrandFeatureUsage inUse(bool inUse) => call(inUse: inUse);

  @override
  AdminBrandFeatureUsage configured(bool configured) =>
      call(configured: configured);

  @override
  AdminBrandFeatureUsage count(int count) => call(count: count);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandFeatureUsage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandFeatureUsage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminBrandFeatureUsage call({
    Object? feature = const $CopyWithPlaceholder(),
    Object? inUse = const $CopyWithPlaceholder(),
    Object? configured = const $CopyWithPlaceholder(),
    Object? count = const $CopyWithPlaceholder(),
  }) {
    return AdminBrandFeatureUsage(
      feature: feature == const $CopyWithPlaceholder() || feature == null
          ? _value.feature
          // ignore: cast_nullable_to_non_nullable
          : feature as AdminBrandFeature,
      inUse: inUse == const $CopyWithPlaceholder() || inUse == null
          ? _value.inUse
          // ignore: cast_nullable_to_non_nullable
          : inUse as bool,
      configured:
          configured == const $CopyWithPlaceholder() || configured == null
          ? _value.configured
          // ignore: cast_nullable_to_non_nullable
          : configured as bool,
      count: count == const $CopyWithPlaceholder() || count == null
          ? _value.count
          // ignore: cast_nullable_to_non_nullable
          : count as int,
    );
  }
}

extension $AdminBrandFeatureUsageCopyWith on AdminBrandFeatureUsage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminBrandFeatureUsage.copyWith(...)` or `instanceOfAdminBrandFeatureUsage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminBrandFeatureUsageCWProxy get copyWith =>
      _$AdminBrandFeatureUsageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminBrandFeatureUsage _$AdminBrandFeatureUsageFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminBrandFeatureUsage', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['feature', 'inUse', 'configured', 'count'],
  );
  final val = AdminBrandFeatureUsage(
    feature: $checkedConvert(
      'feature',
      (v) => $enumDecode(
        _$AdminBrandFeatureEnumMap,
        v,
        unknownValue: AdminBrandFeature.unknownDefaultOpenApi,
      ),
    ),
    inUse: $checkedConvert('inUse', (v) => v as bool),
    configured: $checkedConvert('configured', (v) => v as bool),
    count: $checkedConvert('count', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$AdminBrandFeatureUsageToJson(
  AdminBrandFeatureUsage instance,
) => <String, dynamic>{
  'feature': _$AdminBrandFeatureEnumMap[instance.feature]!,
  'inUse': instance.inUse,
  'configured': instance.configured,
  'count': instance.count,
};

const _$AdminBrandFeatureEnumMap = {
  AdminBrandFeature.deposit: 'Deposit',
  AdminBrandFeature.cashRegister: 'CashRegister',
  AdminBrandFeature.packages: 'Packages',
  AdminBrandFeature.loyaltyCard: 'LoyaltyCard',
  AdminBrandFeature.giftVouchers: 'GiftVouchers',
  AdminBrandFeature.productSales: 'ProductSales',
  AdminBrandFeature.businessApp: 'BusinessApp',
  AdminBrandFeature.unknownDefaultOpenApi: 'unknown_default_open_api',
};
