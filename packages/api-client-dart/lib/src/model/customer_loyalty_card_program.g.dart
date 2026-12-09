// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_loyalty_card_program.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerLoyaltyCardProgramCWProxy {
  CustomerLoyaltyCardProgram stampTarget(int stampTarget);

  CustomerLoyaltyCardProgram rewardServiceName(String rewardServiceName);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerLoyaltyCardProgram(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerLoyaltyCardProgram(...).copyWith(id: 12, name: "My name")
  /// ```
  CustomerLoyaltyCardProgram call({int stampTarget, String rewardServiceName});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomerLoyaltyCardProgram.copyWith(...)` or call `instanceOfCustomerLoyaltyCardProgram.copyWith.fieldName(value)` for a single field.
class _$CustomerLoyaltyCardProgramCWProxyImpl
    implements _$CustomerLoyaltyCardProgramCWProxy {
  const _$CustomerLoyaltyCardProgramCWProxyImpl(this._value);

  final CustomerLoyaltyCardProgram _value;

  @override
  CustomerLoyaltyCardProgram stampTarget(int stampTarget) =>
      call(stampTarget: stampTarget);

  @override
  CustomerLoyaltyCardProgram rewardServiceName(String rewardServiceName) =>
      call(rewardServiceName: rewardServiceName);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerLoyaltyCardProgram(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerLoyaltyCardProgram(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CustomerLoyaltyCardProgram call({
    Object? stampTarget = const $CopyWithPlaceholder(),
    Object? rewardServiceName = const $CopyWithPlaceholder(),
  }) {
    return CustomerLoyaltyCardProgram(
      stampTarget:
          stampTarget == const $CopyWithPlaceholder() || stampTarget == null
          ? _value.stampTarget
          // ignore: cast_nullable_to_non_nullable
          : stampTarget as int,
      rewardServiceName:
          rewardServiceName == const $CopyWithPlaceholder() ||
              rewardServiceName == null
          ? _value.rewardServiceName
          // ignore: cast_nullable_to_non_nullable
          : rewardServiceName as String,
    );
  }
}

extension $CustomerLoyaltyCardProgramCopyWith on CustomerLoyaltyCardProgram {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomerLoyaltyCardProgram.copyWith(...)` or `instanceOfCustomerLoyaltyCardProgram.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerLoyaltyCardProgramCWProxy get copyWith =>
      _$CustomerLoyaltyCardProgramCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerLoyaltyCardProgram _$CustomerLoyaltyCardProgramFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerLoyaltyCardProgram', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['stampTarget', 'rewardServiceName']);
  final val = CustomerLoyaltyCardProgram(
    stampTarget: $checkedConvert('stampTarget', (v) => (v as num).toInt()),
    rewardServiceName: $checkedConvert('rewardServiceName', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$CustomerLoyaltyCardProgramToJson(
  CustomerLoyaltyCardProgram instance,
) => <String, dynamic>{
  'stampTarget': instance.stampTarget,
  'rewardServiceName': instance.rewardServiceName,
};
