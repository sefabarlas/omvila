// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'walk_in_queue.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$WalkInQueueCWProxy {
  WalkInQueue branchId(String branchId);

  WalkInQueue date(DateTime date);

  WalkInQueue timeZone(String timeZone);

  WalkInQueue generatedUtc(DateTime generatedUtc);

  WalkInQueue items(List<WalkInTicketView> items);

  WalkInQueue waitingCount(int waitingCount);

  WalkInQueue oldestJoinedUtc(DateTime? oldestJoinedUtc);

  WalkInQueue estimatedWaitMinutesForNew(int? estimatedWaitMinutesForNew);

  WalkInQueue servedCount(int servedCount);

  WalkInQueue nextQueueNumber(int nextQueueNumber);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `WalkInQueue(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// WalkInQueue(...).copyWith(id: 12, name: "My name")
  /// ```
  WalkInQueue call({
    String branchId,
    DateTime date,
    String timeZone,
    DateTime generatedUtc,
    List<WalkInTicketView> items,
    int waitingCount,
    DateTime? oldestJoinedUtc,
    int? estimatedWaitMinutesForNew,
    int servedCount,
    int nextQueueNumber,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfWalkInQueue.copyWith(...)` or call `instanceOfWalkInQueue.copyWith.fieldName(value)` for a single field.
class _$WalkInQueueCWProxyImpl implements _$WalkInQueueCWProxy {
  const _$WalkInQueueCWProxyImpl(this._value);

  final WalkInQueue _value;

  @override
  WalkInQueue branchId(String branchId) => call(branchId: branchId);

  @override
  WalkInQueue date(DateTime date) => call(date: date);

  @override
  WalkInQueue timeZone(String timeZone) => call(timeZone: timeZone);

  @override
  WalkInQueue generatedUtc(DateTime generatedUtc) =>
      call(generatedUtc: generatedUtc);

  @override
  WalkInQueue items(List<WalkInTicketView> items) => call(items: items);

  @override
  WalkInQueue waitingCount(int waitingCount) =>
      call(waitingCount: waitingCount);

  @override
  WalkInQueue oldestJoinedUtc(DateTime? oldestJoinedUtc) =>
      call(oldestJoinedUtc: oldestJoinedUtc);

  @override
  WalkInQueue estimatedWaitMinutesForNew(int? estimatedWaitMinutesForNew) =>
      call(estimatedWaitMinutesForNew: estimatedWaitMinutesForNew);

  @override
  WalkInQueue servedCount(int servedCount) => call(servedCount: servedCount);

  @override
  WalkInQueue nextQueueNumber(int nextQueueNumber) =>
      call(nextQueueNumber: nextQueueNumber);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `WalkInQueue(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// WalkInQueue(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  WalkInQueue call({
    Object? branchId = const $CopyWithPlaceholder(),
    Object? date = const $CopyWithPlaceholder(),
    Object? timeZone = const $CopyWithPlaceholder(),
    Object? generatedUtc = const $CopyWithPlaceholder(),
    Object? items = const $CopyWithPlaceholder(),
    Object? waitingCount = const $CopyWithPlaceholder(),
    Object? oldestJoinedUtc = const $CopyWithPlaceholder(),
    Object? estimatedWaitMinutesForNew = const $CopyWithPlaceholder(),
    Object? servedCount = const $CopyWithPlaceholder(),
    Object? nextQueueNumber = const $CopyWithPlaceholder(),
  }) {
    return WalkInQueue(
      branchId: branchId == const $CopyWithPlaceholder() || branchId == null
          ? _value.branchId
          // ignore: cast_nullable_to_non_nullable
          : branchId as String,
      date: date == const $CopyWithPlaceholder() || date == null
          ? _value.date
          // ignore: cast_nullable_to_non_nullable
          : date as DateTime,
      timeZone: timeZone == const $CopyWithPlaceholder() || timeZone == null
          ? _value.timeZone
          // ignore: cast_nullable_to_non_nullable
          : timeZone as String,
      generatedUtc:
          generatedUtc == const $CopyWithPlaceholder() || generatedUtc == null
          ? _value.generatedUtc
          // ignore: cast_nullable_to_non_nullable
          : generatedUtc as DateTime,
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<WalkInTicketView>,
      waitingCount:
          waitingCount == const $CopyWithPlaceholder() || waitingCount == null
          ? _value.waitingCount
          // ignore: cast_nullable_to_non_nullable
          : waitingCount as int,
      oldestJoinedUtc: oldestJoinedUtc == const $CopyWithPlaceholder()
          ? _value.oldestJoinedUtc
          // ignore: cast_nullable_to_non_nullable
          : oldestJoinedUtc as DateTime?,
      estimatedWaitMinutesForNew:
          estimatedWaitMinutesForNew == const $CopyWithPlaceholder()
          ? _value.estimatedWaitMinutesForNew
          // ignore: cast_nullable_to_non_nullable
          : estimatedWaitMinutesForNew as int?,
      servedCount:
          servedCount == const $CopyWithPlaceholder() || servedCount == null
          ? _value.servedCount
          // ignore: cast_nullable_to_non_nullable
          : servedCount as int,
      nextQueueNumber:
          nextQueueNumber == const $CopyWithPlaceholder() ||
              nextQueueNumber == null
          ? _value.nextQueueNumber
          // ignore: cast_nullable_to_non_nullable
          : nextQueueNumber as int,
    );
  }
}

