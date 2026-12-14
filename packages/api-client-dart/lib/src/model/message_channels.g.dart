// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_channels.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MessageChannelsCWProxy {
  MessageChannels whatsAppEnabled(bool whatsAppEnabled);

  MessageChannels smsEnabled(bool smsEnabled);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MessageChannels(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MessageChannels(...).copyWith(id: 12, name: "My name")
  /// ```
  MessageChannels call({bool whatsAppEnabled, bool smsEnabled});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMessageChannels.copyWith(...)` or call `instanceOfMessageChannels.copyWith.fieldName(value)` for a single field.
class _$MessageChannelsCWProxyImpl implements _$MessageChannelsCWProxy {
  const _$MessageChannelsCWProxyImpl(this._value);

  final MessageChannels _value;

  @override
  MessageChannels whatsAppEnabled(bool whatsAppEnabled) =>
      call(whatsAppEnabled: whatsAppEnabled);

  @override
  MessageChannels smsEnabled(bool smsEnabled) => call(smsEnabled: smsEnabled);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MessageChannels(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MessageChannels(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MessageChannels call({
    Object? whatsAppEnabled = const $CopyWithPlaceholder(),
    Object? smsEnabled = const $CopyWithPlaceholder(),
  }) {
    return MessageChannels(
      whatsAppEnabled:
          whatsAppEnabled == const $CopyWithPlaceholder() ||
              whatsAppEnabled == null
          ? _value.whatsAppEnabled
          // ignore: cast_nullable_to_non_nullable
          : whatsAppEnabled as bool,
      smsEnabled:
          smsEnabled == const $CopyWithPlaceholder() || smsEnabled == null
          ? _value.smsEnabled
          // ignore: cast_nullable_to_non_nullable
          : smsEnabled as bool,
    );
  }
}

extension $MessageChannelsCopyWith on MessageChannels {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMessageChannels.copyWith(...)` or `instanceOfMessageChannels.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MessageChannelsCWProxy get copyWith => _$MessageChannelsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MessageChannels _$MessageChannelsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MessageChannels', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['whatsAppEnabled', 'smsEnabled']);
      final val = MessageChannels(
        whatsAppEnabled: $checkedConvert('whatsAppEnabled', (v) => v as bool),
        smsEnabled: $checkedConvert('smsEnabled', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$MessageChannelsToJson(MessageChannels instance) =>
    <String, dynamic>{
      'whatsAppEnabled': instance.whatsAppEnabled,
      'smsEnabled': instance.smsEnabled,
    };
