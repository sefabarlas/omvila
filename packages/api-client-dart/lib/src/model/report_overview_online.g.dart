// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_overview_online.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ReportOverviewOnlineCWProxy {
  ReportOverviewOnline appointmentCount(int appointmentCount);

  ReportOverviewOnline percent(num? percent);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ReportOverviewOnline(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ReportOverviewOnline(...).copyWith(id: 12, name: "My name")
  /// ```
  ReportOverviewOnline call({int appointmentCount, num? percent});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfReportOverviewOnline.copyWith(...)` or call `instanceOfReportOverviewOnline.copyWith.fieldName(value)` for a single field.
class _$ReportOverviewOnlineCWProxyImpl
    implements _$ReportOverviewOnlineCWProxy {
  const _$ReportOverviewOnlineCWProxyImpl(this._value);

  final ReportOverviewOnline _value;

  @override
  ReportOverviewOnline appointmentCount(int appointmentCount) =>
      call(appointmentCount: appointmentCount);

  @override
  ReportOverviewOnline percent(num? percent) => call(percent: percent);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ReportOverviewOnline(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ReportOverviewOnline(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ReportOverviewOnline call({
    Object? appointmentCount = const $CopyWithPlaceholder(),
    Object? percent = const $CopyWithPlaceholder(),
  }) {
    return ReportOverviewOnline(
      appointmentCount:
          appointmentCount == const $CopyWithPlaceholder() ||
              appointmentCount == null
          ? _value.appointmentCount
          // ignore: cast_nullable_to_non_nullable
          : appointmentCount as int,
      percent: percent == const $CopyWithPlaceholder()
          ? _value.percent
          // ignore: cast_nullable_to_non_nullable
          : percent as num?,
    );
  }
}

extension $ReportOverviewOnlineCopyWith on ReportOverviewOnline {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfReportOverviewOnline.copyWith(...)` or `instanceOfReportOverviewOnline.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ReportOverviewOnlineCWProxy get copyWith =>
      _$ReportOverviewOnlineCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportOverviewOnline _$ReportOverviewOnlineFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ReportOverviewOnline', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['appointmentCount', 'percent']);
  final val = ReportOverviewOnline(
    appointmentCount: $checkedConvert(
      'appointmentCount',
      (v) => (v as num).toInt(),
    ),
    percent: $checkedConvert('percent', (v) => v as num?),
  );
  return val;
});

Map<String, dynamic> _$ReportOverviewOnlineToJson(
  ReportOverviewOnline instance,
) => <String, dynamic>{
  'appointmentCount': instance.appointmentCount,
  'percent': instance.percent,
};
