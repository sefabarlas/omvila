// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_trial_campaign.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminTrialCampaignCWProxy {
  AdminTrialCampaign id(String id);

  AdminTrialCampaign name(String name);

  AdminTrialCampaign startsOn(DateTime startsOn);

  AdminTrialCampaign endsOn(DateTime endsOn);

  AdminTrialCampaign trialDays(int trialDays);

  AdminTrialCampaign trialCredits(int trialCredits);

  AdminTrialCampaign siteText(String siteText);

  AdminTrialCampaign status(TrialCampaignStatus status);

  AdminTrialCampaign signupCount(int signupCount);

  AdminTrialCampaign version(String version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminTrialCampaign(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminTrialCampaign(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminTrialCampaign call({
    String id,
    String name,
    DateTime startsOn,
    DateTime endsOn,
    int trialDays,
    int trialCredits,
    String siteText,
    TrialCampaignStatus status,
    int signupCount,
    String version,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminTrialCampaign.copyWith(...)` or call `instanceOfAdminTrialCampaign.copyWith.fieldName(value)` for a single field.
class _$AdminTrialCampaignCWProxyImpl implements _$AdminTrialCampaignCWProxy {
  const _$AdminTrialCampaignCWProxyImpl(this._value);

  final AdminTrialCampaign _value;

  @override
  AdminTrialCampaign id(String id) => call(id: id);

  @override
  AdminTrialCampaign name(String name) => call(name: name);

  @override
  AdminTrialCampaign startsOn(DateTime startsOn) => call(startsOn: startsOn);

  @override
  AdminTrialCampaign endsOn(DateTime endsOn) => call(endsOn: endsOn);

  @override
  AdminTrialCampaign trialDays(int trialDays) => call(trialDays: trialDays);

  @override
  AdminTrialCampaign trialCredits(int trialCredits) =>
      call(trialCredits: trialCredits);

  @override
  AdminTrialCampaign siteText(String siteText) => call(siteText: siteText);

  @override
  AdminTrialCampaign status(TrialCampaignStatus status) => call(status: status);

  @override
  AdminTrialCampaign signupCount(int signupCount) =>
      call(signupCount: signupCount);

  @override
  AdminTrialCampaign version(String version) => call(version: version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminTrialCampaign(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminTrialCampaign(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminTrialCampaign call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? startsOn = const $CopyWithPlaceholder(),
    Object? endsOn = const $CopyWithPlaceholder(),
    Object? trialDays = const $CopyWithPlaceholder(),
    Object? trialCredits = const $CopyWithPlaceholder(),
    Object? siteText = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? signupCount = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return AdminTrialCampaign(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      startsOn: startsOn == const $CopyWithPlaceholder() || startsOn == null
          ? _value.startsOn
          // ignore: cast_nullable_to_non_nullable
          : startsOn as DateTime,
      endsOn: endsOn == const $CopyWithPlaceholder() || endsOn == null
          ? _value.endsOn
          // ignore: cast_nullable_to_non_nullable
          : endsOn as DateTime,
      trialDays: trialDays == const $CopyWithPlaceholder() || trialDays == null
          ? _value.trialDays
          // ignore: cast_nullable_to_non_nullable
          : trialDays as int,
      trialCredits:
          trialCredits == const $CopyWithPlaceholder() || trialCredits == null
          ? _value.trialCredits
          // ignore: cast_nullable_to_non_nullable
          : trialCredits as int,
      siteText: siteText == const $CopyWithPlaceholder() || siteText == null
          ? _value.siteText
          // ignore: cast_nullable_to_non_nullable
          : siteText as String,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as TrialCampaignStatus,
      signupCount:
          signupCount == const $CopyWithPlaceholder() || signupCount == null
          ? _value.signupCount
          // ignore: cast_nullable_to_non_nullable
          : signupCount as int,
      version: version == const $CopyWithPlaceholder() || version == null
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
    );
  }
}

extension $AdminTrialCampaignCopyWith on AdminTrialCampaign {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminTrialCampaign.copyWith(...)` or `instanceOfAdminTrialCampaign.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminTrialCampaignCWProxy get copyWith =>
      _$AdminTrialCampaignCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminTrialCampaign _$AdminTrialCampaignFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminTrialCampaign', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'name',
          'startsOn',
          'endsOn',
          'trialDays',
          'trialCredits',
          'siteText',
          'status',
          'signupCount',
          'version',
        ],
      );
      final val = AdminTrialCampaign(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        startsOn: $checkedConvert(
          'startsOn',
          (v) => const DateOnlyConverter().fromJson(v as String),
        ),
        endsOn: $checkedConvert(
          'endsOn',
          (v) => const DateOnlyConverter().fromJson(v as String),
        ),
        trialDays: $checkedConvert('trialDays', (v) => (v as num).toInt()),
        trialCredits: $checkedConvert(
          'trialCredits',
          (v) => (v as num).toInt(),
        ),
        siteText: $checkedConvert('siteText', (v) => v as String),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(
            _$TrialCampaignStatusEnumMap,
            v,
            unknownValue: TrialCampaignStatus.unknownDefaultOpenApi,
          ),
        ),
        signupCount: $checkedConvert('signupCount', (v) => (v as num).toInt()),
        version: $checkedConvert('version', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$AdminTrialCampaignToJson(AdminTrialCampaign instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'startsOn': const DateOnlyConverter().toJson(instance.startsOn),
      'endsOn': const DateOnlyConverter().toJson(instance.endsOn),
      'trialDays': instance.trialDays,
      'trialCredits': instance.trialCredits,
      'siteText': instance.siteText,
      'status': _$TrialCampaignStatusEnumMap[instance.status]!,
      'signupCount': instance.signupCount,
      'version': instance.version,
    };

const _$TrialCampaignStatusEnumMap = {
  TrialCampaignStatus.planned: 'Planned',
  TrialCampaignStatus.active: 'Active',
  TrialCampaignStatus.ended: 'Ended',
  TrialCampaignStatus.unknownDefaultOpenApi: 'unknown_default_open_api',
};
