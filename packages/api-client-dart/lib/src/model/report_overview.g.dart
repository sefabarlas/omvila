// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_overview.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ReportOverviewCWProxy {
  ReportOverview branchId(String? branchId);

  ReportOverview timeZone(String timeZone);

  ReportOverview from(DateTime from);

  ReportOverview to(DateTime to);

  ReportOverview earnedRevenue(Money earnedRevenue);

  ReportOverview completedAppointmentCount(int completedAppointmentCount);

  ReportOverview earnedRevenueChangePercent(num? earnedRevenueChangePercent);

  ReportOverview collections(Money collections);

  ReportOverview noShow(ReportOverviewNoShow noShow);

  ReportOverview online(ReportOverviewOnline online);

  ReportOverview dailyCollections(
    List<ReportOverviewDailyCollectionsInner> dailyCollections,
  );

  ReportOverview currency(ReportOverviewCurrencyEnum currency);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ReportOverview(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ReportOverview(...).copyWith(id: 12, name: "My name")
  /// ```
  ReportOverview call({
    String? branchId,
    String timeZone,
    DateTime from,
    DateTime to,
    Money earnedRevenue,
    int completedAppointmentCount,
    num? earnedRevenueChangePercent,
    Money collections,
    ReportOverviewNoShow noShow,
    ReportOverviewOnline online,
    List<ReportOverviewDailyCollectionsInner> dailyCollections,
    ReportOverviewCurrencyEnum currency,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfReportOverview.copyWith(...)` or call `instanceOfReportOverview.copyWith.fieldName(value)` for a single field.
class _$ReportOverviewCWProxyImpl implements _$ReportOverviewCWProxy {
  const _$ReportOverviewCWProxyImpl(this._value);

  final ReportOverview _value;

  @override
  ReportOverview branchId(String? branchId) => call(branchId: branchId);

  @override
  ReportOverview timeZone(String timeZone) => call(timeZone: timeZone);

  @override
  ReportOverview from(DateTime from) => call(from: from);

  @override
  ReportOverview to(DateTime to) => call(to: to);

  @override
  ReportOverview earnedRevenue(Money earnedRevenue) =>
      call(earnedRevenue: earnedRevenue);

  @override
  ReportOverview completedAppointmentCount(int completedAppointmentCount) =>
      call(completedAppointmentCount: completedAppointmentCount);

  @override
  ReportOverview earnedRevenueChangePercent(num? earnedRevenueChangePercent) =>
      call(earnedRevenueChangePercent: earnedRevenueChangePercent);

  @override
  ReportOverview collections(Money collections) =>
      call(collections: collections);

  @override
  ReportOverview noShow(ReportOverviewNoShow noShow) => call(noShow: noShow);

  @override
  ReportOverview online(ReportOverviewOnline online) => call(online: online);

  @override
  ReportOverview dailyCollections(
    List<ReportOverviewDailyCollectionsInner> dailyCollections,
  ) => call(dailyCollections: dailyCollections);

  @override
  ReportOverview currency(ReportOverviewCurrencyEnum currency) =>
      call(currency: currency);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ReportOverview(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ReportOverview(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ReportOverview call({
    Object? branchId = const $CopyWithPlaceholder(),
    Object? timeZone = const $CopyWithPlaceholder(),
    Object? from = const $CopyWithPlaceholder(),
    Object? to = const $CopyWithPlaceholder(),
    Object? earnedRevenue = const $CopyWithPlaceholder(),
    Object? completedAppointmentCount = const $CopyWithPlaceholder(),
    Object? earnedRevenueChangePercent = const $CopyWithPlaceholder(),
    Object? collections = const $CopyWithPlaceholder(),
    Object? noShow = const $CopyWithPlaceholder(),
    Object? online = const $CopyWithPlaceholder(),
    Object? dailyCollections = const $CopyWithPlaceholder(),
    Object? currency = const $CopyWithPlaceholder(),
  }) {
    return ReportOverview(
      branchId: branchId == const $CopyWithPlaceholder()
          ? _value.branchId
          // ignore: cast_nullable_to_non_nullable
          : branchId as String?,
      timeZone: timeZone == const $CopyWithPlaceholder() || timeZone == null
          ? _value.timeZone
          // ignore: cast_nullable_to_non_nullable
          : timeZone as String,
      from: from == const $CopyWithPlaceholder() || from == null
          ? _value.from
          // ignore: cast_nullable_to_non_nullable
          : from as DateTime,
      to: to == const $CopyWithPlaceholder() || to == null
          ? _value.to
          // ignore: cast_nullable_to_non_nullable
          : to as DateTime,
      earnedRevenue:
          earnedRevenue == const $CopyWithPlaceholder() || earnedRevenue == null
          ? _value.earnedRevenue
          // ignore: cast_nullable_to_non_nullable
          : earnedRevenue as Money,
      completedAppointmentCount:
          completedAppointmentCount == const $CopyWithPlaceholder() ||
              completedAppointmentCount == null
          ? _value.completedAppointmentCount
          // ignore: cast_nullable_to_non_nullable
          : completedAppointmentCount as int,
      earnedRevenueChangePercent:
          earnedRevenueChangePercent == const $CopyWithPlaceholder()
          ? _value.earnedRevenueChangePercent
          // ignore: cast_nullable_to_non_nullable
          : earnedRevenueChangePercent as num?,
      collections:
          collections == const $CopyWithPlaceholder() || collections == null
          ? _value.collections
          // ignore: cast_nullable_to_non_nullable
          : collections as Money,
      noShow: noShow == const $CopyWithPlaceholder() || noShow == null
          ? _value.noShow
          // ignore: cast_nullable_to_non_nullable
          : noShow as ReportOverviewNoShow,
      online: online == const $CopyWithPlaceholder() || online == null
          ? _value.online
          // ignore: cast_nullable_to_non_nullable
          : online as ReportOverviewOnline,
      dailyCollections:
          dailyCollections == const $CopyWithPlaceholder() ||
              dailyCollections == null
          ? _value.dailyCollections
          // ignore: cast_nullable_to_non_nullable
          : dailyCollections as List<ReportOverviewDailyCollectionsInner>,
      currency: currency == const $CopyWithPlaceholder() || currency == null
          ? _value.currency
          // ignore: cast_nullable_to_non_nullable
          : currency as ReportOverviewCurrencyEnum,
    );
  }
}

extension $ReportOverviewCopyWith on ReportOverview {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfReportOverview.copyWith(...)` or `instanceOfReportOverview.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ReportOverviewCWProxy get copyWith => _$ReportOverviewCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportOverview _$ReportOverviewFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ReportOverview', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'branchId',
          'timeZone',
          'from',
          'to',
          'earnedRevenue',
          'completedAppointmentCount',
          'earnedRevenueChangePercent',
          'collections',
          'noShow',
          'online',
          'dailyCollections',
          'currency',
        ],
      );
      final val = ReportOverview(
        branchId: $checkedConvert('branchId', (v) => v as String?),
        timeZone: $checkedConvert('timeZone', (v) => v as String),
        from: $checkedConvert(
          'from',
          (v) => const DateOnlyConverter().fromJson(v as String),
        ),
        to: $checkedConvert(
          'to',
          (v) => const DateOnlyConverter().fromJson(v as String),
        ),
        earnedRevenue: $checkedConvert(
          'earnedRevenue',
          (v) => Money.fromJson(v as Map<String, dynamic>),
        ),
        completedAppointmentCount: $checkedConvert(
          'completedAppointmentCount',
          (v) => (v as num).toInt(),
        ),
        earnedRevenueChangePercent: $checkedConvert(
          'earnedRevenueChangePercent',
          (v) => v as num?,
        ),
        collections: $checkedConvert(
          'collections',
          (v) => Money.fromJson(v as Map<String, dynamic>),
        ),
        noShow: $checkedConvert(
          'noShow',
          (v) => ReportOverviewNoShow.fromJson(v as Map<String, dynamic>),
        ),
        online: $checkedConvert(
          'online',
          (v) => ReportOverviewOnline.fromJson(v as Map<String, dynamic>),
        ),
        dailyCollections: $checkedConvert(
          'dailyCollections',
          (v) => (v as List<dynamic>)
              .map(
                (e) => ReportOverviewDailyCollectionsInner.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
        currency: $checkedConvert(
          'currency',
          (v) => $enumDecode(
            _$ReportOverviewCurrencyEnumEnumMap,
            v,
            unknownValue: ReportOverviewCurrencyEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ReportOverviewToJson(
  ReportOverview instance,
) => <String, dynamic>{
  'branchId': instance.branchId,
  'timeZone': instance.timeZone,
  'from': const DateOnlyConverter().toJson(instance.from),
  'to': const DateOnlyConverter().toJson(instance.to),
  'earnedRevenue': instance.earnedRevenue.toJson(),
  'completedAppointmentCount': instance.completedAppointmentCount,
  'earnedRevenueChangePercent': instance.earnedRevenueChangePercent,
  'collections': instance.collections.toJson(),
  'noShow': instance.noShow.toJson(),
  'online': instance.online.toJson(),
  'dailyCollections': instance.dailyCollections.map((e) => e.toJson()).toList(),
  'currency': _$ReportOverviewCurrencyEnumEnumMap[instance.currency]!,
};

const _$ReportOverviewCurrencyEnumEnumMap = {
  ReportOverviewCurrencyEnum.TRY: 'TRY',
  ReportOverviewCurrencyEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
