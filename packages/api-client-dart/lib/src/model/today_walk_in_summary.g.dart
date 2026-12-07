// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'today_walk_in_summary.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TodayWalkInSummaryCWProxy {
  TodayWalkInSummary waitingCount(int waitingCount);

  TodayWalkInSummary estimatedWaitMinutesForNew(
    int? estimatedWaitMinutesForNew,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `TodayWalkInSummary(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// TodayWalkInSummary(...).copyWith(id: 12, name: "My name")
  /// ```
  TodayWalkInSummary call({int waitingCount, int? estimatedWaitMinutesForNew});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfTodayWalkInSummary.copyWith(...)` or call `instanceOfTodayWalkInSummary.copyWith.fieldName(value)` for a single field.
class _$TodayWalkInSummaryCWProxyImpl implements _$TodayWalkInSummaryCWProxy {
  const _$TodayWalkInSummaryCWProxyImpl(this._value);

  final TodayWalkInSummary _value;

  @override
  TodayWalkInSummary waitingCount(int waitingCount) =>
      call(waitingCount: waitingCount);

  @override
  TodayWalkInSummary estimatedWaitMinutesForNew(
    int? estimatedWaitMinutesForNew,
  ) => call(estimatedWaitMinutesForNew: estimatedWaitMinutesForNew);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `TodayWalkInSummary(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// TodayWalkInSummary(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  TodayWalkInSummary call({
    Object? waitingCount = const $CopyWithPlaceholder(),
    Object? estimatedWaitMinutesForNew = const $CopyWithPlaceholder(),
  }) {
    return TodayWalkInSummary(
      waitingCount:
          waitingCount == const $CopyWithPlaceholder() || waitingCount == null
          ? _value.waitingCount
          // ignore: cast_nullable_to_non_nullable
          : waitingCount as int,
      estimatedWaitMinutesForNew:
          estimatedWaitMinutesForNew == const $CopyWithPlaceholder()
          ? _value.estimatedWaitMinutesForNew
          // ignore: cast_nullable_to_non_nullable
          : estimatedWaitMinutesForNew as int?,
    );
  }
}

extension $TodayWalkInSummaryCopyWith on TodayWalkInSummary {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfTodayWalkInSummary.copyWith(...)` or `instanceOfTodayWalkInSummary.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TodayWalkInSummaryCWProxy get copyWith =>
      _$TodayWalkInSummaryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TodayWalkInSummary _$TodayWalkInSummaryFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TodayWalkInSummary', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['waitingCount']);
      final val = TodayWalkInSummary(
        waitingCount: $checkedConvert(
          'waitingCount',
          (v) => (v as num).toInt(),
        ),
        estimatedWaitMinutesForNew: $checkedConvert(
          'estimatedWaitMinutesForNew',
          (v) => (v as num?)?.toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$TodayWalkInSummaryToJson(TodayWalkInSummary instance) =>
    <String, dynamic>{
      'waitingCount': instance.waitingCount,
      'estimatedWaitMinutesForNew': ?instance.estimatedWaitMinutesForNew,
    };
