// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'privacy_settings_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PrivacySettingsUpdateCWProxy {
  PrivacySettingsUpdate noticeMode(PrivacyNoticeMode noticeMode);

  PrivacySettingsUpdate customNoticeText(String? customNoticeText);

  PrivacySettingsUpdate transactionRetentionYears(
    int transactionRetentionYears,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PrivacySettingsUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PrivacySettingsUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  PrivacySettingsUpdate call({
    PrivacyNoticeMode noticeMode,
    String? customNoticeText,
    int transactionRetentionYears,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPrivacySettingsUpdate.copyWith(...)` or call `instanceOfPrivacySettingsUpdate.copyWith.fieldName(value)` for a single field.
class _$PrivacySettingsUpdateCWProxyImpl
    implements _$PrivacySettingsUpdateCWProxy {
  const _$PrivacySettingsUpdateCWProxyImpl(this._value);

  final PrivacySettingsUpdate _value;

  @override
  PrivacySettingsUpdate noticeMode(PrivacyNoticeMode noticeMode) =>
      call(noticeMode: noticeMode);

  @override
  PrivacySettingsUpdate customNoticeText(String? customNoticeText) =>
      call(customNoticeText: customNoticeText);

  @override
  PrivacySettingsUpdate transactionRetentionYears(
    int transactionRetentionYears,
  ) => call(transactionRetentionYears: transactionRetentionYears);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PrivacySettingsUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PrivacySettingsUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PrivacySettingsUpdate call({
    Object? noticeMode = const $CopyWithPlaceholder(),
    Object? customNoticeText = const $CopyWithPlaceholder(),
    Object? transactionRetentionYears = const $CopyWithPlaceholder(),
  }) {
    return PrivacySettingsUpdate(
      noticeMode:
          noticeMode == const $CopyWithPlaceholder() || noticeMode == null
          ? _value.noticeMode
          // ignore: cast_nullable_to_non_nullable
          : noticeMode as PrivacyNoticeMode,
      customNoticeText: customNoticeText == const $CopyWithPlaceholder()
          ? _value.customNoticeText
          // ignore: cast_nullable_to_non_nullable
          : customNoticeText as String?,
      transactionRetentionYears:
          transactionRetentionYears == const $CopyWithPlaceholder() ||
              transactionRetentionYears == null
          ? _value.transactionRetentionYears
          // ignore: cast_nullable_to_non_nullable
          : transactionRetentionYears as int,
    );
  }
}

extension $PrivacySettingsUpdateCopyWith on PrivacySettingsUpdate {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPrivacySettingsUpdate.copyWith(...)` or `instanceOfPrivacySettingsUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PrivacySettingsUpdateCWProxy get copyWith =>
      _$PrivacySettingsUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PrivacySettingsUpdate _$PrivacySettingsUpdateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PrivacySettingsUpdate', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['noticeMode', 'transactionRetentionYears'],
  );
  final val = PrivacySettingsUpdate(
    noticeMode: $checkedConvert(
      'noticeMode',
      (v) => $enumDecode(
        _$PrivacyNoticeModeEnumMap,
        v,
        unknownValue: PrivacyNoticeMode.unknownDefaultOpenApi,
      ),
    ),
    customNoticeText: $checkedConvert('customNoticeText', (v) => v as String?),
    transactionRetentionYears: $checkedConvert(
      'transactionRetentionYears',
      (v) => (v as num).toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$PrivacySettingsUpdateToJson(
  PrivacySettingsUpdate instance,
) => <String, dynamic>{
  'noticeMode': _$PrivacyNoticeModeEnumMap[instance.noticeMode]!,
  'customNoticeText': instance.customNoticeText,
  'transactionRetentionYears': instance.transactionRetentionYears,
};

const _$PrivacyNoticeModeEnumMap = {
  PrivacyNoticeMode.standard: 'Standard',
  PrivacyNoticeMode.custom: 'Custom',
  PrivacyNoticeMode.unknownDefaultOpenApi: 'unknown_default_open_api',
};
