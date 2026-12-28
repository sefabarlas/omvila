// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_plan_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SubscriptionPlanListCWProxy {
  SubscriptionPlanList items(List<SubscriptionPlanOption> items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SubscriptionPlanList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SubscriptionPlanList(...).copyWith(id: 12, name: "My name")
  /// ```
  SubscriptionPlanList call({List<SubscriptionPlanOption> items});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfSubscriptionPlanList.copyWith(...)` or call `instanceOfSubscriptionPlanList.copyWith.fieldName(value)` for a single field.
class _$SubscriptionPlanListCWProxyImpl
    implements _$SubscriptionPlanListCWProxy {
  const _$SubscriptionPlanListCWProxyImpl(this._value);

  final SubscriptionPlanList _value;

  @override
  SubscriptionPlanList items(List<SubscriptionPlanOption> items) =>
      call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SubscriptionPlanList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SubscriptionPlanList(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  SubscriptionPlanList call({Object? items = const $CopyWithPlaceholder()}) {
    return SubscriptionPlanList(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<SubscriptionPlanOption>,
    );
  }
}

extension $SubscriptionPlanListCopyWith on SubscriptionPlanList {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfSubscriptionPlanList.copyWith(...)` or `instanceOfSubscriptionPlanList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SubscriptionPlanListCWProxy get copyWith =>
      _$SubscriptionPlanListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubscriptionPlanList _$SubscriptionPlanListFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SubscriptionPlanList', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items']);
  final val = SubscriptionPlanList(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map(
            (e) => SubscriptionPlanOption.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$SubscriptionPlanListToJson(
  SubscriptionPlanList instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
