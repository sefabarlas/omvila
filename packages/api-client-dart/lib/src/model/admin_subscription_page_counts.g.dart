// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_subscription_page_counts.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminSubscriptionPageCountsCWProxy {
  AdminSubscriptionPageCounts active(int active);

  AdminSubscriptionPageCounts trialing(int trialing);

  AdminSubscriptionPageCounts trialEndingThisWeek(int trialEndingThisWeek);

  AdminSubscriptionPageCounts pastDue(int pastDue);

  AdminSubscriptionPageCounts readOnly(int readOnly);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminSubscriptionPageCounts(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminSubscriptionPageCounts(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminSubscriptionPageCounts call({
    int active,
    int trialing,
    int trialEndingThisWeek,
    int pastDue,
    int readOnly,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminSubscriptionPageCounts.copyWith(...)` or call `instanceOfAdminSubscriptionPageCounts.copyWith.fieldName(value)` for a single field.
class _$AdminSubscriptionPageCountsCWProxyImpl
    implements _$AdminSubscriptionPageCountsCWProxy {
  const _$AdminSubscriptionPageCountsCWProxyImpl(this._value);

  final AdminSubscriptionPageCounts _value;

  @override
  AdminSubscriptionPageCounts active(int active) => call(active: active);

  @override
  AdminSubscriptionPageCounts trialing(int trialing) =>
      call(trialing: trialing);

  @override
  AdminSubscriptionPageCounts trialEndingThisWeek(int trialEndingThisWeek) =>
      call(trialEndingThisWeek: trialEndingThisWeek);

  @override
  AdminSubscriptionPageCounts pastDue(int pastDue) => call(pastDue: pastDue);

  @override
  AdminSubscriptionPageCounts readOnly(int readOnly) =>
      call(readOnly: readOnly);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminSubscriptionPageCounts(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminSubscriptionPageCounts(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminSubscriptionPageCounts call({
    Object? active = const $CopyWithPlaceholder(),
    Object? trialing = const $CopyWithPlaceholder(),
    Object? trialEndingThisWeek = const $CopyWithPlaceholder(),
    Object? pastDue = const $CopyWithPlaceholder(),
    Object? readOnly = const $CopyWithPlaceholder(),
  }) {
    return AdminSubscriptionPageCounts(
      active: active == const $CopyWithPlaceholder() || active == null
          ? _value.active
          // ignore: cast_nullable_to_non_nullable
          : active as int,
      trialing: trialing == const $CopyWithPlaceholder() || trialing == null
          ? _value.trialing
          // ignore: cast_nullable_to_non_nullable
          : trialing as int,
      trialEndingThisWeek:
          trialEndingThisWeek == const $CopyWithPlaceholder() ||
              trialEndingThisWeek == null
          ? _value.trialEndingThisWeek
          // ignore: cast_nullable_to_non_nullable
          : trialEndingThisWeek as int,
      pastDue: pastDue == const $CopyWithPlaceholder() || pastDue == null
          ? _value.pastDue
          // ignore: cast_nullable_to_non_nullable
          : pastDue as int,
      readOnly: readOnly == const $CopyWithPlaceholder() || readOnly == null
          ? _value.readOnly
          // ignore: cast_nullable_to_non_nullable
          : readOnly as int,
    );
  }
}

extension $AdminSubscriptionPageCountsCopyWith on AdminSubscriptionPageCounts {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminSubscriptionPageCounts.copyWith(...)` or `instanceOfAdminSubscriptionPageCounts.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminSubscriptionPageCountsCWProxy get copyWith =>
      _$AdminSubscriptionPageCountsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminSubscriptionPageCounts _$AdminSubscriptionPageCountsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminSubscriptionPageCounts', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'active',
      'trialing',
      'trialEndingThisWeek',
      'pastDue',
      'readOnly',
    ],
  );
  final val = AdminSubscriptionPageCounts(
    active: $checkedConvert('active', (v) => (v as num).toInt()),
    trialing: $checkedConvert('trialing', (v) => (v as num).toInt()),
    trialEndingThisWeek: $checkedConvert(
      'trialEndingThisWeek',
      (v) => (v as num).toInt(),
    ),
    pastDue: $checkedConvert('pastDue', (v) => (v as num).toInt()),
    readOnly: $checkedConvert('readOnly', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$AdminSubscriptionPageCountsToJson(
  AdminSubscriptionPageCounts instance,
) => <String, dynamic>{
  'active': instance.active,
  'trialing': instance.trialing,
  'trialEndingThisWeek': instance.trialEndingThisWeek,
  'pastDue': instance.pastDue,
  'readOnly': instance.readOnly,
};
