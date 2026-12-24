// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_trial_campaign_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminTrialCampaignInputCWProxy {
  AdminTrialCampaignInput name(String name);

  AdminTrialCampaignInput startsOn(DateTime startsOn);

  AdminTrialCampaignInput endsOn(DateTime endsOn);

  AdminTrialCampaignInput trialDays(int trialDays);

  AdminTrialCampaignInput trialCredits(int trialCredits);

  AdminTrialCampaignInput siteText(String siteText);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminTrialCampaignInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminTrialCampaignInput(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminTrialCampaignInput call({
    String name,
    DateTime startsOn,
    DateTime endsOn,
    int trialDays,
    int trialCredits,
    String siteText,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminTrialCampaignInput.copyWith(...)` or call `instanceOfAdminTrialCampaignInput.copyWith.fieldName(value)` for a single field.
class _$AdminTrialCampaignInputCWProxyImpl
    implements _$AdminTrialCampaignInputCWProxy {
  const _$AdminTrialCampaignInputCWProxyImpl(this._value);

  final AdminTrialCampaignInput _value;

  @override
  AdminTrialCampaignInput name(String name) => call(name: name);

  @override
  AdminTrialCampaignInput startsOn(DateTime startsOn) =>
      call(startsOn: startsOn);

  @override
  AdminTrialCampaignInput endsOn(DateTime endsOn) => call(endsOn: endsOn);

  @override
  AdminTrialCampaignInput trialDays(int trialDays) =>
      call(trialDays: trialDays);

  @override
  AdminTrialCampaignInput trialCredits(int trialCredits) =>
      call(trialCredits: trialCredits);

  @override
  AdminTrialCampaignInput siteText(String siteText) => call(siteText: siteText);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminTrialCampaignInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminTrialCampaignInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminTrialCampaignInput call({
    Object? name = const $CopyWithPlaceholder(),
    Object? startsOn = const $CopyWithPlaceholder(),
    Object? endsOn = const $CopyWithPlaceholder(),
    Object? trialDays = const $CopyWithPlaceholder(),
    Object? trialCredits = const $CopyWithPlaceholder(),
    Object? siteText = const $CopyWithPlaceholder(),
  }) {
    return AdminTrialCampaignInput(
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
    );
  }
}

extension $AdminTrialCampaignInputCopyWith on AdminTrialCampaignInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminTrialCampaignInput.copyWith(...)` or `instanceOfAdminTrialCampaignInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminTrialCampaignInputCWProxy get copyWith =>
      _$AdminTrialCampaignInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminTrialCampaignInput _$AdminTrialCampaignInputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminTrialCampaignInput', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'name',
      'startsOn',
      'endsOn',
      'trialDays',
      'trialCredits',
      'siteText',
    ],
  );
  final val = AdminTrialCampaignInput(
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
    trialCredits: $checkedConvert('trialCredits', (v) => (v as num).toInt()),
    siteText: $checkedConvert('siteText', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$AdminTrialCampaignInputToJson(
  AdminTrialCampaignInput instance,
) => <String, dynamic>{
  'name': instance.name,
  'startsOn': const DateOnlyConverter().toJson(instance.startsOn),
  'endsOn': const DateOnlyConverter().toJson(instance.endsOn),
  'trialDays': instance.trialDays,
  'trialCredits': instance.trialCredits,
  'siteText': instance.siteText,
};
