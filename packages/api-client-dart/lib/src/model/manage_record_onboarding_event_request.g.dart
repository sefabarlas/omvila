// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_record_onboarding_event_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageRecordOnboardingEventRequestCWProxy {
  ManageRecordOnboardingEventRequest event(
    ManageRecordOnboardingEventRequestEventEnum event,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageRecordOnboardingEventRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageRecordOnboardingEventRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageRecordOnboardingEventRequest call({
    ManageRecordOnboardingEventRequestEventEnum event,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageRecordOnboardingEventRequest.copyWith(...)` or call `instanceOfManageRecordOnboardingEventRequest.copyWith.fieldName(value)` for a single field.
class _$ManageRecordOnboardingEventRequestCWProxyImpl
    implements _$ManageRecordOnboardingEventRequestCWProxy {
  const _$ManageRecordOnboardingEventRequestCWProxyImpl(this._value);

  final ManageRecordOnboardingEventRequest _value;

  @override
  ManageRecordOnboardingEventRequest event(
    ManageRecordOnboardingEventRequestEventEnum event,
  ) => call(event: event);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageRecordOnboardingEventRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageRecordOnboardingEventRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageRecordOnboardingEventRequest call({
    Object? event = const $CopyWithPlaceholder(),
  }) {
    return ManageRecordOnboardingEventRequest(
      event: event == const $CopyWithPlaceholder() || event == null
          ? _value.event
          // ignore: cast_nullable_to_non_nullable
          : event as ManageRecordOnboardingEventRequestEventEnum,
    );
  }
}

extension $ManageRecordOnboardingEventRequestCopyWith
    on ManageRecordOnboardingEventRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageRecordOnboardingEventRequest.copyWith(...)` or `instanceOfManageRecordOnboardingEventRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageRecordOnboardingEventRequestCWProxy get copyWith =>
      _$ManageRecordOnboardingEventRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageRecordOnboardingEventRequest _$ManageRecordOnboardingEventRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ManageRecordOnboardingEventRequest', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['event']);
  final val = ManageRecordOnboardingEventRequest(
    event: $checkedConvert(
      'event',
      (v) => $enumDecode(
        _$ManageRecordOnboardingEventRequestEventEnumEnumMap,
        v,
        unknownValue:
            ManageRecordOnboardingEventRequestEventEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$ManageRecordOnboardingEventRequestToJson(
  ManageRecordOnboardingEventRequest instance,
) => <String, dynamic>{
  'event':
      _$ManageRecordOnboardingEventRequestEventEnumEnumMap[instance.event]!,
};

const _$ManageRecordOnboardingEventRequestEventEnumEnumMap = {
  ManageRecordOnboardingEventRequestEventEnum.bookingLinkCopied:
      'BookingLinkCopied',
  ManageRecordOnboardingEventRequestEventEnum.qrDownloaded: 'QrDownloaded',
  ManageRecordOnboardingEventRequestEventEnum.storyImageDownloaded:
      'StoryImageDownloaded',
  ManageRecordOnboardingEventRequestEventEnum.soloConfirmed: 'SoloConfirmed',
  ManageRecordOnboardingEventRequestEventEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
