// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sms_overview_sent_this_month.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SmsOverviewSentThisMonthCWProxy {
  SmsOverviewSentThisMonth month(DateTime month);

  SmsOverviewSentThisMonth smsCount(int smsCount);

  SmsOverviewSentThisMonth whatsAppCount(int? whatsAppCount);

  SmsOverviewSentThisMonth creditsUsed(int creditsUsed);

  SmsOverviewSentThisMonth notificationCount(int notificationCount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SmsOverviewSentThisMonth(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SmsOverviewSentThisMonth(...).copyWith(id: 12, name: "My name")
  /// ```
  SmsOverviewSentThisMonth call({
    DateTime month,
    int smsCount,
    int? whatsAppCount,
    int creditsUsed,
    int notificationCount,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfSmsOverviewSentThisMonth.copyWith(...)` or call `instanceOfSmsOverviewSentThisMonth.copyWith.fieldName(value)` for a single field.
class _$SmsOverviewSentThisMonthCWProxyImpl
    implements _$SmsOverviewSentThisMonthCWProxy {
  const _$SmsOverviewSentThisMonthCWProxyImpl(this._value);

  final SmsOverviewSentThisMonth _value;

  @override
  SmsOverviewSentThisMonth month(DateTime month) => call(month: month);

  @override
  SmsOverviewSentThisMonth smsCount(int smsCount) => call(smsCount: smsCount);

  @override
  SmsOverviewSentThisMonth whatsAppCount(int? whatsAppCount) =>
      call(whatsAppCount: whatsAppCount);

  @override
  SmsOverviewSentThisMonth creditsUsed(int creditsUsed) =>
      call(creditsUsed: creditsUsed);

  @override
  SmsOverviewSentThisMonth notificationCount(int notificationCount) =>
      call(notificationCount: notificationCount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SmsOverviewSentThisMonth(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SmsOverviewSentThisMonth(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  SmsOverviewSentThisMonth call({
    Object? month = const $CopyWithPlaceholder(),
    Object? smsCount = const $CopyWithPlaceholder(),
    Object? whatsAppCount = const $CopyWithPlaceholder(),
    Object? creditsUsed = const $CopyWithPlaceholder(),
    Object? notificationCount = const $CopyWithPlaceholder(),
  }) {
    return SmsOverviewSentThisMonth(
      month: month == const $CopyWithPlaceholder() || month == null
          ? _value.month
          // ignore: cast_nullable_to_non_nullable
          : month as DateTime,
      smsCount: smsCount == const $CopyWithPlaceholder() || smsCount == null
          ? _value.smsCount
          // ignore: cast_nullable_to_non_nullable
          : smsCount as int,
      whatsAppCount: whatsAppCount == const $CopyWithPlaceholder()
          ? _value.whatsAppCount
          // ignore: cast_nullable_to_non_nullable
          : whatsAppCount as int?,
      creditsUsed:
          creditsUsed == const $CopyWithPlaceholder() || creditsUsed == null
          ? _value.creditsUsed
          // ignore: cast_nullable_to_non_nullable
          : creditsUsed as int,
      notificationCount:
          notificationCount == const $CopyWithPlaceholder() ||
              notificationCount == null
          ? _value.notificationCount
          // ignore: cast_nullable_to_non_nullable
          : notificationCount as int,
    );
  }
}

extension $SmsOverviewSentThisMonthCopyWith on SmsOverviewSentThisMonth {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfSmsOverviewSentThisMonth.copyWith(...)` or `instanceOfSmsOverviewSentThisMonth.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SmsOverviewSentThisMonthCWProxy get copyWith =>
      _$SmsOverviewSentThisMonthCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SmsOverviewSentThisMonth _$SmsOverviewSentThisMonthFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SmsOverviewSentThisMonth', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'month',
      'smsCount',
      'creditsUsed',
      'notificationCount',
    ],
  );
  final val = SmsOverviewSentThisMonth(
    month: $checkedConvert(
      'month',
      (v) => const DateOnlyConverter().fromJson(v as String),
    ),
    smsCount: $checkedConvert('smsCount', (v) => (v as num).toInt()),
    whatsAppCount: $checkedConvert(
      'whatsAppCount',
      (v) => (v as num?)?.toInt(),
    ),
    creditsUsed: $checkedConvert('creditsUsed', (v) => (v as num).toInt()),
    notificationCount: $checkedConvert(
      'notificationCount',
      (v) => (v as num).toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$SmsOverviewSentThisMonthToJson(
  SmsOverviewSentThisMonth instance,
) => <String, dynamic>{
  'month': const DateOnlyConverter().toJson(instance.month),
  'smsCount': instance.smsCount,
  'whatsAppCount': ?instance.whatsAppCount,
  'creditsUsed': instance.creditsUsed,
  'notificationCount': instance.notificationCount,
};
