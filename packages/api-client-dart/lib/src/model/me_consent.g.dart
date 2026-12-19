// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_consent.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeConsentCWProxy {
  MeConsent brand(MeBrandRef brand);

  MeConsent marketingGranted(bool marketingGranted);

  MeConsent updatedUtc(DateTime? updatedUtc);

  MeConsent messageChannel(MessageChannel? messageChannel);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeConsent(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeConsent(...).copyWith(id: 12, name: "My name")
  /// ```
  MeConsent call({
    MeBrandRef brand,
    bool marketingGranted,
    DateTime? updatedUtc,
    MessageChannel? messageChannel,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMeConsent.copyWith(...)` or call `instanceOfMeConsent.copyWith.fieldName(value)` for a single field.
class _$MeConsentCWProxyImpl implements _$MeConsentCWProxy {
  const _$MeConsentCWProxyImpl(this._value);

  final MeConsent _value;

  @override
  MeConsent brand(MeBrandRef brand) => call(brand: brand);

  @override
  MeConsent marketingGranted(bool marketingGranted) =>
      call(marketingGranted: marketingGranted);

  @override
  MeConsent updatedUtc(DateTime? updatedUtc) => call(updatedUtc: updatedUtc);

  @override
  MeConsent messageChannel(MessageChannel? messageChannel) =>
      call(messageChannel: messageChannel);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeConsent(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeConsent(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MeConsent call({
    Object? brand = const $CopyWithPlaceholder(),
    Object? marketingGranted = const $CopyWithPlaceholder(),
    Object? updatedUtc = const $CopyWithPlaceholder(),
    Object? messageChannel = const $CopyWithPlaceholder(),
  }) {
    return MeConsent(
      brand: brand == const $CopyWithPlaceholder() || brand == null
          ? _value.brand
          // ignore: cast_nullable_to_non_nullable
          : brand as MeBrandRef,
      marketingGranted:
          marketingGranted == const $CopyWithPlaceholder() ||
              marketingGranted == null
          ? _value.marketingGranted
          // ignore: cast_nullable_to_non_nullable
          : marketingGranted as bool,
      updatedUtc: updatedUtc == const $CopyWithPlaceholder()
          ? _value.updatedUtc
          // ignore: cast_nullable_to_non_nullable
          : updatedUtc as DateTime?,
      messageChannel: messageChannel == const $CopyWithPlaceholder()
          ? _value.messageChannel
          // ignore: cast_nullable_to_non_nullable
          : messageChannel as MessageChannel?,
    );
  }
}

extension $MeConsentCopyWith on MeConsent {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMeConsent.copyWith(...)` or `instanceOfMeConsent.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeConsentCWProxy get copyWith => _$MeConsentCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeConsent _$MeConsentFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MeConsent', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['brand', 'marketingGranted', 'updatedUtc'],
      );
      final val = MeConsent(
        brand: $checkedConvert(
          'brand',
          (v) => MeBrandRef.fromJson(v as Map<String, dynamic>),
        ),
        marketingGranted: $checkedConvert('marketingGranted', (v) => v as bool),
        updatedUtc: $checkedConvert(
          'updatedUtc',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        messageChannel: $checkedConvert(
          'messageChannel',
          (v) => $enumDecodeNullable(
            _$MessageChannelEnumMap,
            v,
            unknownValue: MessageChannel.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$MeConsentToJson(MeConsent instance) => <String, dynamic>{
  'brand': instance.brand.toJson(),
  'marketingGranted': instance.marketingGranted,
  'updatedUtc': instance.updatedUtc?.toIso8601String(),
  'messageChannel': ?_$MessageChannelEnumMap[instance.messageChannel],
};

const _$MessageChannelEnumMap = {
  MessageChannel.whatsApp: 'WhatsApp',
  MessageChannel.sms: 'Sms',
  MessageChannel.unknownDefaultOpenApi: 'unknown_default_open_api',
};
