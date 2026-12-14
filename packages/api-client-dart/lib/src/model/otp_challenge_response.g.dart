// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'otp_challenge_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OtpChallengeResponseCWProxy {
  OtpChallengeResponse otpId(String otpId);

  OtpChallengeResponse expiresInSeconds(int expiresInSeconds);

  OtpChallengeResponse resendAfterSeconds(int resendAfterSeconds);

  OtpChallengeResponse phoneMasked(String phoneMasked);

  OtpChallengeResponse channel(MessageChannel? channel);

  OtpChallengeResponse smsFallback(bool? smsFallback);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OtpChallengeResponse(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OtpChallengeResponse(...).copyWith(id: 12, name: "My name")
  /// ```
  OtpChallengeResponse call({
    String otpId,
    int expiresInSeconds,
    int resendAfterSeconds,
    String phoneMasked,
    MessageChannel? channel,
    bool? smsFallback,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfOtpChallengeResponse.copyWith(...)` or call `instanceOfOtpChallengeResponse.copyWith.fieldName(value)` for a single field.
class _$OtpChallengeResponseCWProxyImpl
    implements _$OtpChallengeResponseCWProxy {
  const _$OtpChallengeResponseCWProxyImpl(this._value);

  final OtpChallengeResponse _value;

  @override
  OtpChallengeResponse otpId(String otpId) => call(otpId: otpId);

  @override
  OtpChallengeResponse expiresInSeconds(int expiresInSeconds) =>
      call(expiresInSeconds: expiresInSeconds);

  @override
  OtpChallengeResponse resendAfterSeconds(int resendAfterSeconds) =>
      call(resendAfterSeconds: resendAfterSeconds);

  @override
  OtpChallengeResponse phoneMasked(String phoneMasked) =>
      call(phoneMasked: phoneMasked);

  @override
  OtpChallengeResponse channel(MessageChannel? channel) =>
      call(channel: channel);

  @override
  OtpChallengeResponse smsFallback(bool? smsFallback) =>
      call(smsFallback: smsFallback);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OtpChallengeResponse(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OtpChallengeResponse(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  OtpChallengeResponse call({
    Object? otpId = const $CopyWithPlaceholder(),
    Object? expiresInSeconds = const $CopyWithPlaceholder(),
    Object? resendAfterSeconds = const $CopyWithPlaceholder(),
    Object? phoneMasked = const $CopyWithPlaceholder(),
    Object? channel = const $CopyWithPlaceholder(),
    Object? smsFallback = const $CopyWithPlaceholder(),
  }) {
    return OtpChallengeResponse(
      otpId: otpId == const $CopyWithPlaceholder() || otpId == null
          ? _value.otpId
          // ignore: cast_nullable_to_non_nullable
          : otpId as String,
      expiresInSeconds:
          expiresInSeconds == const $CopyWithPlaceholder() ||
              expiresInSeconds == null
          ? _value.expiresInSeconds
          // ignore: cast_nullable_to_non_nullable
          : expiresInSeconds as int,
      resendAfterSeconds:
          resendAfterSeconds == const $CopyWithPlaceholder() ||
              resendAfterSeconds == null
          ? _value.resendAfterSeconds
          // ignore: cast_nullable_to_non_nullable
          : resendAfterSeconds as int,
      phoneMasked:
          phoneMasked == const $CopyWithPlaceholder() || phoneMasked == null
          ? _value.phoneMasked
          // ignore: cast_nullable_to_non_nullable
          : phoneMasked as String,
      channel: channel == const $CopyWithPlaceholder()
          ? _value.channel
          // ignore: cast_nullable_to_non_nullable
          : channel as MessageChannel?,
      smsFallback: smsFallback == const $CopyWithPlaceholder()
          ? _value.smsFallback
          // ignore: cast_nullable_to_non_nullable
          : smsFallback as bool?,
    );
  }
}

extension $OtpChallengeResponseCopyWith on OtpChallengeResponse {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfOtpChallengeResponse.copyWith(...)` or `instanceOfOtpChallengeResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OtpChallengeResponseCWProxy get copyWith =>
      _$OtpChallengeResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OtpChallengeResponse _$OtpChallengeResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('OtpChallengeResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'otpId',
      'expiresInSeconds',
      'resendAfterSeconds',
      'phoneMasked',
    ],
  );
  final val = OtpChallengeResponse(
    otpId: $checkedConvert('otpId', (v) => v as String),
    expiresInSeconds: $checkedConvert(
      'expiresInSeconds',
      (v) => (v as num).toInt(),
    ),
    resendAfterSeconds: $checkedConvert(
      'resendAfterSeconds',
      (v) => (v as num).toInt(),
    ),
    phoneMasked: $checkedConvert('phoneMasked', (v) => v as String),
    channel: $checkedConvert(
      'channel',
      (v) => $enumDecodeNullable(
        _$MessageChannelEnumMap,
        v,
        unknownValue: MessageChannel.unknownDefaultOpenApi,
      ),
    ),
    smsFallback: $checkedConvert('smsFallback', (v) => v as bool?),
  );
  return val;
});

Map<String, dynamic> _$OtpChallengeResponseToJson(
  OtpChallengeResponse instance,
) => <String, dynamic>{
  'otpId': instance.otpId,
  'expiresInSeconds': instance.expiresInSeconds,
  'resendAfterSeconds': instance.resendAfterSeconds,
  'phoneMasked': instance.phoneMasked,
  'channel': ?_$MessageChannelEnumMap[instance.channel],
  'smsFallback': ?instance.smsFallback,
};

const _$MessageChannelEnumMap = {
  MessageChannel.whatsApp: 'WhatsApp',
  MessageChannel.sms: 'Sms',
  MessageChannel.unknownDefaultOpenApi: 'unknown_default_open_api',
};
