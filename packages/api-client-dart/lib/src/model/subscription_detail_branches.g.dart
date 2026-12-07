// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_detail_branches.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SubscriptionDetailBranchesCWProxy {
  SubscriptionDetailBranches count(int count);

  SubscriptionDetailBranches included(int? included);

  SubscriptionDetailBranches extra(int extra);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SubscriptionDetailBranches(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SubscriptionDetailBranches(...).copyWith(id: 12, name: "My name")
  /// ```
  SubscriptionDetailBranches call({int count, int? included, int extra});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfSubscriptionDetailBranches.copyWith(...)` or call `instanceOfSubscriptionDetailBranches.copyWith.fieldName(value)` for a single field.
class _$SubscriptionDetailBranchesCWProxyImpl
    implements _$SubscriptionDetailBranchesCWProxy {
  const _$SubscriptionDetailBranchesCWProxyImpl(this._value);

  final SubscriptionDetailBranches _value;

  @override
  SubscriptionDetailBranches count(int count) => call(count: count);

  @override
  SubscriptionDetailBranches included(int? included) =>
      call(included: included);

  @override
  SubscriptionDetailBranches extra(int extra) => call(extra: extra);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SubscriptionDetailBranches(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SubscriptionDetailBranches(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  SubscriptionDetailBranches call({
    Object? count = const $CopyWithPlaceholder(),
    Object? included = const $CopyWithPlaceholder(),
    Object? extra = const $CopyWithPlaceholder(),
  }) {
    return SubscriptionDetailBranches(
      count: count == const $CopyWithPlaceholder() || count == null
          ? _value.count
          // ignore: cast_nullable_to_non_nullable
          : count as int,
      included: included == const $CopyWithPlaceholder()
          ? _value.included
          // ignore: cast_nullable_to_non_nullable
          : included as int?,
      extra: extra == const $CopyWithPlaceholder() || extra == null
          ? _value.extra
          // ignore: cast_nullable_to_non_nullable
          : extra as int,
    );
  }
}

extension $SubscriptionDetailBranchesCopyWith on SubscriptionDetailBranches {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfSubscriptionDetailBranches.copyWith(...)` or `instanceOfSubscriptionDetailBranches.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SubscriptionDetailBranchesCWProxy get copyWith =>
      _$SubscriptionDetailBranchesCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubscriptionDetailBranches _$SubscriptionDetailBranchesFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SubscriptionDetailBranches', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['count', 'included', 'extra']);
  final val = SubscriptionDetailBranches(
    count: $checkedConvert('count', (v) => (v as num).toInt()),
    included: $checkedConvert('included', (v) => (v as num?)?.toInt()),
    extra: $checkedConvert('extra', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$SubscriptionDetailBranchesToJson(
  SubscriptionDetailBranches instance,
) => <String, dynamic>{
  'count': instance.count,
  'included': instance.included,
  'extra': instance.extra,
};
