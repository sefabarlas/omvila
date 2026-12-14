// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'undelivered_message.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$UndeliveredMessageCWProxy {
  UndeliveredMessage eventCode(String eventCode);

  UndeliveredMessage autoCancelDisabled(bool autoCancelDisabled);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `UndeliveredMessage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// UndeliveredMessage(...).copyWith(id: 12, name: "My name")
  /// ```
  UndeliveredMessage call({String eventCode, bool autoCancelDisabled});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfUndeliveredMessage.copyWith(...)` or call `instanceOfUndeliveredMessage.copyWith.fieldName(value)` for a single field.
class _$UndeliveredMessageCWProxyImpl implements _$UndeliveredMessageCWProxy {
  const _$UndeliveredMessageCWProxyImpl(this._value);

  final UndeliveredMessage _value;

  @override
  UndeliveredMessage eventCode(String eventCode) => call(eventCode: eventCode);

  @override
  UndeliveredMessage autoCancelDisabled(bool autoCancelDisabled) =>
      call(autoCancelDisabled: autoCancelDisabled);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `UndeliveredMessage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// UndeliveredMessage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  UndeliveredMessage call({
    Object? eventCode = const $CopyWithPlaceholder(),
    Object? autoCancelDisabled = const $CopyWithPlaceholder(),
  }) {
    return UndeliveredMessage(
      eventCode: eventCode == const $CopyWithPlaceholder() || eventCode == null
          ? _value.eventCode
          // ignore: cast_nullable_to_non_nullable
          : eventCode as String,
      autoCancelDisabled:
          autoCancelDisabled == const $CopyWithPlaceholder() ||
              autoCancelDisabled == null
          ? _value.autoCancelDisabled
          // ignore: cast_nullable_to_non_nullable
          : autoCancelDisabled as bool,
    );
  }
}

extension $UndeliveredMessageCopyWith on UndeliveredMessage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfUndeliveredMessage.copyWith(...)` or `instanceOfUndeliveredMessage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$UndeliveredMessageCWProxy get copyWith =>
      _$UndeliveredMessageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UndeliveredMessage _$UndeliveredMessageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('UndeliveredMessage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['eventCode', 'autoCancelDisabled']);
      final val = UndeliveredMessage(
        eventCode: $checkedConvert('eventCode', (v) => v as String),
        autoCancelDisabled: $checkedConvert(
          'autoCancelDisabled',
          (v) => v as bool,
        ),
      );
      return val;
    });

Map<String, dynamic> _$UndeliveredMessageToJson(UndeliveredMessage instance) =>
    <String, dynamic>{
      'eventCode': instance.eventCode,
      'autoCancelDisabled': instance.autoCancelDisabled,
    };
