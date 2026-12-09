// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_loyalty_card.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerLoyaltyCardCWProxy {
  CustomerLoyaltyCard program(CustomerLoyaltyCardProgram? program);

  CustomerLoyaltyCard stampCount(int stampCount);

  CustomerLoyaltyCard remainingToReward(int? remainingToReward);

  CustomerLoyaltyCard rewards(List<CustomerLoyaltyReward> rewards);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerLoyaltyCard(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerLoyaltyCard(...).copyWith(id: 12, name: "My name")
  /// ```
  CustomerLoyaltyCard call({
    CustomerLoyaltyCardProgram? program,
    int stampCount,
    int? remainingToReward,
    List<CustomerLoyaltyReward> rewards,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomerLoyaltyCard.copyWith(...)` or call `instanceOfCustomerLoyaltyCard.copyWith.fieldName(value)` for a single field.
class _$CustomerLoyaltyCardCWProxyImpl implements _$CustomerLoyaltyCardCWProxy {
  const _$CustomerLoyaltyCardCWProxyImpl(this._value);

  final CustomerLoyaltyCard _value;

  @override
  CustomerLoyaltyCard program(CustomerLoyaltyCardProgram? program) =>
      call(program: program);

  @override
  CustomerLoyaltyCard stampCount(int stampCount) =>
      call(stampCount: stampCount);

  @override
  CustomerLoyaltyCard remainingToReward(int? remainingToReward) =>
      call(remainingToReward: remainingToReward);

  @override
  CustomerLoyaltyCard rewards(List<CustomerLoyaltyReward> rewards) =>
      call(rewards: rewards);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerLoyaltyCard(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerLoyaltyCard(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CustomerLoyaltyCard call({
    Object? program = const $CopyWithPlaceholder(),
    Object? stampCount = const $CopyWithPlaceholder(),
    Object? remainingToReward = const $CopyWithPlaceholder(),
    Object? rewards = const $CopyWithPlaceholder(),
  }) {
    return CustomerLoyaltyCard(
      program: program == const $CopyWithPlaceholder()
          ? _value.program
          // ignore: cast_nullable_to_non_nullable
          : program as CustomerLoyaltyCardProgram?,
      stampCount:
          stampCount == const $CopyWithPlaceholder() || stampCount == null
          ? _value.stampCount
          // ignore: cast_nullable_to_non_nullable
          : stampCount as int,
      remainingToReward: remainingToReward == const $CopyWithPlaceholder()
          ? _value.remainingToReward
          // ignore: cast_nullable_to_non_nullable
          : remainingToReward as int?,
      rewards: rewards == const $CopyWithPlaceholder() || rewards == null
          ? _value.rewards
          // ignore: cast_nullable_to_non_nullable
          : rewards as List<CustomerLoyaltyReward>,
    );
  }
}

extension $CustomerLoyaltyCardCopyWith on CustomerLoyaltyCard {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomerLoyaltyCard.copyWith(...)` or `instanceOfCustomerLoyaltyCard.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerLoyaltyCardCWProxy get copyWith =>
      _$CustomerLoyaltyCardCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerLoyaltyCard _$CustomerLoyaltyCardFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CustomerLoyaltyCard', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'program',
          'stampCount',
          'remainingToReward',
          'rewards',
        ],
      );
      final val = CustomerLoyaltyCard(
        program: $checkedConvert(
          'program',
          (v) => v == null
              ? null
              : CustomerLoyaltyCardProgram.fromJson(v as Map<String, dynamic>),
        ),
        stampCount: $checkedConvert('stampCount', (v) => (v as num).toInt()),
        remainingToReward: $checkedConvert(
          'remainingToReward',
          (v) => (v as num?)?.toInt(),
        ),
        rewards: $checkedConvert(
          'rewards',
          (v) => (v as List<dynamic>)
              .map(
                (e) =>
                    CustomerLoyaltyReward.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CustomerLoyaltyCardToJson(
  CustomerLoyaltyCard instance,
) => <String, dynamic>{
  'program': instance.program?.toJson(),
  'stampCount': instance.stampCount,
  'remainingToReward': instance.remainingToReward,
  'rewards': instance.rewards.map((e) => e.toJson()).toList(),
};
