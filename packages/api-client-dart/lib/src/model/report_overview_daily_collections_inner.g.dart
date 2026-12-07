// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_overview_daily_collections_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ReportOverviewDailyCollectionsInnerCWProxy {
  ReportOverviewDailyCollectionsInner date(DateTime date);

  ReportOverviewDailyCollectionsInner amountMinor(int amountMinor);

  ReportOverviewDailyCollectionsInner isClosed(bool isClosed);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ReportOverviewDailyCollectionsInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ReportOverviewDailyCollectionsInner(...).copyWith(id: 12, name: "My name")
  /// ```
  ReportOverviewDailyCollectionsInner call({
    DateTime date,
    int amountMinor,
    bool isClosed,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfReportOverviewDailyCollectionsInner.copyWith(...)` or call `instanceOfReportOverviewDailyCollectionsInner.copyWith.fieldName(value)` for a single field.
class _$ReportOverviewDailyCollectionsInnerCWProxyImpl
    implements _$ReportOverviewDailyCollectionsInnerCWProxy {
  const _$ReportOverviewDailyCollectionsInnerCWProxyImpl(this._value);

  final ReportOverviewDailyCollectionsInner _value;

  @override
  ReportOverviewDailyCollectionsInner date(DateTime date) => call(date: date);

  @override
  ReportOverviewDailyCollectionsInner amountMinor(int amountMinor) =>
      call(amountMinor: amountMinor);

  @override
  ReportOverviewDailyCollectionsInner isClosed(bool isClosed) =>
      call(isClosed: isClosed);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ReportOverviewDailyCollectionsInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ReportOverviewDailyCollectionsInner(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ReportOverviewDailyCollectionsInner call({
    Object? date = const $CopyWithPlaceholder(),
    Object? amountMinor = const $CopyWithPlaceholder(),
    Object? isClosed = const $CopyWithPlaceholder(),
  }) {
    return ReportOverviewDailyCollectionsInner(
      date: date == const $CopyWithPlaceholder() || date == null
          ? _value.date
          // ignore: cast_nullable_to_non_nullable
          : date as DateTime,
      amountMinor:
          amountMinor == const $CopyWithPlaceholder() || amountMinor == null
          ? _value.amountMinor
          // ignore: cast_nullable_to_non_nullable
          : amountMinor as int,
      isClosed: isClosed == const $CopyWithPlaceholder() || isClosed == null
          ? _value.isClosed
          // ignore: cast_nullable_to_non_nullable
          : isClosed as bool,
    );
  }
}

extension $ReportOverviewDailyCollectionsInnerCopyWith
    on ReportOverviewDailyCollectionsInner {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfReportOverviewDailyCollectionsInner.copyWith(...)` or `instanceOfReportOverviewDailyCollectionsInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ReportOverviewDailyCollectionsInnerCWProxy get copyWith =>
      _$ReportOverviewDailyCollectionsInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportOverviewDailyCollectionsInner
_$ReportOverviewDailyCollectionsInnerFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ReportOverviewDailyCollectionsInner', json, (
      $checkedConvert,
    ) {
      $checkKeys(json, requiredKeys: const ['date', 'amountMinor', 'isClosed']);
      final val = ReportOverviewDailyCollectionsInner(
        date: $checkedConvert(
          'date',
          (v) => const DateOnlyConverter().fromJson(v as String),
        ),
        amountMinor: $checkedConvert('amountMinor', (v) => (v as num).toInt()),
        isClosed: $checkedConvert('isClosed', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$ReportOverviewDailyCollectionsInnerToJson(
  ReportOverviewDailyCollectionsInner instance,
) => <String, dynamic>{
  'date': const DateOnlyConverter().toJson(instance.date),
  'amountMinor': instance.amountMinor,
  'isClosed': instance.isClosed,
};
