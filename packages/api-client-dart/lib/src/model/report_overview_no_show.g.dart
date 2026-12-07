// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_overview_no_show.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ReportOverviewNoShowCWProxy {
  ReportOverviewNoShow count(int count);

  ReportOverviewNoShow percent(num? percent);

  ReportOverviewNoShow lostRevenue(Money lostRevenue);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ReportOverviewNoShow(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ReportOverviewNoShow(...).copyWith(id: 12, name: "My name")
  /// ```
  ReportOverviewNoShow call({int count, num? percent, Money lostRevenue});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfReportOverviewNoShow.copyWith(...)` or call `instanceOfReportOverviewNoShow.copyWith.fieldName(value)` for a single field.
class _$ReportOverviewNoShowCWProxyImpl
    implements _$ReportOverviewNoShowCWProxy {
  const _$ReportOverviewNoShowCWProxyImpl(this._value);

  final ReportOverviewNoShow _value;

  @override
  ReportOverviewNoShow count(int count) => call(count: count);

  @override
  ReportOverviewNoShow percent(num? percent) => call(percent: percent);

  @override
  ReportOverviewNoShow lostRevenue(Money lostRevenue) =>
      call(lostRevenue: lostRevenue);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ReportOverviewNoShow(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ReportOverviewNoShow(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ReportOverviewNoShow call({
    Object? count = const $CopyWithPlaceholder(),
    Object? percent = const $CopyWithPlaceholder(),
    Object? lostRevenue = const $CopyWithPlaceholder(),
  }) {
    return ReportOverviewNoShow(
      count: count == const $CopyWithPlaceholder() || count == null
          ? _value.count
          // ignore: cast_nullable_to_non_nullable
          : count as int,
      percent: percent == const $CopyWithPlaceholder()
          ? _value.percent
          // ignore: cast_nullable_to_non_nullable
          : percent as num?,
      lostRevenue:
          lostRevenue == const $CopyWithPlaceholder() || lostRevenue == null
          ? _value.lostRevenue
          // ignore: cast_nullable_to_non_nullable
          : lostRevenue as Money,
    );
  }
}

extension $ReportOverviewNoShowCopyWith on ReportOverviewNoShow {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfReportOverviewNoShow.copyWith(...)` or `instanceOfReportOverviewNoShow.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ReportOverviewNoShowCWProxy get copyWith =>
      _$ReportOverviewNoShowCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportOverviewNoShow _$ReportOverviewNoShowFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ReportOverviewNoShow', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['count', 'percent', 'lostRevenue']);
  final val = ReportOverviewNoShow(
    count: $checkedConvert('count', (v) => (v as num).toInt()),
    percent: $checkedConvert('percent', (v) => v as num?),
    lostRevenue: $checkedConvert(
      'lostRevenue',
      (v) => Money.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$ReportOverviewNoShowToJson(
  ReportOverviewNoShow instance,
) => <String, dynamic>{
  'count': instance.count,
  'percent': instance.percent,
  'lostRevenue': instance.lostRevenue.toJson(),
};
