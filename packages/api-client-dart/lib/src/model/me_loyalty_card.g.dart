// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_loyalty_card.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeLoyaltyCardCWProxy {
  MeLoyaltyCard stampCount(int stampCount);

  MeLoyaltyCard stampTarget(int stampTarget);

  MeLoyaltyCard remainingToReward(int remainingToReward);

  MeLoyaltyCard rewardServiceName(String rewardServiceName);

  MeLoyaltyCard rewards(List<LoyaltyRewardSummary> rewards);

  MeLoyaltyCard brand(MeBrandRef brand);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeLoyaltyCard(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeLoyaltyCard(...).copyWith(id: 12, name: "My name")
  /// ```
  MeLoyaltyCard call({
    int stampCount,
    int stampTarget,
    int remainingToReward,
    String rewardServiceName,
    List<LoyaltyRewardSummary> rewards,
    MeBrandRef brand,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMeLoyaltyCard.copyWith(...)` or call `instanceOfMeLoyaltyCard.copyWith.fieldName(value)` for a single field.
class _$MeLoyaltyCardCWProxyImpl implements _$MeLoyaltyCardCWProxy {
  const _$MeLoyaltyCardCWProxyImpl(this._value);

  final MeLoyaltyCard _value;

  @override
  MeLoyaltyCard stampCount(int stampCount) => call(stampCount: stampCount);

  @override
  MeLoyaltyCard stampTarget(int stampTarget) => call(stampTarget: stampTarget);

  @override
  MeLoyaltyCard remainingToReward(int remainingToReward) =>
      call(remainingToReward: remainingToReward);

  @override
  MeLoyaltyCard rewardServiceName(String rewardServiceName) =>
      call(rewardServiceName: rewardServiceName);

  @override
  MeLoyaltyCard rewards(List<LoyaltyRewardSummary> rewards) =>
      call(rewards: rewards);

  @override
  MeLoyaltyCard brand(MeBrandRef brand) => call(brand: brand);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeLoyaltyCard(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeLoyaltyCard(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MeLoyaltyCard call({
    Object? stampCount = const $CopyWithPlaceholder(),
    Object? stampTarget = const $CopyWithPlaceholder(),
    Object? remainingToReward = const $CopyWithPlaceholder(),
    Object? rewardServiceName = const $CopyWithPlaceholder(),
    Object? rewards = const $CopyWithPlaceholder(),
    Object? brand = const $CopyWithPlaceholder(),
  }) {
    return MeLoyaltyCard(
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
      brand: brand == const $CopyWithPlaceholder() || brand == null
          ? _value.brand
          // ignore: cast_nullable_to_non_nullable
          : brand as MeBrandRef,
    );
  }
}

extension $MeLoyaltyCardCopyWith on MeLoyaltyCard {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMeLoyaltyCard.copyWith(...)` or `instanceOfMeLoyaltyCard.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeLoyaltyCardCWProxy get copyWith => _$MeLoyaltyCardCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeLoyaltyCard _$MeLoyaltyCardFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MeLoyaltyCard', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'stampCount',
      'stampTarget',
      'remainingToReward',
      'rewardServiceName',
      'rewards',
      'brand',
    ],
  );
  final val = MeLoyaltyCard(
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
    brand: $checkedConvert(
      'brand',
      (v) => MeBrandRef.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$MeLoyaltyCardToJson(MeLoyaltyCard instance) =>
    <String, dynamic>{
      'stampCount': instance.stampCount,
      'stampTarget': instance.stampTarget,
      'remainingToReward': instance.remainingToReward,
      'rewardServiceName': instance.rewardServiceName,
      'rewards': instance.rewards.map((e) => e.toJson()).toList(),
      'brand': instance.brand.toJson(),
    };
