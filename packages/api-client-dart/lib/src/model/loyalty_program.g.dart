// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loyalty_program.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LoyaltyProgramCWProxy {
  LoyaltyProgram configured(bool configured);

  LoyaltyProgram isEnabled(bool isEnabled);

  LoyaltyProgram stampTarget(int stampTarget);

  LoyaltyProgram stampTargetMin(int stampTargetMin);

  LoyaltyProgram stampTargetMax(int stampTargetMax);

  LoyaltyProgram rewardService(LoyaltyProgramRewardService? rewardService);

  LoyaltyProgram eligibleScope(LoyaltyEligibleScope eligibleScope);

  LoyaltyProgram eligibleServiceIds(List<String> eligibleServiceIds);

  LoyaltyProgram rewardValidityDays(
    LoyaltyProgramRewardValidityDaysEnum? rewardValidityDays,
  );

  LoyaltyProgram version(String version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LoyaltyProgram(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LoyaltyProgram(...).copyWith(id: 12, name: "My name")
  /// ```
  LoyaltyProgram call({
    bool configured,
    bool isEnabled,
    int stampTarget,
    int stampTargetMin,
    int stampTargetMax,
    LoyaltyProgramRewardService? rewardService,
    LoyaltyEligibleScope eligibleScope,
    List<String> eligibleServiceIds,
    LoyaltyProgramRewardValidityDaysEnum? rewardValidityDays,
    String version,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfLoyaltyProgram.copyWith(...)` or call `instanceOfLoyaltyProgram.copyWith.fieldName(value)` for a single field.
class _$LoyaltyProgramCWProxyImpl implements _$LoyaltyProgramCWProxy {
  const _$LoyaltyProgramCWProxyImpl(this._value);

  final LoyaltyProgram _value;

  @override
  LoyaltyProgram configured(bool configured) => call(configured: configured);

  @override
  LoyaltyProgram isEnabled(bool isEnabled) => call(isEnabled: isEnabled);

  @override
  LoyaltyProgram stampTarget(int stampTarget) => call(stampTarget: stampTarget);

  @override
  LoyaltyProgram stampTargetMin(int stampTargetMin) =>
      call(stampTargetMin: stampTargetMin);

  @override
  LoyaltyProgram stampTargetMax(int stampTargetMax) =>
      call(stampTargetMax: stampTargetMax);

  @override
  LoyaltyProgram rewardService(LoyaltyProgramRewardService? rewardService) =>
      call(rewardService: rewardService);

  @override
  LoyaltyProgram eligibleScope(LoyaltyEligibleScope eligibleScope) =>
      call(eligibleScope: eligibleScope);

  @override
  LoyaltyProgram eligibleServiceIds(List<String> eligibleServiceIds) =>
      call(eligibleServiceIds: eligibleServiceIds);

  @override
  LoyaltyProgram rewardValidityDays(
    LoyaltyProgramRewardValidityDaysEnum? rewardValidityDays,
  ) => call(rewardValidityDays: rewardValidityDays);

  @override
  LoyaltyProgram version(String version) => call(version: version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LoyaltyProgram(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LoyaltyProgram(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  LoyaltyProgram call({
    Object? configured = const $CopyWithPlaceholder(),
    Object? isEnabled = const $CopyWithPlaceholder(),
    Object? stampTarget = const $CopyWithPlaceholder(),
    Object? stampTargetMin = const $CopyWithPlaceholder(),
    Object? stampTargetMax = const $CopyWithPlaceholder(),
    Object? rewardService = const $CopyWithPlaceholder(),
    Object? eligibleScope = const $CopyWithPlaceholder(),
    Object? eligibleServiceIds = const $CopyWithPlaceholder(),
    Object? rewardValidityDays = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return LoyaltyProgram(
      configured:
          configured == const $CopyWithPlaceholder() || configured == null
          ? _value.configured
          // ignore: cast_nullable_to_non_nullable
          : configured as bool,
      isEnabled: isEnabled == const $CopyWithPlaceholder() || isEnabled == null
          ? _value.isEnabled
          // ignore: cast_nullable_to_non_nullable
          : isEnabled as bool,
      stampTarget:
          stampTarget == const $CopyWithPlaceholder() || stampTarget == null
          ? _value.stampTarget
          // ignore: cast_nullable_to_non_nullable
          : stampTarget as int,
      stampTargetMin:
          stampTargetMin == const $CopyWithPlaceholder() ||
              stampTargetMin == null
          ? _value.stampTargetMin
          // ignore: cast_nullable_to_non_nullable
          : stampTargetMin as int,
      stampTargetMax:
          stampTargetMax == const $CopyWithPlaceholder() ||
              stampTargetMax == null
          ? _value.stampTargetMax
          // ignore: cast_nullable_to_non_nullable
          : stampTargetMax as int,
      rewardService: rewardService == const $CopyWithPlaceholder()
          ? _value.rewardService
          // ignore: cast_nullable_to_non_nullable
          : rewardService as LoyaltyProgramRewardService?,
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
          : rewardValidityDays as LoyaltyProgramRewardValidityDaysEnum?,
      version: version == const $CopyWithPlaceholder() || version == null
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
    );
  }
}

extension $LoyaltyProgramCopyWith on LoyaltyProgram {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfLoyaltyProgram.copyWith(...)` or `instanceOfLoyaltyProgram.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LoyaltyProgramCWProxy get copyWith => _$LoyaltyProgramCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoyaltyProgram _$LoyaltyProgramFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LoyaltyProgram', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'configured',
          'isEnabled',
          'stampTarget',
          'stampTargetMin',
          'stampTargetMax',
          'rewardService',
          'eligibleScope',
          'eligibleServiceIds',
          'rewardValidityDays',
          'version',
        ],
      );
      final val = LoyaltyProgram(
        configured: $checkedConvert('configured', (v) => v as bool),
        isEnabled: $checkedConvert('isEnabled', (v) => v as bool),
        stampTarget: $checkedConvert('stampTarget', (v) => (v as num).toInt()),
        stampTargetMin: $checkedConvert(
          'stampTargetMin',
          (v) => (v as num).toInt(),
        ),
        stampTargetMax: $checkedConvert(
          'stampTargetMax',
          (v) => (v as num).toInt(),
        ),
        rewardService: $checkedConvert(
          'rewardService',
          (v) => v == null
              ? null
              : LoyaltyProgramRewardService.fromJson(v as Map<String, dynamic>),
        ),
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
            _$LoyaltyProgramRewardValidityDaysEnumEnumMap,
            v,
            unknownValue:
                LoyaltyProgramRewardValidityDaysEnum.unknownDefaultOpenApi,
          ),
        ),
        version: $checkedConvert('version', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$LoyaltyProgramToJson(LoyaltyProgram instance) =>
    <String, dynamic>{
      'configured': instance.configured,
      'isEnabled': instance.isEnabled,
      'stampTarget': instance.stampTarget,
      'stampTargetMin': instance.stampTargetMin,
      'stampTargetMax': instance.stampTargetMax,
      'rewardService': instance.rewardService?.toJson(),
      'eligibleScope': _$LoyaltyEligibleScopeEnumMap[instance.eligibleScope]!,
      'eligibleServiceIds': instance.eligibleServiceIds,
      'rewardValidityDays':
          _$LoyaltyProgramRewardValidityDaysEnumEnumMap[instance
              .rewardValidityDays],
      'version': instance.version,
    };

const _$LoyaltyEligibleScopeEnumMap = {
  LoyaltyEligibleScope.allServices: 'AllServices',
  LoyaltyEligibleScope.selectedServices: 'SelectedServices',
  LoyaltyEligibleScope.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$LoyaltyProgramRewardValidityDaysEnumEnumMap = {
  LoyaltyProgramRewardValidityDaysEnum.number90: 90,
  LoyaltyProgramRewardValidityDaysEnum.number180: 180,
  LoyaltyProgramRewardValidityDaysEnum.number365: 365,
  LoyaltyProgramRewardValidityDaysEnum.unknownDefaultOpenApi: 11184809,
};