extension $WalkInQueueCopyWith on WalkInQueue {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfWalkInQueue.copyWith(...)` or `instanceOfWalkInQueue.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$WalkInQueueCWProxy get copyWith => _$WalkInQueueCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WalkInQueue _$WalkInQueueFromJson(Map<String, dynamic> json) => $checkedCreate(
  'WalkInQueue',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'branchId',
        'date',
        'timeZone',
        'generatedUtc',
        'items',
        'waitingCount',
        'servedCount',
        'nextQueueNumber',
      ],
    );
    final val = WalkInQueue(
      branchId: $checkedConvert('branchId', (v) => v as String),
      date: $checkedConvert(
        'date',
        (v) => const DateOnlyConverter().fromJson(v as String),
      ),
      timeZone: $checkedConvert('timeZone', (v) => v as String),
      generatedUtc: $checkedConvert(
        'generatedUtc',
        (v) => DateTime.parse(v as String),
      ),
      items: $checkedConvert(
        'items',
        (v) => (v as List<dynamic>)
            .map((e) => WalkInTicketView.fromJson(e as Map<String, dynamic>))
            .toList(),
      ),
      waitingCount: $checkedConvert('waitingCount', (v) => (v as num).toInt()),
      oldestJoinedUtc: $checkedConvert(
        'oldestJoinedUtc',
        (v) => v == null ? null : DateTime.parse(v as String),
      ),
      estimatedWaitMinutesForNew: $checkedConvert(
        'estimatedWaitMinutesForNew',
        (v) => (v as num?)?.toInt(),
      ),
      servedCount: $checkedConvert('servedCount', (v) => (v as num).toInt()),
      nextQueueNumber: $checkedConvert(
        'nextQueueNumber',
        (v) => (v as num).toInt(),
      ),
    );
    return val;
  },
);

Map<String, dynamic> _$WalkInQueueToJson(WalkInQueue instance) =>
    <String, dynamic>{
      'branchId': instance.branchId,
      'date': const DateOnlyConverter().toJson(instance.date),
      'timeZone': instance.timeZone,
      'generatedUtc': instance.generatedUtc.toIso8601String(),
      'items': instance.items.map((e) => e.toJson()).toList(),
      'waitingCount': instance.waitingCount,
      'oldestJoinedUtc': ?instance.oldestJoinedUtc?.toIso8601String(),
      'estimatedWaitMinutesForNew': ?instance.estimatedWaitMinutesForNew,
      'servedCount': instance.servedCount,
      'nextQueueNumber': instance.nextQueueNumber,
    };
