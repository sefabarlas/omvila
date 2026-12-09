// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_loyalty_reward.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerLoyaltyRewardCWProxy {
  CustomerLoyaltyReward id(String id);

  CustomerLoyaltyReward serviceId(String serviceId);

  CustomerLoyaltyReward serviceName(String serviceName);

  CustomerLoyaltyReward earnedUtc(DateTime earnedUtc);

  CustomerLoyaltyReward expiresOn(DateTime? expiresOn);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerLoyaltyReward(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerLoyaltyReward(...).copyWith(id: 12, name: "My name")
  /// ```
  CustomerLoyaltyReward call({
    String id,
    String serviceId,
    String serviceName,
    DateTime earnedUtc,
    DateTime? expiresOn,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomerLoyaltyReward.copyWith(...)` or call `instanceOfCustomerLoyaltyReward.copyWith.fieldName(value)` for a single field.
class _$CustomerLoyaltyRewardCWProxyImpl
    implements _$CustomerLoyaltyRewardCWProxy {
  const _$CustomerLoyaltyRewardCWProxyImpl(this._value);

  final CustomerLoyaltyReward _value;

  @override
  CustomerLoyaltyReward id(String id) => call(id: id);

  @override
  CustomerLoyaltyReward serviceId(String serviceId) =>
      call(serviceId: serviceId);

  @override
  CustomerLoyaltyReward serviceName(String serviceName) =>
      call(serviceName: serviceName);

  @override
  CustomerLoyaltyReward earnedUtc(DateTime earnedUtc) =>
      call(earnedUtc: earnedUtc);

  @override
  CustomerLoyaltyReward expiresOn(DateTime? expiresOn) =>
      call(expiresOn: expiresOn);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerLoyaltyReward(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerLoyaltyReward(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CustomerLoyaltyReward call({
    Object? id = const $CopyWithPlaceholder(),
    Object? serviceId = const $CopyWithPlaceholder(),
    Object? serviceName = const $CopyWithPlaceholder(),
    Object? earnedUtc = const $CopyWithPlaceholder(),
    Object? expiresOn = const $CopyWithPlaceholder(),
  }) {
    return CustomerLoyaltyReward(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      serviceId: serviceId == const $CopyWithPlaceholder() || serviceId == null
          ? _value.serviceId
          // ignore: cast_nullable_to_non_nullable
          : serviceId as String,
      serviceName:
          serviceName == const $CopyWithPlaceholder() || serviceName == null
          ? _value.serviceName
          // ignore: cast_nullable_to_non_nullable
          : serviceName as String,
      earnedUtc: earnedUtc == const $CopyWithPlaceholder() || earnedUtc == null
          ? _value.earnedUtc
          // ignore: cast_nullable_to_non_nullable
          : earnedUtc as DateTime,
      expiresOn: expiresOn == const $CopyWithPlaceholder()
          ? _value.expiresOn
          // ignore: cast_nullable_to_non_nullable
          : expiresOn as DateTime?,
    );
  }
}

extension $CustomerLoyaltyRewardCopyWith on CustomerLoyaltyReward {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomerLoyaltyReward.copyWith(...)` or `instanceOfCustomerLoyaltyReward.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerLoyaltyRewardCWProxy get copyWith =>
      _$CustomerLoyaltyRewardCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerLoyaltyReward _$CustomerLoyaltyRewardFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerLoyaltyReward', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'serviceId',
      'serviceName',
      'earnedUtc',
      'expiresOn',
    ],
  );
  final val = CustomerLoyaltyReward(
    id: $checkedConvert('id', (v) => v as String),
    serviceId: $checkedConvert('serviceId', (v) => v as String),
    serviceName: $checkedConvert('serviceName', (v) => v as String),
    earnedUtc: $checkedConvert('earnedUtc', (v) => DateTime.parse(v as String)),
    expiresOn: $checkedConvert(
      'expiresOn',
      (v) => _$JsonConverterFromJson<String, DateTime>(
        v,
        const DateOnlyConverter().fromJson,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$CustomerLoyaltyRewardToJson(
  CustomerLoyaltyReward instance,
) => <String, dynamic>{
  'id': instance.id,
  'serviceId': instance.serviceId,
  'serviceName': instance.serviceName,
  'earnedUtc': instance.earnedUtc.toIso8601String(),
  'expiresOn': _$JsonConverterToJson<String, DateTime>(
    instance.expiresOn,
    const DateOnlyConverter().toJson,
  ),
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
