// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loyalty_program_reward_service.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LoyaltyProgramRewardServiceCWProxy {
  LoyaltyProgramRewardService id(String id);

  LoyaltyProgramRewardService name(String name);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LoyaltyProgramRewardService(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LoyaltyProgramRewardService(...).copyWith(id: 12, name: "My name")
  /// ```
  LoyaltyProgramRewardService call({String id, String name});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfLoyaltyProgramRewardService.copyWith(...)` or call `instanceOfLoyaltyProgramRewardService.copyWith.fieldName(value)` for a single field.
class _$LoyaltyProgramRewardServiceCWProxyImpl
    implements _$LoyaltyProgramRewardServiceCWProxy {
  const _$LoyaltyProgramRewardServiceCWProxyImpl(this._value);

  final LoyaltyProgramRewardService _value;

  @override
  LoyaltyProgramRewardService id(String id) => call(id: id);

  @override
  LoyaltyProgramRewardService name(String name) => call(name: name);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LoyaltyProgramRewardService(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LoyaltyProgramRewardService(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  LoyaltyProgramRewardService call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
  }) {
    return LoyaltyProgramRewardService(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
    );
  }
}

extension $LoyaltyProgramRewardServiceCopyWith on LoyaltyProgramRewardService {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfLoyaltyProgramRewardService.copyWith(...)` or `instanceOfLoyaltyProgramRewardService.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LoyaltyProgramRewardServiceCWProxy get copyWith =>
      _$LoyaltyProgramRewardServiceCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoyaltyProgramRewardService _$LoyaltyProgramRewardServiceFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('LoyaltyProgramRewardService', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['id', 'name']);
  final val = LoyaltyProgramRewardService(
    id: $checkedConvert('id', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$LoyaltyProgramRewardServiceToJson(
  LoyaltyProgramRewardService instance,
) => <String, dynamic>{'id': instance.id, 'name': instance.name};
