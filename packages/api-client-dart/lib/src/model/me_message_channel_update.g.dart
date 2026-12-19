// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_message_channel_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeMessageChannelUpdateCWProxy {
  MeMessageChannelUpdate brandId(String brandId);

  MeMessageChannelUpdate channel(MessageChannel channel);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeMessageChannelUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeMessageChannelUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  MeMessageChannelUpdate call({String brandId, MessageChannel channel});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMeMessageChannelUpdate.copyWith(...)` or call `instanceOfMeMessageChannelUpdate.copyWith.fieldName(value)` for a single field.
class _$MeMessageChannelUpdateCWProxyImpl
    implements _$MeMessageChannelUpdateCWProxy {
  const _$MeMessageChannelUpdateCWProxyImpl(this._value);

  final MeMessageChannelUpdate _value;

  @override
  MeMessageChannelUpdate brandId(String brandId) => call(brandId: brandId);

  @override
  MeMessageChannelUpdate channel(MessageChannel channel) =>
      call(channel: channel);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeMessageChannelUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeMessageChannelUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MeMessageChannelUpdate call({
    Object? brandId = const $CopyWithPlaceholder(),
    Object? channel = const $CopyWithPlaceholder(),
  }) {
    return MeMessageChannelUpdate(
      brandId: brandId == const $CopyWithPlaceholder() || brandId == null
          ? _value.brandId
          // ignore: cast_nullable_to_non_nullable
          : brandId as String,
      channel: channel == const $CopyWithPlaceholder() || channel == null
          ? _value.channel
          // ignore: cast_nullable_to_non_nullable
          : channel as MessageChannel,
    );
  }
}

extension $MeMessageChannelUpdateCopyWith on MeMessageChannelUpdate {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMeMessageChannelUpdate.copyWith(...)` or `instanceOfMeMessageChannelUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeMessageChannelUpdateCWProxy get copyWith =>
      _$MeMessageChannelUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeMessageChannelUpdate _$MeMessageChannelUpdateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MeMessageChannelUpdate', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['brandId', 'channel']);
  final val = MeMessageChannelUpdate(
    brandId: $checkedConvert('brandId', (v) => v as String),
    channel: $checkedConvert(
      'channel',
      (v) => $enumDecode(
        _$MessageChannelEnumMap,
        v,
        unknownValue: MessageChannel.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$MeMessageChannelUpdateToJson(
  MeMessageChannelUpdate instance,
) => <String, dynamic>{
  'brandId': instance.brandId,
  'channel': _$MessageChannelEnumMap[instance.channel]!,
};

const _$MessageChannelEnumMap = {
  MessageChannel.whatsApp: 'WhatsApp',
  MessageChannel.sms: 'Sms',
  MessageChannel.unknownDefaultOpenApi: 'unknown_default_open_api',
};
