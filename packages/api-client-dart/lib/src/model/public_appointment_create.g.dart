// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_appointment_create.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicAppointmentCreateCWProxy {
  PublicAppointmentCreate items(List<AppointmentItemRequest> items);

  PublicAppointmentCreate sameStaffForAll(bool? sameStaffForAll);

  PublicAppointmentCreate startUtc(DateTime startUtc);

  PublicAppointmentCreate fullName(String fullName);

  PublicAppointmentCreate customerNote(String? customerNote);

  PublicAppointmentCreate usePackageItems(
    List<PublicAppointmentCreateUsePackageItemsInner>? usePackageItems,
  );

  PublicAppointmentCreate privacyNoticeAcknowledged(
    bool privacyNoticeAcknowledged,
  );

  PublicAppointmentCreate privacyNoticeVersion(String privacyNoticeVersion);

  PublicAppointmentCreate marketingConsent(bool? marketingConsent);

  PublicAppointmentCreate messageChannel(MessageChannel? messageChannel);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicAppointmentCreate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicAppointmentCreate(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicAppointmentCreate call({
    List<AppointmentItemRequest> items,
    bool? sameStaffForAll,
    DateTime startUtc,
    String fullName,
    String? customerNote,
    List<PublicAppointmentCreateUsePackageItemsInner>? usePackageItems,
    bool privacyNoticeAcknowledged,
    String privacyNoticeVersion,
    bool? marketingConsent,
    MessageChannel? messageChannel,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicAppointmentCreate.copyWith(...)` or call `instanceOfPublicAppointmentCreate.copyWith.fieldName(value)` for a single field.
class _$PublicAppointmentCreateCWProxyImpl
    implements _$PublicAppointmentCreateCWProxy {
  const _$PublicAppointmentCreateCWProxyImpl(this._value);

  final PublicAppointmentCreate _value;

  @override
  PublicAppointmentCreate items(List<AppointmentItemRequest> items) =>
      call(items: items);

  @override
  PublicAppointmentCreate sameStaffForAll(bool? sameStaffForAll) =>
      call(sameStaffForAll: sameStaffForAll);

  @override
  PublicAppointmentCreate startUtc(DateTime startUtc) =>
      call(startUtc: startUtc);

  @override
  PublicAppointmentCreate fullName(String fullName) => call(fullName: fullName);

  @override
  PublicAppointmentCreate customerNote(String? customerNote) =>
      call(customerNote: customerNote);

  @override
  PublicAppointmentCreate usePackageItems(
    List<PublicAppointmentCreateUsePackageItemsInner>? usePackageItems,
  ) => call(usePackageItems: usePackageItems);

  @override
  PublicAppointmentCreate privacyNoticeAcknowledged(
    bool privacyNoticeAcknowledged,
  ) => call(privacyNoticeAcknowledged: privacyNoticeAcknowledged);

  @override
  PublicAppointmentCreate privacyNoticeVersion(String privacyNoticeVersion) =>
      call(privacyNoticeVersion: privacyNoticeVersion);

  @override
  PublicAppointmentCreate marketingConsent(bool? marketingConsent) =>
      call(marketingConsent: marketingConsent);

  @override
  PublicAppointmentCreate messageChannel(MessageChannel? messageChannel) =>
      call(messageChannel: messageChannel);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicAppointmentCreate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicAppointmentCreate(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicAppointmentCreate call({
    Object? items = const $CopyWithPlaceholder(),
    Object? sameStaffForAll = const $CopyWithPlaceholder(),
    Object? startUtc = const $CopyWithPlaceholder(),
    Object? fullName = const $CopyWithPlaceholder(),
    Object? customerNote = const $CopyWithPlaceholder(),
    Object? usePackageItems = const $CopyWithPlaceholder(),
    Object? privacyNoticeAcknowledged = const $CopyWithPlaceholder(),
    Object? privacyNoticeVersion = const $CopyWithPlaceholder(),
    Object? marketingConsent = const $CopyWithPlaceholder(),
    Object? messageChannel = const $CopyWithPlaceholder(),
  }) {
    return PublicAppointmentCreate(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<AppointmentItemRequest>,
      sameStaffForAll: sameStaffForAll == const $CopyWithPlaceholder()
          ? _value.sameStaffForAll
          // ignore: cast_nullable_to_non_nullable
          : sameStaffForAll as bool?,
      startUtc: startUtc == const $CopyWithPlaceholder() || startUtc == null
          ? _value.startUtc
          // ignore: cast_nullable_to_non_nullable
          : startUtc as DateTime,
      fullName: fullName == const $CopyWithPlaceholder() || fullName == null
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String,
      customerNote: customerNote == const $CopyWithPlaceholder()
          ? _value.customerNote
          // ignore: cast_nullable_to_non_nullable
          : customerNote as String?,
      usePackageItems: usePackageItems == const $CopyWithPlaceholder()
          ? _value.usePackageItems
          // ignore: cast_nullable_to_non_nullable
          : usePackageItems
                as List<PublicAppointmentCreateUsePackageItemsInner>?,
      privacyNoticeAcknowledged:
          privacyNoticeAcknowledged == const $CopyWithPlaceholder() ||
              privacyNoticeAcknowledged == null
          ? _value.privacyNoticeAcknowledged
          // ignore: cast_nullable_to_non_nullable
          : privacyNoticeAcknowledged as bool,
      privacyNoticeVersion:
          privacyNoticeVersion == const $CopyWithPlaceholder() ||
              privacyNoticeVersion == null
          ? _value.privacyNoticeVersion
          // ignore: cast_nullable_to_non_nullable
          : privacyNoticeVersion as String,
      marketingConsent: marketingConsent == const $CopyWithPlaceholder()
          ? _value.marketingConsent
          // ignore: cast_nullable_to_non_nullable
          : marketingConsent as bool?,
      messageChannel: messageChannel == const $CopyWithPlaceholder()
          ? _value.messageChannel
          // ignore: cast_nullable_to_non_nullable
          : messageChannel as MessageChannel?,
    );
  }
}

extension $PublicAppointmentCreateCopyWith on PublicAppointmentCreate {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicAppointmentCreate.copyWith(...)` or `instanceOfPublicAppointmentCreate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicAppointmentCreateCWProxy get copyWith =>
      _$PublicAppointmentCreateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicAppointmentCreate _$PublicAppointmentCreateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PublicAppointmentCreate', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'items',
      'startUtc',
      'fullName',
      'privacyNoticeAcknowledged',
      'privacyNoticeVersion',
    ],
  );
  final val = PublicAppointmentCreate(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map(
            (e) => AppointmentItemRequest.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    sameStaffForAll: $checkedConvert(
      'sameStaffForAll',
      (v) => v as bool? ?? true,
    ),
    startUtc: $checkedConvert('startUtc', (v) => DateTime.parse(v as String)),
    fullName: $checkedConvert('fullName', (v) => v as String),
    customerNote: $checkedConvert('customerNote', (v) => v as String?),
    usePackageItems: $checkedConvert(
      'usePackageItems',
      (v) => (v as List<dynamic>?)
          ?.map(
            (e) => PublicAppointmentCreateUsePackageItemsInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    privacyNoticeAcknowledged: $checkedConvert(
      'privacyNoticeAcknowledged',
      (v) => v as bool,
    ),
    privacyNoticeVersion: $checkedConvert(
      'privacyNoticeVersion',
      (v) => v as String,
    ),
    marketingConsent: $checkedConvert(
      'marketingConsent',
      (v) => v as bool? ?? false,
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

Map<String, dynamic> _$PublicAppointmentCreateToJson(
  PublicAppointmentCreate instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'sameStaffForAll': ?instance.sameStaffForAll,
  'startUtc': instance.startUtc.toIso8601String(),
  'fullName': instance.fullName,
  'customerNote': instance.customerNote,
  'usePackageItems': ?instance.usePackageItems?.map((e) => e.toJson()).toList(),
  'privacyNoticeAcknowledged': instance.privacyNoticeAcknowledged,
  'privacyNoticeVersion': instance.privacyNoticeVersion,
  'marketingConsent': ?instance.marketingConsent,
  'messageChannel': ?_$MessageChannelEnumMap[instance.messageChannel],
};

const _$MessageChannelEnumMap = {
  MessageChannel.whatsApp: 'WhatsApp',
  MessageChannel.sms: 'Sms',
  MessageChannel.unknownDefaultOpenApi: 'unknown_default_open_api',
};
