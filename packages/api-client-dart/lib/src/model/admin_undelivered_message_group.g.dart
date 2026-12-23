// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_undelivered_message_group.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminUndeliveredMessageGroupCWProxy {
  AdminUndeliveredMessageGroup reason(AdminUndeliveredMessageReason reason);

  AdminUndeliveredMessageGroup channel(
    AdminUndeliveredMessageGroupChannelEnum channel,
  );

  AdminUndeliveredMessageGroup count(int count);

  AdminUndeliveredMessageGroup lastOccurredUtc(DateTime lastOccurredUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminUndeliveredMessageGroup(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminUndeliveredMessageGroup(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminUndeliveredMessageGroup call({
    AdminUndeliveredMessageReason reason,
    AdminUndeliveredMessageGroupChannelEnum channel,
    int count,
    DateTime lastOccurredUtc,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminUndeliveredMessageGroup.copyWith(...)` or call `instanceOfAdminUndeliveredMessageGroup.copyWith.fieldName(value)` for a single field.
class _$AdminUndeliveredMessageGroupCWProxyImpl
    implements _$AdminUndeliveredMessageGroupCWProxy {
  const _$AdminUndeliveredMessageGroupCWProxyImpl(this._value);

  final AdminUndeliveredMessageGroup _value;

  @override
  AdminUndeliveredMessageGroup reason(AdminUndeliveredMessageReason reason) =>
      call(reason: reason);

  @override
  AdminUndeliveredMessageGroup channel(
    AdminUndeliveredMessageGroupChannelEnum channel,
  ) => call(channel: channel);

  @override
  AdminUndeliveredMessageGroup count(int count) => call(count: count);

  @override
  AdminUndeliveredMessageGroup lastOccurredUtc(DateTime lastOccurredUtc) =>
      call(lastOccurredUtc: lastOccurredUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminUndeliveredMessageGroup(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminUndeliveredMessageGroup(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminUndeliveredMessageGroup call({
    Object? reason = const $CopyWithPlaceholder(),
    Object? channel = const $CopyWithPlaceholder(),
    Object? count = const $CopyWithPlaceholder(),
    Object? lastOccurredUtc = const $CopyWithPlaceholder(),
  }) {
    return AdminUndeliveredMessageGroup(
      reason: reason == const $CopyWithPlaceholder() || reason == null
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as AdminUndeliveredMessageReason,
      channel: channel == const $CopyWithPlaceholder() || channel == null
          ? _value.channel
          // ignore: cast_nullable_to_non_nullable
          : channel as AdminUndeliveredMessageGroupChannelEnum,
      count: count == const $CopyWithPlaceholder() || count == null
          ? _value.count
          // ignore: cast_nullable_to_non_nullable
          : count as int,
      lastOccurredUtc:
          lastOccurredUtc == const $CopyWithPlaceholder() ||
              lastOccurredUtc == null
          ? _value.lastOccurredUtc
          // ignore: cast_nullable_to_non_nullable
          : lastOccurredUtc as DateTime,
    );
  }
}

extension $AdminUndeliveredMessageGroupCopyWith
    on AdminUndeliveredMessageGroup {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminUndeliveredMessageGroup.copyWith(...)` or `instanceOfAdminUndeliveredMessageGroup.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminUndeliveredMessageGroupCWProxy get copyWith =>
      _$AdminUndeliveredMessageGroupCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminUndeliveredMessageGroup _$AdminUndeliveredMessageGroupFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminUndeliveredMessageGroup', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['reason', 'channel', 'count', 'lastOccurredUtc'],
  );
  final val = AdminUndeliveredMessageGroup(
    reason: $checkedConvert(
      'reason',
      (v) => $enumDecode(
        _$AdminUndeliveredMessageReasonEnumMap,
        v,
        unknownValue: AdminUndeliveredMessageReason.unknownDefaultOpenApi,
      ),
    ),
    channel: $checkedConvert(
      'channel',
      (v) => $enumDecode(
        _$AdminUndeliveredMessageGroupChannelEnumEnumMap,
        v,
        unknownValue:
            AdminUndeliveredMessageGroupChannelEnum.unknownDefaultOpenApi,
      ),
    ),
    count: $checkedConvert('count', (v) => (v as num).toInt()),
    lastOccurredUtc: $checkedConvert(
      'lastOccurredUtc',
      (v) => DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$AdminUndeliveredMessageGroupToJson(
  AdminUndeliveredMessageGroup instance,
) => <String, dynamic>{
  'reason': _$AdminUndeliveredMessageReasonEnumMap[instance.reason]!,
  'channel':
      _$AdminUndeliveredMessageGroupChannelEnumEnumMap[instance.channel]!,
  'count': instance.count,
  'lastOccurredUtc': instance.lastOccurredUtc.toIso8601String(),
};

const _$AdminUndeliveredMessageReasonEnumMap = {
  AdminUndeliveredMessageReason.insufficientCredits: 'InsufficientCredits',
  AdminUndeliveredMessageReason.invalidNumber: 'InvalidNumber',
  AdminUndeliveredMessageReason.undelivered: 'Undelivered',
  AdminUndeliveredMessageReason.providerError: 'ProviderError',
  AdminUndeliveredMessageReason.other: 'Other',
  AdminUndeliveredMessageReason.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$AdminUndeliveredMessageGroupChannelEnumEnumMap = {
  AdminUndeliveredMessageGroupChannelEnum.sms: 'Sms',
  AdminUndeliveredMessageGroupChannelEnum.whatsApp: 'WhatsApp',
  AdminUndeliveredMessageGroupChannelEnum.push: 'Push',
  AdminUndeliveredMessageGroupChannelEnum.email: 'Email',
  AdminUndeliveredMessageGroupChannelEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
