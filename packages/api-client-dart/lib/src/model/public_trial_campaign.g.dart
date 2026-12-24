// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_trial_campaign.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicTrialCampaignCWProxy {
  PublicTrialCampaign siteText(String siteText);

  PublicTrialCampaign endsOn(DateTime endsOn);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicTrialCampaign(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicTrialCampaign(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicTrialCampaign call({String siteText, DateTime endsOn});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicTrialCampaign.copyWith(...)` or call `instanceOfPublicTrialCampaign.copyWith.fieldName(value)` for a single field.
class _$PublicTrialCampaignCWProxyImpl implements _$PublicTrialCampaignCWProxy {
  const _$PublicTrialCampaignCWProxyImpl(this._value);

  final PublicTrialCampaign _value;

  @override
  PublicTrialCampaign siteText(String siteText) => call(siteText: siteText);

  @override
  PublicTrialCampaign endsOn(DateTime endsOn) => call(endsOn: endsOn);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicTrialCampaign(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicTrialCampaign(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicTrialCampaign call({
    Object? siteText = const $CopyWithPlaceholder(),
    Object? endsOn = const $CopyWithPlaceholder(),
  }) {
    return PublicTrialCampaign(
      siteText: siteText == const $CopyWithPlaceholder() || siteText == null
          ? _value.siteText
          // ignore: cast_nullable_to_non_nullable
          : siteText as String,
      endsOn: endsOn == const $CopyWithPlaceholder() || endsOn == null
          ? _value.endsOn
          // ignore: cast_nullable_to_non_nullable
          : endsOn as DateTime,
    );
  }
}

extension $PublicTrialCampaignCopyWith on PublicTrialCampaign {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicTrialCampaign.copyWith(...)` or `instanceOfPublicTrialCampaign.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicTrialCampaignCWProxy get copyWith =>
      _$PublicTrialCampaignCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicTrialCampaign _$PublicTrialCampaignFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PublicTrialCampaign', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['siteText', 'endsOn']);
      final val = PublicTrialCampaign(
        siteText: $checkedConvert('siteText', (v) => v as String),
        endsOn: $checkedConvert(
          'endsOn',
          (v) => const DateOnlyConverter().fromJson(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PublicTrialCampaignToJson(
  PublicTrialCampaign instance,
) => <String, dynamic>{
  'siteText': instance.siteText,
  'endsOn': const DateOnlyConverter().toJson(instance.endsOn),
};
