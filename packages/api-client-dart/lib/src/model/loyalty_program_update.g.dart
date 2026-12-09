// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loyalty_program_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LoyaltyProgramUpdateCWProxy {
  LoyaltyProgramUpdate isEnabled(bool isEnabled);

  LoyaltyProgramUpdate stampTarget(int stampTarget);

  LoyaltyProgramUpdate rewardServiceId(String? rewardServiceId);

  LoyaltyProgramUpdate eligibleScope(LoyaltyEligibleScope eligibleScope);

  LoyaltyProgramUpdate eligibleServiceIds(List<String> eligibleServiceIds);

  LoyaltyProgramUpdate rewardValidityDays(
    LoyaltyProgramUpdateRewardValidityDaysEnum? rewardValidityDays,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LoyaltyProgramUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LoyaltyProgramUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  LoyaltyProgramUpdate call({
    bool isEnabled,
    int stampTarget,
    String? rewardServiceId,
    LoyaltyEligibleScope eligibleScope,
    List<String> eligibleServiceIds,
    LoyaltyProgramUpdateRewardValidityDaysEnum? rewardValidityDays,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfLoyaltyProgramUpdate.copyWith(...)` or call `instanceOfLoyaltyProgramUpdate.copyWith.fieldName(value)` for a single field.
class _$LoyaltyProgramUpdateCWProxyImpl
    implements _$LoyaltyProgramUpdateCWProxy {
  const _$LoyaltyProgramUpdateCWProxyImpl(this._value);

  final LoyaltyProgramUpdate _value;

  @override
  LoyaltyProgramUpdate isEnabled(bool isEnabled) => call(isEnabled: isEnabled);

  @override
  LoyaltyProgramUpdate stampTarget(int stampTarget) =>
      call(stampTarget: stampTarget);

  @override
  LoyaltyProgramUpdate rewardServiceId(String? rewardServiceId) =>
      call(rewardServiceId: rewardServiceId);

  @override
  LoyaltyProgramUpdate eligibleScope(LoyaltyEligibleScope eligibleScope) =>
      call(eligibleScope: eligibleScope);

  @override
  LoyaltyProgramUpdate eligibleServiceIds(List<String> eligibleServiceIds) =>
      call(eligibleServiceIds: eligibleServiceIds);

  @override
  LoyaltyProgramUpdate rewardValidityDays(
    LoyaltyProgramUpdateRewardValidityDaysEnum? rewardValidityDays,
  ) => call(rewardValidityDays: rewardValidityDays);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LoyaltyProgramUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LoyaltyProgramUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  LoyaltyProgramUpdate call({
    Object? isEnabled = const $CopyWithPlaceholder(),
    Object? stampTarget = const $CopyWithPlaceholder(),
    Object? rewardServiceId = const $CopyWithPlaceholder(),
    Object? eligibleScope = const $CopyWithPlaceholder(),
    Object? eligibleServiceIds = const $CopyWithPlaceholder(),
    Object? rewardValidityDays = const $CopyWithPlaceholder(),
  }) {
    return LoyaltyProgramUpdate(
      isEnabled: isEnabled == const $CopyWithPlaceholder() || isEnabled == null
          ? _value.isEnabled
          // ignore: cast_nullable_to_non_nullable
          : isEnabled as bool,
      stampTarget:
          stampTarget == const $CopyWithPlaceholder() || stampTarget == null
          ? _value.stampTarget
          // ignore: cast_nullable_to_non_nullable
          : stampTarget as int,
      rewardServiceId: rewardServiceId == const $CopyWithPlaceholder()
          ? _value.rewardServiceId
          // ignore: cast_nullable_to_non_nullable
          : rewardServiceId as String?,
      eligibleScope:
          eligibleScope == const $CopyWithPlaceholder() || eligibleScope == null
          ? _value.eligibleScope
          // ignore: cast_nullable_to_non_nullable
          : eligibleScope as LoyaltyEligibleScope,
      eligibleServiceIds:
          eligibleServiceIds == const $CopyWithPlaceholder() ||
              eligibleServiceIds == null
          ? _value.eligibleServiceIds
          // ignore: cast_nullable_to_non_nullable
          : eligibleServiceIds as List<String>,
      rewardValidityDays: rewardValidityDays == const $CopyWithPlaceholder()
          ? _value.rewardValidityDays
          // ignore: cast_nullable_to_non_nullable
          : rewardValidityDays as LoyaltyProgramUpdateRewardValidityDaysEnum?,
    );
  }
}

extension $LoyaltyProgramUpdateCopyWith on LoyaltyProgramUpdate {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfLoyaltyProgramUpdate.copyWith(...)` or `instanceOfLoyaltyProgramUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LoyaltyProgramUpdateCWProxy get copyWith =>
      _$LoyaltyProgramUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoyaltyProgramUpdate _$LoyaltyProgramUpdateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('LoyaltyProgramUpdate', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'isEnabled',
      'stampTarget',
      'rewardServiceId',
      'eligibleScope',
      'eligibleServiceIds',
      'rewardValidityDays',
    ],
  );
  final val = LoyaltyProgramUpdate(
    isEnabled: $checkedConvert('isEnabled', (v) => v as bool),
    stampTarget: $checkedConvert('stampTarget', (v) => (v as num).toInt()),
    rewardServiceId: $checkedConvert('rewardServiceId', (v) => v as String?),
    eligibleScope: $checkedConvert(
      'eligibleScope',
      (v) => $enumDecode(
        _$LoyaltyEligibleScopeEnumMap,
        v,
        unknownValue: LoyaltyEligibleScope.unknownDefaultOpenApi,
      ),
    ),
    eligibleServiceIds: $checkedConvert(
      'eligibleServiceIds',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    rewardValidityDays: $checkedConvert(
      'rewardValidityDays',
      (v) => $enumDecodeNullable(
        _$LoyaltyProgramUpdateRewardValidityDaysEnumEnumMap,
        v,
        unknownValue:
            LoyaltyProgramUpdateRewardValidityDaysEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$LoyaltyProgramUpdateToJson(
  LoyaltyProgramUpdate instance,
) => <String, dynamic>{
  'isEnabled': instance.isEnabled,
  'stampTarget': instance.stampTarget,
  'rewardServiceId': instance.rewardServiceId,
  'eligibleScope': _$LoyaltyEligibleScopeEnumMap[instance.eligibleScope]!,
  'eligibleServiceIds': instance.eligibleServiceIds,
  'rewardValidityDays':
      _$LoyaltyProgramUpdateRewardValidityDaysEnumEnumMap[instance
          .rewardValidityDays],
};

const _$LoyaltyEligibleScopeEnumMap = {
  LoyaltyEligibleScope.allServices: 'AllServices',
  LoyaltyEligibleScope.selectedServices: 'SelectedServices',
  LoyaltyEligibleScope.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$LoyaltyProgramUpdateRewardValidityDaysEnumEnumMap = {
  LoyaltyProgramUpdateRewardValidityDaysEnum.number90: 90,
  LoyaltyProgramUpdateRewardValidityDaysEnum.number180: 180,
  LoyaltyProgramUpdateRewardValidityDaysEnum.number365: 365,
  LoyaltyProgramUpdateRewardValidityDaysEnum.unknownDefaultOpenApi: 11184809,
};
