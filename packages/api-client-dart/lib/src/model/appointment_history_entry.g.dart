// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_history_entry.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AppointmentHistoryEntryCWProxy {
  AppointmentHistoryEntry occurredUtc(DateTime occurredUtc);

  AppointmentHistoryEntry kind(AppointmentHistoryEntryKindEnum kind);

  AppointmentHistoryEntry actorName(String? actorName);

  AppointmentHistoryEntry detail(String? detail);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AppointmentHistoryEntry(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AppointmentHistoryEntry(...).copyWith(id: 12, name: "My name")
  /// ```
  AppointmentHistoryEntry call({
    DateTime occurredUtc,
    AppointmentHistoryEntryKindEnum kind,
    String? actorName,
    String? detail,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAppointmentHistoryEntry.copyWith(...)` or call `instanceOfAppointmentHistoryEntry.copyWith.fieldName(value)` for a single field.
class _$AppointmentHistoryEntryCWProxyImpl
    implements _$AppointmentHistoryEntryCWProxy {
  const _$AppointmentHistoryEntryCWProxyImpl(this._value);

  final AppointmentHistoryEntry _value;

  @override
  AppointmentHistoryEntry occurredUtc(DateTime occurredUtc) =>
      call(occurredUtc: occurredUtc);

  @override
  AppointmentHistoryEntry kind(AppointmentHistoryEntryKindEnum kind) =>
      call(kind: kind);

  @override
  AppointmentHistoryEntry actorName(String? actorName) =>
      call(actorName: actorName);

  @override
  AppointmentHistoryEntry detail(String? detail) => call(detail: detail);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AppointmentHistoryEntry(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AppointmentHistoryEntry(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AppointmentHistoryEntry call({
    Object? occurredUtc = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? actorName = const $CopyWithPlaceholder(),
    Object? detail = const $CopyWithPlaceholder(),
  }) {
    return AppointmentHistoryEntry(
      occurredUtc:
          occurredUtc == const $CopyWithPlaceholder() || occurredUtc == null
          ? _value.occurredUtc
          // ignore: cast_nullable_to_non_nullable
          : occurredUtc as DateTime,
      kind: kind == const $CopyWithPlaceholder() || kind == null
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as AppointmentHistoryEntryKindEnum,
      actorName: actorName == const $CopyWithPlaceholder()
          ? _value.actorName
          // ignore: cast_nullable_to_non_nullable
          : actorName as String?,
      detail: detail == const $CopyWithPlaceholder()
          ? _value.detail
          // ignore: cast_nullable_to_non_nullable
          : detail as String?,
    );
  }
}

extension $AppointmentHistoryEntryCopyWith on AppointmentHistoryEntry {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAppointmentHistoryEntry.copyWith(...)` or `instanceOfAppointmentHistoryEntry.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AppointmentHistoryEntryCWProxy get copyWith =>
      _$AppointmentHistoryEntryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppointmentHistoryEntry _$AppointmentHistoryEntryFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AppointmentHistoryEntry', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['occurredUtc', 'kind']);
  final val = AppointmentHistoryEntry(
    occurredUtc: $checkedConvert(
      'occurredUtc',
      (v) => DateTime.parse(v as String),
    ),
    kind: $checkedConvert(
      'kind',
      (v) => $enumDecode(
        _$AppointmentHistoryEntryKindEnumEnumMap,
        v,
        unknownValue: AppointmentHistoryEntryKindEnum.unknownDefaultOpenApi,
      ),
    ),
    actorName: $checkedConvert('actorName', (v) => v as String?),
    detail: $checkedConvert('detail', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$AppointmentHistoryEntryToJson(
  AppointmentHistoryEntry instance,
) => <String, dynamic>{
  'occurredUtc': instance.occurredUtc.toIso8601String(),
  'kind': _$AppointmentHistoryEntryKindEnumEnumMap[instance.kind]!,
  'actorName': ?instance.actorName,
  'detail': ?instance.detail,
};

const _$AppointmentHistoryEntryKindEnumEnumMap = {
  AppointmentHistoryEntryKindEnum.created: 'Created',
  AppointmentHistoryEntryKindEnum.approved: 'Approved',
  AppointmentHistoryEntryKindEnum.declined: 'Declined',
  AppointmentHistoryEntryKindEnum.holdExpired: 'HoldExpired',
  AppointmentHistoryEntryKindEnum.rescheduled: 'Rescheduled',
  AppointmentHistoryEntryKindEnum.cancelled: 'Cancelled',
  AppointmentHistoryEntryKindEnum.checkedIn: 'CheckedIn',
  AppointmentHistoryEntryKindEnum.noShow: 'NoShow',
  AppointmentHistoryEntryKindEnum.noShowUndone: 'NoShowUndone',
  AppointmentHistoryEntryKindEnum.completed: 'Completed',
  AppointmentHistoryEntryKindEnum.depositReported: 'DepositReported',
  AppointmentHistoryEntryKindEnum.depositReceived: 'DepositReceived',
  AppointmentHistoryEntryKindEnum.notificationSent: 'NotificationSent',
  AppointmentHistoryEntryKindEnum.depositWaived: 'DepositWaived',
  AppointmentHistoryEntryKindEnum.depositReminded: 'DepositReminded',
  AppointmentHistoryEntryKindEnum.depositRefunded: 'DepositRefunded',
  AppointmentHistoryEntryKindEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
