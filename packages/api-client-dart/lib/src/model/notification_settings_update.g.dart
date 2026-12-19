// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_settings_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NotificationSettingsUpdateCWProxy {
  NotificationSettingsUpdate reminderOffsetsMinutes(
    Set<int> reminderOffsetsMinutes,
  );

  NotificationSettingsUpdate reviewInviteEnabled(bool reviewInviteEnabled);

  NotificationSettingsUpdate weeklySummaryEmailEnabled(
    bool? weeklySummaryEmailEnabled,
  );

  NotificationSettingsUpdate whatsAppEnabled(bool? whatsAppEnabled);

  NotificationSettingsUpdate templates(
    List<NotificationSettingsUpdateTemplatesInner>? templates,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `NotificationSettingsUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// NotificationSettingsUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  NotificationSettingsUpdate call({
    Set<int> reminderOffsetsMinutes,
    bool reviewInviteEnabled,
    bool? weeklySummaryEmailEnabled,
    bool? whatsAppEnabled,
    List<NotificationSettingsUpdateTemplatesInner>? templates,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfNotificationSettingsUpdate.copyWith(...)` or call `instanceOfNotificationSettingsUpdate.copyWith.fieldName(value)` for a single field.
class _$NotificationSettingsUpdateCWProxyImpl
    implements _$NotificationSettingsUpdateCWProxy {
  const _$NotificationSettingsUpdateCWProxyImpl(this._value);

  final NotificationSettingsUpdate _value;

  @override
  NotificationSettingsUpdate reminderOffsetsMinutes(
    Set<int> reminderOffsetsMinutes,
  ) => call(reminderOffsetsMinutes: reminderOffsetsMinutes);

  @override
  NotificationSettingsUpdate reviewInviteEnabled(bool reviewInviteEnabled) =>
      call(reviewInviteEnabled: reviewInviteEnabled);

  @override
  NotificationSettingsUpdate weeklySummaryEmailEnabled(
    bool? weeklySummaryEmailEnabled,
  ) => call(weeklySummaryEmailEnabled: weeklySummaryEmailEnabled);

  @override
  NotificationSettingsUpdate whatsAppEnabled(bool? whatsAppEnabled) =>
      call(whatsAppEnabled: whatsAppEnabled);

  @override
  NotificationSettingsUpdate templates(
    List<NotificationSettingsUpdateTemplatesInner>? templates,
  ) => call(templates: templates);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `NotificationSettingsUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// NotificationSettingsUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  NotificationSettingsUpdate call({
    Object? reminderOffsetsMinutes = const $CopyWithPlaceholder(),
    Object? reviewInviteEnabled = const $CopyWithPlaceholder(),
    Object? weeklySummaryEmailEnabled = const $CopyWithPlaceholder(),
    Object? whatsAppEnabled = const $CopyWithPlaceholder(),
    Object? templates = const $CopyWithPlaceholder(),
  }) {
    return NotificationSettingsUpdate(
      reminderOffsetsMinutes:
          reminderOffsetsMinutes == const $CopyWithPlaceholder() ||
              reminderOffsetsMinutes == null
          ? _value.reminderOffsetsMinutes
          // ignore: cast_nullable_to_non_nullable
          : reminderOffsetsMinutes as Set<int>,
      reviewInviteEnabled:
          reviewInviteEnabled == const $CopyWithPlaceholder() ||
              reviewInviteEnabled == null
          ? _value.reviewInviteEnabled
          // ignore: cast_nullable_to_non_nullable
          : reviewInviteEnabled as bool,
      weeklySummaryEmailEnabled:
          weeklySummaryEmailEnabled == const $CopyWithPlaceholder()
          ? _value.weeklySummaryEmailEnabled
          // ignore: cast_nullable_to_non_nullable
          : weeklySummaryEmailEnabled as bool?,
      whatsAppEnabled: whatsAppEnabled == const $CopyWithPlaceholder()
          ? _value.whatsAppEnabled
          // ignore: cast_nullable_to_non_nullable
          : whatsAppEnabled as bool?,
      templates: templates == const $CopyWithPlaceholder()
          ? _value.templates
          // ignore: cast_nullable_to_non_nullable
          : templates as List<NotificationSettingsUpdateTemplatesInner>?,
    );
  }
}

extension $NotificationSettingsUpdateCopyWith on NotificationSettingsUpdate {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfNotificationSettingsUpdate.copyWith(...)` or `instanceOfNotificationSettingsUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NotificationSettingsUpdateCWProxy get copyWith =>
      _$NotificationSettingsUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationSettingsUpdate _$NotificationSettingsUpdateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('NotificationSettingsUpdate', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['reminderOffsetsMinutes', 'reviewInviteEnabled'],
  );
  final val = NotificationSettingsUpdate(
    reminderOffsetsMinutes: $checkedConvert(
      'reminderOffsetsMinutes',
      (v) => (v as List<dynamic>).map((e) => (e as num).toInt()).toSet(),
    ),
    reviewInviteEnabled: $checkedConvert(
      'reviewInviteEnabled',
      (v) => v as bool,
    ),
    weeklySummaryEmailEnabled: $checkedConvert(
      'weeklySummaryEmailEnabled',
      (v) => v as bool?,
    ),
    whatsAppEnabled: $checkedConvert('whatsAppEnabled', (v) => v as bool?),
    templates: $checkedConvert(
      'templates',
      (v) => (v as List<dynamic>?)
          ?.map(
            (e) => NotificationSettingsUpdateTemplatesInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$NotificationSettingsUpdateToJson(
  NotificationSettingsUpdate instance,
) => <String, dynamic>{
  'reminderOffsetsMinutes': instance.reminderOffsetsMinutes.toList(),
  'reviewInviteEnabled': instance.reviewInviteEnabled,
  'weeklySummaryEmailEnabled': ?instance.weeklySummaryEmailEnabled,
  'whatsAppEnabled': ?instance.whatsAppEnabled,
  'templates': ?instance.templates?.map((e) => e.toJson()).toList(),
};
