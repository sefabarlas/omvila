// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loyalty_reward_redemption_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LoyaltyRewardRedemptionRequestCWProxy {
  LoyaltyRewardRedemptionRequest appointmentItemId(String appointmentItemId);

  LoyaltyRewardRedemptionRequest loyaltyRewardId(String loyaltyRewardId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LoyaltyRewardRedemptionRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LoyaltyRewardRedemptionRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  LoyaltyRewardRedemptionRequest call({
    String appointmentItemId,
    String loyaltyRewardId,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfLoyaltyRewardRedemptionRequest.copyWith(...)` or call `instanceOfLoyaltyRewardRedemptionRequest.copyWith.fieldName(value)` for a single field.
class _$LoyaltyRewardRedemptionRequestCWProxyImpl
    implements _$LoyaltyRewardRedemptionRequestCWProxy {
  const _$LoyaltyRewardRedemptionRequestCWProxyImpl(this._value);

  final LoyaltyRewardRedemptionRequest _value;

  @override
  LoyaltyRewardRedemptionRequest appointmentItemId(String appointmentItemId) =>
      call(appointmentItemId: appointmentItemId);

  @override
  LoyaltyRewardRedemptionRequest loyaltyRewardId(String loyaltyRewardId) =>
      call(loyaltyRewardId: loyaltyRewardId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LoyaltyRewardRedemptionRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LoyaltyRewardRedemptionRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  LoyaltyRewardRedemptionRequest call({
    Object? appointmentItemId = const $CopyWithPlaceholder(),
    Object? loyaltyRewardId = const $CopyWithPlaceholder(),
  }) {
    return LoyaltyRewardRedemptionRequest(
      appointmentItemId:
          appointmentItemId == const $CopyWithPlaceholder() ||
              appointmentItemId == null
          ? _value.appointmentItemId
          // ignore: cast_nullable_to_non_nullable
          : appointmentItemId as String,
      loyaltyRewardId:
          loyaltyRewardId == const $CopyWithPlaceholder() ||
              loyaltyRewardId == null
          ? _value.loyaltyRewardId
          // ignore: cast_nullable_to_non_nullable
          : loyaltyRewardId as String,
    );
  }
}

extension $LoyaltyRewardRedemptionRequestCopyWith
    on LoyaltyRewardRedemptionRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfLoyaltyRewardRedemptionRequest.copyWith(...)` or `instanceOfLoyaltyRewardRedemptionRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LoyaltyRewardRedemptionRequestCWProxy get copyWith =>
      _$LoyaltyRewardRedemptionRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoyaltyRewardRedemptionRequest _$LoyaltyRewardRedemptionRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('LoyaltyRewardRedemptionRequest', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['appointmentItemId', 'loyaltyRewardId'],
  );
  final val = LoyaltyRewardRedemptionRequest(
    appointmentItemId: $checkedConvert('appointmentItemId', (v) => v as String),
    loyaltyRewardId: $checkedConvert('loyaltyRewardId', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$LoyaltyRewardRedemptionRequestToJson(
  LoyaltyRewardRedemptionRequest instance,
) => <String, dynamic>{
  'appointmentItemId': instance.appointmentItemId,
  'loyaltyRewardId': instance.loyaltyRewardId,
};
