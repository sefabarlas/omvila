// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_plan_option.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SubscriptionPlanOptionCWProxy {
  SubscriptionPlanOption code(String code);

  SubscriptionPlanOption name(String name);

  SubscriptionPlanOption description(String? description);

  SubscriptionPlanOption monthlyPrice(Money? monthlyPrice);

  SubscriptionPlanOption yearlyPrice(Money? yearlyPrice);

  SubscriptionPlanOption monthlyTotal(Money? monthlyTotal);

  SubscriptionPlanOption yearlyTotal(Money? yearlyTotal);

  SubscriptionPlanOption staffLimit(int? staffLimit);

  SubscriptionPlanOption includedBranchCount(int? includedBranchCount);

  SubscriptionPlanOption extraBranchPrice(Money? extraBranchPrice);

  SubscriptionPlanOption staffLimitExceeded(bool staffLimitExceeded);

  SubscriptionPlanOption branchLimitExceeded(bool branchLimitExceeded);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SubscriptionPlanOption(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SubscriptionPlanOption(...).copyWith(id: 12, name: "My name")
  /// ```
  SubscriptionPlanOption call({
    String code,
    String name,
    String? description,
    Money? monthlyPrice,
    Money? yearlyPrice,
    Money? monthlyTotal,
    Money? yearlyTotal,
    int? staffLimit,
    int? includedBranchCount,
    Money? extraBranchPrice,
    bool staffLimitExceeded,
    bool branchLimitExceeded,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfSubscriptionPlanOption.copyWith(...)` or call `instanceOfSubscriptionPlanOption.copyWith.fieldName(value)` for a single field.
class _$SubscriptionPlanOptionCWProxyImpl
    implements _$SubscriptionPlanOptionCWProxy {
  const _$SubscriptionPlanOptionCWProxyImpl(this._value);

  final SubscriptionPlanOption _value;

  @override
  SubscriptionPlanOption code(String code) => call(code: code);

  @override
  SubscriptionPlanOption name(String name) => call(name: name);

  @override
  SubscriptionPlanOption description(String? description) =>
      call(description: description);

  @override
  SubscriptionPlanOption monthlyPrice(Money? monthlyPrice) =>
      call(monthlyPrice: monthlyPrice);

  @override
  SubscriptionPlanOption yearlyPrice(Money? yearlyPrice) =>
      call(yearlyPrice: yearlyPrice);

  @override
  SubscriptionPlanOption monthlyTotal(Money? monthlyTotal) =>
      call(monthlyTotal: monthlyTotal);

  @override
  SubscriptionPlanOption yearlyTotal(Money? yearlyTotal) =>
      call(yearlyTotal: yearlyTotal);

  @override
  SubscriptionPlanOption staffLimit(int? staffLimit) =>
      call(staffLimit: staffLimit);

  @override
  SubscriptionPlanOption includedBranchCount(int? includedBranchCount) =>
      call(includedBranchCount: includedBranchCount);

  @override
  SubscriptionPlanOption extraBranchPrice(Money? extraBranchPrice) =>
      call(extraBranchPrice: extraBranchPrice);

  @override
  SubscriptionPlanOption staffLimitExceeded(bool staffLimitExceeded) =>
      call(staffLimitExceeded: staffLimitExceeded);

  @override
  SubscriptionPlanOption branchLimitExceeded(bool branchLimitExceeded) =>
      call(branchLimitExceeded: branchLimitExceeded);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SubscriptionPlanOption(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SubscriptionPlanOption(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  SubscriptionPlanOption call({
    Object? code = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? description = const $CopyWithPlaceholder(),
    Object? monthlyPrice = const $CopyWithPlaceholder(),
    Object? yearlyPrice = const $CopyWithPlaceholder(),
    Object? monthlyTotal = const $CopyWithPlaceholder(),
    Object? yearlyTotal = const $CopyWithPlaceholder(),
    Object? staffLimit = const $CopyWithPlaceholder(),
    Object? includedBranchCount = const $CopyWithPlaceholder(),
    Object? extraBranchPrice = const $CopyWithPlaceholder(),
    Object? staffLimitExceeded = const $CopyWithPlaceholder(),
    Object? branchLimitExceeded = const $CopyWithPlaceholder(),
  }) {
    return SubscriptionPlanOption(
      code: code == const $CopyWithPlaceholder() || code == null
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      description: description == const $CopyWithPlaceholder()
          ? _value.description
          // ignore: cast_nullable_to_non_nullable
          : description as String?,
      monthlyPrice: monthlyPrice == const $CopyWithPlaceholder()
          ? _value.monthlyPrice
          // ignore: cast_nullable_to_non_nullable
          : monthlyPrice as Money?,
      yearlyPrice: yearlyPrice == const $CopyWithPlaceholder()
          ? _value.yearlyPrice
          // ignore: cast_nullable_to_non_nullable
          : yearlyPrice as Money?,
      monthlyTotal: monthlyTotal == const $CopyWithPlaceholder()
          ? _value.monthlyTotal
          // ignore: cast_nullable_to_non_nullable
          : monthlyTotal as Money?,
      yearlyTotal: yearlyTotal == const $CopyWithPlaceholder()
          ? _value.yearlyTotal
          // ignore: cast_nullable_to_non_nullable
          : yearlyTotal as Money?,
      staffLimit: staffLimit == const $CopyWithPlaceholder()
          ? _value.staffLimit
          // ignore: cast_nullable_to_non_nullable
          : staffLimit as int?,
      includedBranchCount: includedBranchCount == const $CopyWithPlaceholder()
          ? _value.includedBranchCount
          // ignore: cast_nullable_to_non_nullable
          : includedBranchCount as int?,
      extraBranchPrice: extraBranchPrice == const $CopyWithPlaceholder()
          ? _value.extraBranchPrice
          // ignore: cast_nullable_to_non_nullable
          : extraBranchPrice as Money?,
      staffLimitExceeded:
          staffLimitExceeded == const $CopyWithPlaceholder() ||
              staffLimitExceeded == null
          ? _value.staffLimitExceeded
          // ignore: cast_nullable_to_non_nullable
          : staffLimitExceeded as bool,
      branchLimitExceeded:
          branchLimitExceeded == const $CopyWithPlaceholder() ||
              branchLimitExceeded == null
          ? _value.branchLimitExceeded
          // ignore: cast_nullable_to_non_nullable
          : branchLimitExceeded as bool,
    );
  }
}

extension $SubscriptionPlanOptionCopyWith on SubscriptionPlanOption {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfSubscriptionPlanOption.copyWith(...)` or `instanceOfSubscriptionPlanOption.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SubscriptionPlanOptionCWProxy get copyWith =>
      _$SubscriptionPlanOptionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubscriptionPlanOption _$SubscriptionPlanOptionFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SubscriptionPlanOption', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'code',
      'name',
      'description',
      'monthlyPrice',
      'yearlyPrice',
      'monthlyTotal',
      'yearlyTotal',
      'staffLimit',
      'includedBranchCount',
      'extraBranchPrice',
      'staffLimitExceeded',
      'branchLimitExceeded',
    ],
  );
  final val = SubscriptionPlanOption(
    code: $checkedConvert('code', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    description: $checkedConvert('description', (v) => v as String?),
    monthlyPrice: $checkedConvert(
      'monthlyPrice',
      (v) => v == null ? null : Money.fromJson(v as Map<String, dynamic>),
    ),
    yearlyPrice: $checkedConvert(
      'yearlyPrice',
      (v) => v == null ? null : Money.fromJson(v as Map<String, dynamic>),
    ),
    monthlyTotal: $checkedConvert(
      'monthlyTotal',
      (v) => v == null ? null : Money.fromJson(v as Map<String, dynamic>),
    ),
    yearlyTotal: $checkedConvert(
      'yearlyTotal',
      (v) => v == null ? null : Money.fromJson(v as Map<String, dynamic>),
    ),
    staffLimit: $checkedConvert('staffLimit', (v) => (v as num?)?.toInt()),
    includedBranchCount: $checkedConvert(
      'includedBranchCount',
      (v) => (v as num?)?.toInt(),
    ),
    extraBranchPrice: $checkedConvert(
      'extraBranchPrice',
      (v) => v == null ? null : Money.fromJson(v as Map<String, dynamic>),
    ),
    staffLimitExceeded: $checkedConvert('staffLimitExceeded', (v) => v as bool),
    branchLimitExceeded: $checkedConvert(
      'branchLimitExceeded',
      (v) => v as bool,
    ),
  );
  return val;
});

Map<String, dynamic> _$SubscriptionPlanOptionToJson(
  SubscriptionPlanOption instance,
) => <String, dynamic>{
  'code': instance.code,
  'name': instance.name,
  'description': instance.description,
  'monthlyPrice': instance.monthlyPrice?.toJson(),
  'yearlyPrice': instance.yearlyPrice?.toJson(),
  'monthlyTotal': instance.monthlyTotal?.toJson(),
  'yearlyTotal': instance.yearlyTotal?.toJson(),
  'staffLimit': instance.staffLimit,
  'includedBranchCount': instance.includedBranchCount,
  'extraBranchPrice': instance.extraBranchPrice?.toJson(),
  'staffLimitExceeded': instance.staffLimitExceeded,
  'branchLimitExceeded': instance.branchLimitExceeded,
};
