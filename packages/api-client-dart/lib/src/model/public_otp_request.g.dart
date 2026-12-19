// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_otp_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicOtpRequestCWProxy {
  PublicOtpRequest phone(String phone);

  PublicOtpRequest branchId(String branchId);

  PublicOtpRequest channel(MessageChannel? channel);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicOtpRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicOtpRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicOtpRequest call({
    String phone,
    String branchId,
    MessageChannel? channel,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicOtpRequest.copyWith(...)` or call `instanceOfPublicOtpRequest.copyWith.fieldName(value)` for a single field.
class _$PublicOtpRequestCWProxyImpl implements _$PublicOtpRequestCWProxy {
  const _$PublicOtpRequestCWProxyImpl(this._value);

  final PublicOtpRequest _value;

  @override
  PublicOtpRequest phone(String phone) => call(phone: phone);

  @override
  PublicOtpRequest branchId(String branchId) => call(branchId: branchId);

  @override
  PublicOtpRequest channel(MessageChannel? channel) => call(channel: channel);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicOtpRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicOtpRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicOtpRequest call({
    Object? phone = const $CopyWithPlaceholder(),
    Object? branchId = const $CopyWithPlaceholder(),
    Object? channel = const $CopyWithPlaceholder(),
  }) {
    return PublicOtpRequest(
      phone: phone == const $CopyWithPlaceholder() || phone == null
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String,
      branchId: branchId == const $CopyWithPlaceholder() || branchId == null
          ? _value.branchId
          // ignore: cast_nullable_to_non_nullable
          : branchId as String,
      channel: channel == const $CopyWithPlaceholder()
          ? _value.channel
          // ignore: cast_nullable_to_non_nullable
          : channel as MessageChannel?,
    );
  }
}

extension $PublicOtpRequestCopyWith on PublicOtpRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicOtpRequest.copyWith(...)` or `instanceOfPublicOtpRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicOtpRequestCWProxy get copyWith => _$PublicOtpRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicOtpRequest _$PublicOtpRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PublicOtpRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['phone', 'branchId']);
      final val = PublicOtpRequest(
        phone: $checkedConvert('phone', (v) => v as String),
        branchId: $checkedConvert('branchId', (v) => v as String),
        channel: $checkedConvert(
          'channel',
          (v) => $enumDecodeNullable(
            _$MessageChannelEnumMap,
            v,
            unknownValue: MessageChannel.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PublicOtpRequestToJson(PublicOtpRequest instance) =>
    <String, dynamic>{
      'phone': instance.phone,
      'branchId': instance.branchId,
      'channel': ?_$MessageChannelEnumMap[instance.channel],
    };

const _$MessageChannelEnumMap = {
  MessageChannel.whatsApp: 'WhatsApp',
  MessageChannel.sms: 'Sms',
  MessageChannel.unknownDefaultOpenApi: 'unknown_default_open_api',
};
