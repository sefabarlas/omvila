// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_last_notification.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerLastNotificationCWProxy {
  CustomerLastNotification channel(CustomerLastNotificationChannelEnum channel);

  CustomerLastNotification status(CustomerLastNotificationStatusEnum status);

  CustomerLastNotification sentUtc(DateTime sentUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerLastNotification(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerLastNotification(...).copyWith(id: 12, name: "My name")
  /// ```
  CustomerLastNotification call({
    CustomerLastNotificationChannelEnum channel,
    CustomerLastNotificationStatusEnum status,
    DateTime sentUtc,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomerLastNotification.copyWith(...)` or call `instanceOfCustomerLastNotification.copyWith.fieldName(value)` for a single field.
class _$CustomerLastNotificationCWProxyImpl
    implements _$CustomerLastNotificationCWProxy {
  const _$CustomerLastNotificationCWProxyImpl(this._value);

  final CustomerLastNotification _value;

  @override
  CustomerLastNotification channel(
    CustomerLastNotificationChannelEnum channel,
  ) => call(channel: channel);

  @override
  CustomerLastNotification status(CustomerLastNotificationStatusEnum status) =>
      call(status: status);

  @override
  CustomerLastNotification sentUtc(DateTime sentUtc) => call(sentUtc: sentUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerLastNotification(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerLastNotification(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CustomerLastNotification call({
    Object? channel = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? sentUtc = const $CopyWithPlaceholder(),
  }) {
    return CustomerLastNotification(
      channel: channel == const $CopyWithPlaceholder() || channel == null
          ? _value.channel
          // ignore: cast_nullable_to_non_nullable
          : channel as CustomerLastNotificationChannelEnum,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as CustomerLastNotificationStatusEnum,
      sentUtc: sentUtc == const $CopyWithPlaceholder() || sentUtc == null
          ? _value.sentUtc
          // ignore: cast_nullable_to_non_nullable
          : sentUtc as DateTime,
    );
  }
}

extension $CustomerLastNotificationCopyWith on CustomerLastNotification {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomerLastNotification.copyWith(...)` or `instanceOfCustomerLastNotification.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerLastNotificationCWProxy get copyWith =>
      _$CustomerLastNotificationCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerLastNotification _$CustomerLastNotificationFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerLastNotification', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['channel', 'status', 'sentUtc']);
  final val = CustomerLastNotification(
    channel: $checkedConvert(
      'channel',
      (v) => $enumDecode(
        _$CustomerLastNotificationChannelEnumEnumMap,
        v,
        unknownValue: CustomerLastNotificationChannelEnum.unknownDefaultOpenApi,
      ),
    ),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$CustomerLastNotificationStatusEnumEnumMap,
        v,
        unknownValue: CustomerLastNotificationStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    sentUtc: $checkedConvert('sentUtc', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$CustomerLastNotificationToJson(
  CustomerLastNotification instance,
) => <String, dynamic>{
  'channel': _$CustomerLastNotificationChannelEnumEnumMap[instance.channel]!,
  'status': _$CustomerLastNotificationStatusEnumEnumMap[instance.status]!,
  'sentUtc': instance.sentUtc.toIso8601String(),
};

const _$CustomerLastNotificationChannelEnumEnumMap = {
  CustomerLastNotificationChannelEnum.whatsApp: 'WhatsApp',
  CustomerLastNotificationChannelEnum.sms: 'Sms',
  CustomerLastNotificationChannelEnum.push: 'Push',
  CustomerLastNotificationChannelEnum.email: 'Email',
  CustomerLastNotificationChannelEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$CustomerLastNotificationStatusEnumEnumMap = {
  CustomerLastNotificationStatusEnum.sent: 'Sent',
  CustomerLastNotificationStatusEnum.delivered: 'Delivered',
  CustomerLastNotificationStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
