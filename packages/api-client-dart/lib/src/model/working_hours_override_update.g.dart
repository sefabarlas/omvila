// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'working_hours_override_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$WorkingHoursOverrideUpdateCWProxy {
  WorkingHoursOverrideUpdate fromDate(DateTime fromDate);

  WorkingHoursOverrideUpdate toDate(DateTime? toDate);

  WorkingHoursOverrideUpdate kind(WorkingHoursOverrideUpdateKindEnum kind);

  WorkingHoursOverrideUpdate isClosed(bool isClosed);

  WorkingHoursOverrideUpdate intervals(List<TimeInterval>? intervals);

  WorkingHoursOverrideUpdate note(String? note);

  WorkingHoursOverrideUpdate replaceIds(List<String>? replaceIds);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `WorkingHoursOverrideUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// WorkingHoursOverrideUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  WorkingHoursOverrideUpdate call({
    DateTime fromDate,
    DateTime? toDate,
    WorkingHoursOverrideUpdateKindEnum kind,
    bool isClosed,
    List<TimeInterval>? intervals,
    String? note,
    List<String>? replaceIds,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfWorkingHoursOverrideUpdate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfWorkingHoursOverrideUpdate.copyWith.fieldName(...)`
class _$WorkingHoursOverrideUpdateCWProxyImpl
    implements _$WorkingHoursOverrideUpdateCWProxy {
  const _$WorkingHoursOverrideUpdateCWProxyImpl(this._value);

  final WorkingHoursOverrideUpdate _value;

  @override
  WorkingHoursOverrideUpdate fromDate(DateTime fromDate) =>
      this(fromDate: fromDate);

  @override
  WorkingHoursOverrideUpdate toDate(DateTime? toDate) => this(toDate: toDate);

  @override
  WorkingHoursOverrideUpdate kind(WorkingHoursOverrideUpdateKindEnum kind) =>
      this(kind: kind);

  @override
  WorkingHoursOverrideUpdate isClosed(bool isClosed) =>
      this(isClosed: isClosed);

  @override
  WorkingHoursOverrideUpdate intervals(List<TimeInterval>? intervals) =>
      this(intervals: intervals);

  @override
  WorkingHoursOverrideUpdate note(String? note) => this(note: note);

  @override
  WorkingHoursOverrideUpdate replaceIds(List<String>? replaceIds) =>
      this(replaceIds: replaceIds);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `WorkingHoursOverrideUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// WorkingHoursOverrideUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  WorkingHoursOverrideUpdate call({
    Object? fromDate = const $CopyWithPlaceholder(),
    Object? toDate = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? isClosed = const $CopyWithPlaceholder(),
    Object? intervals = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
    Object? replaceIds = const $CopyWithPlaceholder(),
  }) {
    return WorkingHoursOverrideUpdate(
      fromDate: fromDate == const $CopyWithPlaceholder()
          ? _value.fromDate
          // ignore: cast_nullable_to_non_nullable
          : fromDate as DateTime,
      toDate: toDate == const $CopyWithPlaceholder()
          ? _value.toDate
          // ignore: cast_nullable_to_non_nullable
          : toDate as DateTime?,
      kind: kind == const $CopyWithPlaceholder()
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as WorkingHoursOverrideUpdateKindEnum,
      isClosed: isClosed == const $CopyWithPlaceholder()
          ? _value.isClosed
          // ignore: cast_nullable_to_non_nullable
          : isClosed as bool,
      intervals: intervals == const $CopyWithPlaceholder()
          ? _value.intervals
          // ignore: cast_nullable_to_non_nullable
          : intervals as List<TimeInterval>?,
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
      replaceIds: replaceIds == const $CopyWithPlaceholder()
          ? _value.replaceIds
          // ignore: cast_nullable_to_non_nullable
          : replaceIds as List<String>?,
    );
  }
}

extension $WorkingHoursOverrideUpdateCopyWith on WorkingHoursOverrideUpdate {
  /// Returns a callable class that can be used as follows: `instanceOfWorkingHoursOverrideUpdate.copyWith(...)` or like so:`instanceOfWorkingHoursOverrideUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$WorkingHoursOverrideUpdateCWProxy get copyWith =>
      _$WorkingHoursOverrideUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WorkingHoursOverrideUpdate _$WorkingHoursOverrideUpdateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('WorkingHoursOverrideUpdate', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['fromDate', 'kind', 'isClosed']);
  final val = WorkingHoursOverrideUpdate(
    fromDate: $checkedConvert(
      'fromDate',
      (v) => const DateOnlyConverter().fromJson(v as String),
    ),
    toDate: $checkedConvert(
      'toDate',
      (v) => _$JsonConverterFromJson<String, DateTime>(
        v,
        const DateOnlyConverter().fromJson,
      ),
    ),
    kind: $checkedConvert(
      'kind',
      (v) => $enumDecode(
        _$WorkingHoursOverrideUpdateKindEnumEnumMap,
        v,
        unknownValue: WorkingHoursOverrideUpdateKindEnum.unknownDefaultOpenApi,
      ),
    ),
    isClosed: $checkedConvert('isClosed', (v) => v as bool),
    intervals: $checkedConvert(
      'intervals',
      (v) => (v as List<dynamic>?)
          ?.map((e) => TimeInterval.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    note: $checkedConvert('note', (v) => v as String?),
    replaceIds: $checkedConvert(
      'replaceIds',
      (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$WorkingHoursOverrideUpdateToJson(
  WorkingHoursOverrideUpdate instance,
) => <String, dynamic>{
  'fromDate': const DateOnlyConverter().toJson(instance.fromDate),
  'toDate': ?_$JsonConverterToJson<String, DateTime>(
    instance.toDate,
    const DateOnlyConverter().toJson,
  ),
  'kind': _$WorkingHoursOverrideUpdateKindEnumEnumMap[instance.kind]!,
  'isClosed': instance.isClosed,
  'intervals': ?instance.intervals?.map((e) => e.toJson()).toList(),
  'note': instance.note,
  'replaceIds': ?instance.replaceIds,
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

const _$WorkingHoursOverrideUpdateKindEnumEnumMap = {
  WorkingHoursOverrideUpdateKindEnum.holiday: 'Holiday',
  WorkingHoursOverrideUpdateKindEnum.closure: 'Closure',
  WorkingHoursOverrideUpdateKindEnum.extraOpening: 'ExtraOpening',
  WorkingHoursOverrideUpdateKindEnum.shortDay: 'ShortDay',
  WorkingHoursOverrideUpdateKindEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
