// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_settings.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$NotificationSettingsCWProxy {
  NotificationSettings reminderOffsetsMinutes(Set<int> reminderOffsetsMinutes);

  NotificationSettings reviewInviteEnabled(bool reviewInviteEnabled);

  NotificationSettings weeklySummaryEmailEnabled(
    bool weeklySummaryEmailEnabled,
  );

  NotificationSettings whatsAppEnabled(bool whatsAppEnabled);

  NotificationSettings templates(List<NotificationTemplateSetting> templates);

  NotificationSettings version(String version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `NotificationSettings(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// NotificationSettings(...).copyWith(id: 12, name: "My name")
  /// ```
  NotificationSettings call({
    Set<int> reminderOffsetsMinutes,
    bool reviewInviteEnabled,
    bool weeklySummaryEmailEnabled,
    bool whatsAppEnabled,
    List<NotificationTemplateSetting> templates,
    String version,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfNotificationSettings.copyWith(...)` or call `instanceOfNotificationSettings.copyWith.fieldName(value)` for a single field.
class _$NotificationSettingsCWProxyImpl
    implements _$NotificationSettingsCWProxy {
  const _$NotificationSettingsCWProxyImpl(this._value);

  final NotificationSettings _value;

  @override
  NotificationSettings reminderOffsetsMinutes(
    Set<int> reminderOffsetsMinutes,
  ) => call(reminderOffsetsMinutes: reminderOffsetsMinutes);

  @override
  NotificationSettings reviewInviteEnabled(bool reviewInviteEnabled) =>
      call(reviewInviteEnabled: reviewInviteEnabled);

  @override
  NotificationSettings weeklySummaryEmailEnabled(
    bool weeklySummaryEmailEnabled,
  ) => call(weeklySummaryEmailEnabled: weeklySummaryEmailEnabled);

  @override
  NotificationSettings whatsAppEnabled(bool whatsAppEnabled) =>
      call(whatsAppEnabled: whatsAppEnabled);

  @override
  NotificationSettings templates(List<NotificationTemplateSetting> templates) =>
      call(templates: templates);

  @override
  NotificationSettings version(String version) => call(version: version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `NotificationSettings(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// NotificationSettings(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  NotificationSettings call({
    Object? reminderOffsetsMinutes = const $CopyWithPlaceholder(),
    Object? reviewInviteEnabled = const $CopyWithPlaceholder(),
    Object? weeklySummaryEmailEnabled = const $CopyWithPlaceholder(),
    Object? whatsAppEnabled = const $CopyWithPlaceholder(),
    Object? templates = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return NotificationSettings(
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
          weeklySummaryEmailEnabled == const $CopyWithPlaceholder() ||
              weeklySummaryEmailEnabled == null
          ? _value.weeklySummaryEmailEnabled
          // ignore: cast_nullable_to_non_nullable
          : weeklySummaryEmailEnabled as bool,
      whatsAppEnabled:
          whatsAppEnabled == const $CopyWithPlaceholder() ||
              whatsAppEnabled == null
          ? _value.whatsAppEnabled
          // ignore: cast_nullable_to_non_nullable
          : whatsAppEnabled as bool,
      templates: templates == const $CopyWithPlaceholder() || templates == null
          ? _value.templates
          // ignore: cast_nullable_to_non_nullable
          : templates as List<NotificationTemplateSetting>,
      version: version == const $CopyWithPlaceholder() || version == null
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
    );
  }
}

extension $NotificationSettingsCopyWith on NotificationSettings {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfNotificationSettings.copyWith(...)` or `instanceOfNotificationSettings.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$NotificationSettingsCWProxy get copyWith =>
      _$NotificationSettingsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationSettings _$NotificationSettingsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('NotificationSettings', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'reminderOffsetsMinutes',
      'reviewInviteEnabled',
      'weeklySummaryEmailEnabled',
      'whatsAppEnabled',
      'templates',
      'version',
    ],
  );
  final val = NotificationSettings(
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
      (v) => v as bool,
    ),
    whatsAppEnabled: $checkedConvert('whatsAppEnabled', (v) => v as bool),
    templates: $checkedConvert(
      'templates',
      (v) => (v as List<dynamic>)
          .map(
            (e) =>
                NotificationTemplateSetting.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    version: $checkedConvert('version', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$NotificationSettingsToJson(
  NotificationSettings instance,
) => <String, dynamic>{
  'reminderOffsetsMinutes': instance.reminderOffsetsMinutes.toList(),
  'reviewInviteEnabled': instance.reviewInviteEnabled,
  'weeklySummaryEmailEnabled': instance.weeklySummaryEmailEnabled,
  'whatsAppEnabled': instance.whatsAppEnabled,
  'templates': instance.templates.map((e) => e.toJson()).toList(),
  'version': instance.version,
};
