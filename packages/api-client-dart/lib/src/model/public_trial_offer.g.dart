// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_trial_offer.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicTrialOfferCWProxy {
  PublicTrialOffer trialDays(int trialDays);

  PublicTrialOffer trialCredits(int? trialCredits);

  PublicTrialOffer campaign(PublicTrialCampaign? campaign);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicTrialOffer(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicTrialOffer(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicTrialOffer call({
    int trialDays,
    int? trialCredits,
    PublicTrialCampaign? campaign,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicTrialOffer.copyWith(...)` or call `instanceOfPublicTrialOffer.copyWith.fieldName(value)` for a single field.
class _$PublicTrialOfferCWProxyImpl implements _$PublicTrialOfferCWProxy {
  const _$PublicTrialOfferCWProxyImpl(this._value);

  final PublicTrialOffer _value;

  @override
  PublicTrialOffer trialDays(int trialDays) => call(trialDays: trialDays);

  @override
  PublicTrialOffer trialCredits(int? trialCredits) =>
      call(trialCredits: trialCredits);

  @override
  PublicTrialOffer campaign(PublicTrialCampaign? campaign) =>
      call(campaign: campaign);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicTrialOffer(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicTrialOffer(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicTrialOffer call({
    Object? trialDays = const $CopyWithPlaceholder(),
    Object? trialCredits = const $CopyWithPlaceholder(),
    Object? campaign = const $CopyWithPlaceholder(),
  }) {
    return PublicTrialOffer(
      trialDays: trialDays == const $CopyWithPlaceholder() || trialDays == null
          ? _value.trialDays
          // ignore: cast_nullable_to_non_nullable
          : trialDays as int,
      trialCredits: trialCredits == const $CopyWithPlaceholder()
          ? _value.trialCredits
          // ignore: cast_nullable_to_non_nullable
          : trialCredits as int?,
      campaign: campaign == const $CopyWithPlaceholder()
          ? _value.campaign
          // ignore: cast_nullable_to_non_nullable
          : campaign as PublicTrialCampaign?,
    );
  }
}

extension $PublicTrialOfferCopyWith on PublicTrialOffer {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicTrialOffer.copyWith(...)` or `instanceOfPublicTrialOffer.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicTrialOfferCWProxy get copyWith => _$PublicTrialOfferCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicTrialOffer _$PublicTrialOfferFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PublicTrialOffer', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['trialDays', 'trialCredits', 'campaign'],
      );
      final val = PublicTrialOffer(
        trialDays: $checkedConvert('trialDays', (v) => (v as num).toInt()),
        trialCredits: $checkedConvert(
          'trialCredits',
          (v) => (v as num?)?.toInt(),
        ),
        campaign: $checkedConvert(
          'campaign',
          (v) => v == null
              ? null
              : PublicTrialCampaign.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PublicTrialOfferToJson(PublicTrialOffer instance) =>
    <String, dynamic>{
      'trialDays': instance.trialDays,
      'trialCredits': instance.trialCredits,
      'campaign': instance.campaign?.toJson(),
    };
