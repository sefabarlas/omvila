// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loyalty_card_progress.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LoyaltyCardProgressCWProxy {
  LoyaltyCardProgress stampCount(int stampCount);

  LoyaltyCardProgress stampTarget(int stampTarget);

  LoyaltyCardProgress remainingToReward(int remainingToReward);

  LoyaltyCardProgress rewardServiceName(String rewardServiceName);

  LoyaltyCardProgress rewards(List<LoyaltyRewardSummary> rewards);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LoyaltyCardProgress(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LoyaltyCardProgress(...).copyWith(id: 12, name: "My name")
  /// ```
  LoyaltyCardProgress call({
    int stampCount,
    int stampTarget,
    int remainingToReward,
    String rewardServiceName,
    List<LoyaltyRewardSummary> rewards,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfLoyaltyCardProgress.copyWith(...)` or call `instanceOfLoyaltyCardProgress.copyWith.fieldName(value)` for a single field.
class _$LoyaltyCardProgressCWProxyImpl implements _$LoyaltyCardProgressCWProxy {
  const _$LoyaltyCardProgressCWProxyImpl(this._value);

  final LoyaltyCardProgress _value;

  @override
  LoyaltyCardProgress stampCount(int stampCount) =>
      call(stampCount: stampCount);

  @override
  LoyaltyCardProgress stampTarget(int stampTarget) =>
      call(stampTarget: stampTarget);

  @override
  LoyaltyCardProgress remainingToReward(int remainingToReward) =>
      call(remainingToReward: remainingToReward);

  @override
  LoyaltyCardProgress rewardServiceName(String rewardServiceName) =>
      call(rewardServiceName: rewardServiceName);

  @override
  LoyaltyCardProgress rewards(List<LoyaltyRewardSummary> rewards) =>
      call(rewards: rewards);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LoyaltyCardProgress(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LoyaltyCardProgress(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  LoyaltyCardProgress call({
    Object? stampCount = const $CopyWithPlaceholder(),
    Object? stampTarget = const $CopyWithPlaceholder(),
    Object? remainingToReward = const $CopyWithPlaceholder(),
    Object? rewardServiceName = const $CopyWithPlaceholder(),
    Object? rewards = const $CopyWithPlaceholder(),
  }) {
    return LoyaltyCardProgress(
      stampCount:
          stampCount == const $CopyWithPlaceholder() || stampCount == null
          ? _value.stampCount
          // ignore: cast_nullable_to_non_nullable
          : stampCount as int,
      stampTarget:
          stampTarget == const $CopyWithPlaceholder() || stampTarget == null
          ? _value.stampTarget
          // ignore: cast_nullable_to_non_nullable
          : stampTarget as int,
      remainingToReward:
          remainingToReward == const $CopyWithPlaceholder() ||
              remainingToReward == null
          ? _value.remainingToReward
          // ignore: cast_nullable_to_non_nullable
          : remainingToReward as int,
      rewardServiceName:
          rewardServiceName == const $CopyWithPlaceholder() ||
              rewardServiceName == null
          ? _value.rewardServiceName
          // ignore: cast_nullable_to_non_nullable
          : rewardServiceName as String,
      rewards: rewards == const $CopyWithPlaceholder() || rewards == null
          ? _value.rewards
          // ignore: cast_nullable_to_non_nullable
          : rewards as List<LoyaltyRewardSummary>,
    );
  }
}

extension $LoyaltyCardProgressCopyWith on LoyaltyCardProgress {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfLoyaltyCardProgress.copyWith(...)` or `instanceOfLoyaltyCardProgress.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LoyaltyCardProgressCWProxy get copyWith =>
      _$LoyaltyCardProgressCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoyaltyCardProgress _$LoyaltyCardProgressFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('LoyaltyCardProgress', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'stampCount',
      'stampTarget',
      'remainingToReward',
      'rewardServiceName',
      'rewards',
    ],
  );
  final val = LoyaltyCardProgress(
    stampCount: $checkedConvert('stampCount', (v) => (v as num).toInt()),
    stampTarget: $checkedConvert('stampTarget', (v) => (v as num).toInt()),
    remainingToReward: $checkedConvert(
      'remainingToReward',
      (v) => (v as num).toInt(),
    ),
    rewardServiceName: $checkedConvert('rewardServiceName', (v) => v as String),
    rewards: $checkedConvert(
      'rewards',
      (v) => (v as List<dynamic>)
          .map((e) => LoyaltyRewardSummary.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$LoyaltyCardProgressToJson(
  LoyaltyCardProgress instance,
) => <String, dynamic>{
  'stampCount': instance.stampCount,
  'stampTarget': instance.stampTarget,
  'remainingToReward': instance.remainingToReward,
  'rewardServiceName': instance.rewardServiceName,
  'rewards': instance.rewards.map((e) => e.toJson()).toList(),
};
