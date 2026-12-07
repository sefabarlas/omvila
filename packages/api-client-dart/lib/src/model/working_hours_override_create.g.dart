// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'working_hours_override_create.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$WorkingHoursOverrideCreateCWProxy {
  WorkingHoursOverrideCreate fromDate(DateTime fromDate);

  WorkingHoursOverrideCreate toDate(DateTime? toDate);

  WorkingHoursOverrideCreate kind(WorkingHoursOverrideCreateKindEnum kind);

  WorkingHoursOverrideCreate isClosed(bool isClosed);

  WorkingHoursOverrideCreate intervals(List<TimeInterval>? intervals);

  WorkingHoursOverrideCreate note(String? note);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `WorkingHoursOverrideCreate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// WorkingHoursOverrideCreate(...).copyWith(id: 12, name: "My name")
  /// ```
  WorkingHoursOverrideCreate call({
    DateTime fromDate,
    DateTime? toDate,
    WorkingHoursOverrideCreateKindEnum kind,
    bool isClosed,
    List<TimeInterval>? intervals,
    String? note,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfWorkingHoursOverrideCreate.copyWith(...)` or call `instanceOfWorkingHoursOverrideCreate.copyWith.fieldName(value)` for a single field.
class _$WorkingHoursOverrideCreateCWProxyImpl
    implements _$WorkingHoursOverrideCreateCWProxy {
  const _$WorkingHoursOverrideCreateCWProxyImpl(this._value);

  final WorkingHoursOverrideCreate _value;

  @override
  WorkingHoursOverrideCreate fromDate(DateTime fromDate) =>
      call(fromDate: fromDate);

  @override
  WorkingHoursOverrideCreate toDate(DateTime? toDate) => call(toDate: toDate);

  @override
  WorkingHoursOverrideCreate kind(WorkingHoursOverrideCreateKindEnum kind) =>
      call(kind: kind);

  @override
  WorkingHoursOverrideCreate isClosed(bool isClosed) =>
      call(isClosed: isClosed);

  @override
  WorkingHoursOverrideCreate intervals(List<TimeInterval>? intervals) =>
      call(intervals: intervals);

  @override
  WorkingHoursOverrideCreate note(String? note) => call(note: note);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `WorkingHoursOverrideCreate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// WorkingHoursOverrideCreate(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  WorkingHoursOverrideCreate call({
    Object? fromDate = const $CopyWithPlaceholder(),
    Object? toDate = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? isClosed = const $CopyWithPlaceholder(),
    Object? intervals = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
  }) {
    return WorkingHoursOverrideCreate(
      fromDate: fromDate == const $CopyWithPlaceholder() || fromDate == null
          ? _value.fromDate
          // ignore: cast_nullable_to_non_nullable
          : fromDate as DateTime,
      toDate: toDate == const $CopyWithPlaceholder()
          ? _value.toDate
          // ignore: cast_nullable_to_non_nullable
          : toDate as DateTime?,
      kind: kind == const $CopyWithPlaceholder() || kind == null
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as WorkingHoursOverrideCreateKindEnum,
      isClosed: isClosed == const $CopyWithPlaceholder() || isClosed == null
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
    );
  }
}

extension $WorkingHoursOverrideCreateCopyWith on WorkingHoursOverrideCreate {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfWorkingHoursOverrideCreate.copyWith(...)` or `instanceOfWorkingHoursOverrideCreate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$WorkingHoursOverrideCreateCWProxy get copyWith =>
      _$WorkingHoursOverrideCreateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WorkingHoursOverrideCreate _$WorkingHoursOverrideCreateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('WorkingHoursOverrideCreate', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['fromDate', 'kind', 'isClosed']);
  final val = WorkingHoursOverrideCreate(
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
        _$WorkingHoursOverrideCreateKindEnumEnumMap,
        v,
        unknownValue: WorkingHoursOverrideCreateKindEnum.unknownDefaultOpenApi,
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
  );
  return val;
});

Map<String, dynamic> _$WorkingHoursOverrideCreateToJson(
  WorkingHoursOverrideCreate instance,
) => <String, dynamic>{
  'fromDate': const DateOnlyConverter().toJson(instance.fromDate),
  'toDate': ?_$JsonConverterToJson<String, DateTime>(
    instance.toDate,
    const DateOnlyConverter().toJson,
  ),
  'kind': _$WorkingHoursOverrideCreateKindEnumEnumMap[instance.kind]!,
  'isClosed': instance.isClosed,
  'intervals': ?instance.intervals?.map((e) => e.toJson()).toList(),
  'note': instance.note,
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

const _$WorkingHoursOverrideCreateKindEnumEnumMap = {
  WorkingHoursOverrideCreateKindEnum.holiday: 'Holiday',
  WorkingHoursOverrideCreateKindEnum.closure: 'Closure',
  WorkingHoursOverrideCreateKindEnum.extraOpening: 'ExtraOpening',
  WorkingHoursOverrideCreateKindEnum.shortDay: 'ShortDay',
  WorkingHoursOverrideCreateKindEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
