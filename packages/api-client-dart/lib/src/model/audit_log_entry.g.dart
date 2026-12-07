// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_log_entry.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AuditLogEntryCWProxy {
  AuditLogEntry id(int id);

  AuditLogEntry occurredUtc(DateTime occurredUtc);

  AuditLogEntry actor(AuditLogEntryActor actor);

  AuditLogEntry action(AuditLogEntryActionEnum action);

  AuditLogEntry entityType(String entityType);

  AuditLogEntry entityId(String? entityId);

  AuditLogEntry brand(AdminBrandRef? brand);

  AuditLogEntry changes(Map<String, Object> changes);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AuditLogEntry(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AuditLogEntry(...).copyWith(id: 12, name: "My name")
  /// ```
  AuditLogEntry call({
    int id,
    DateTime occurredUtc,
    AuditLogEntryActor actor,
    AuditLogEntryActionEnum action,
    String entityType,
    String? entityId,
    AdminBrandRef? brand,
    Map<String, Object> changes,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAuditLogEntry.copyWith(...)` or call `instanceOfAuditLogEntry.copyWith.fieldName(value)` for a single field.
class _$AuditLogEntryCWProxyImpl implements _$AuditLogEntryCWProxy {
  const _$AuditLogEntryCWProxyImpl(this._value);

  final AuditLogEntry _value;

  @override
  AuditLogEntry id(int id) => call(id: id);

  @override
  AuditLogEntry occurredUtc(DateTime occurredUtc) =>
      call(occurredUtc: occurredUtc);

  @override
  AuditLogEntry actor(AuditLogEntryActor actor) => call(actor: actor);

  @override
  AuditLogEntry action(AuditLogEntryActionEnum action) => call(action: action);

  @override
  AuditLogEntry entityType(String entityType) => call(entityType: entityType);

  @override
  AuditLogEntry entityId(String? entityId) => call(entityId: entityId);

  @override
  AuditLogEntry brand(AdminBrandRef? brand) => call(brand: brand);

  @override
  AuditLogEntry changes(Map<String, Object> changes) => call(changes: changes);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AuditLogEntry(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AuditLogEntry(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AuditLogEntry call({
    Object? id = const $CopyWithPlaceholder(),
    Object? occurredUtc = const $CopyWithPlaceholder(),
    Object? actor = const $CopyWithPlaceholder(),
    Object? action = const $CopyWithPlaceholder(),
    Object? entityType = const $CopyWithPlaceholder(),
    Object? entityId = const $CopyWithPlaceholder(),
    Object? brand = const $CopyWithPlaceholder(),
    Object? changes = const $CopyWithPlaceholder(),
  }) {
    return AuditLogEntry(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as int,
      occurredUtc:
          occurredUtc == const $CopyWithPlaceholder() || occurredUtc == null
          ? _value.occurredUtc
          // ignore: cast_nullable_to_non_nullable
          : occurredUtc as DateTime,
      actor: actor == const $CopyWithPlaceholder() || actor == null
          ? _value.actor
          // ignore: cast_nullable_to_non_nullable
          : actor as AuditLogEntryActor,
      action: action == const $CopyWithPlaceholder() || action == null
          ? _value.action
          // ignore: cast_nullable_to_non_nullable
          : action as AuditLogEntryActionEnum,
      entityType:
          entityType == const $CopyWithPlaceholder() || entityType == null
          ? _value.entityType
          // ignore: cast_nullable_to_non_nullable
          : entityType as String,
      entityId: entityId == const $CopyWithPlaceholder()
          ? _value.entityId
          // ignore: cast_nullable_to_non_nullable
          : entityId as String?,
      brand: brand == const $CopyWithPlaceholder()
          ? _value.brand
          // ignore: cast_nullable_to_non_nullable
          : brand as AdminBrandRef?,
      changes: changes == const $CopyWithPlaceholder() || changes == null
          ? _value.changes
          // ignore: cast_nullable_to_non_nullable
          : changes as Map<String, Object>,
    );
  }
}

extension $AuditLogEntryCopyWith on AuditLogEntry {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAuditLogEntry.copyWith(...)` or `instanceOfAuditLogEntry.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AuditLogEntryCWProxy get copyWith => _$AuditLogEntryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuditLogEntry _$AuditLogEntryFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AuditLogEntry', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'occurredUtc',
      'actor',
      'action',
      'entityType',
      'entityId',
      'brand',
      'changes',
    ],
  );
  final val = AuditLogEntry(
    id: $checkedConvert('id', (v) => (v as num).toInt()),
    occurredUtc: $checkedConvert(
      'occurredUtc',
      (v) => DateTime.parse(v as String),
    ),
    actor: $checkedConvert(
      'actor',
      (v) => AuditLogEntryActor.fromJson(v as Map<String, dynamic>),
    ),
    action: $checkedConvert(
      'action',
      (v) => $enumDecode(
        _$AuditLogEntryActionEnumEnumMap,
        v,
        unknownValue: AuditLogEntryActionEnum.unknownDefaultOpenApi,
      ),
    ),
    entityType: $checkedConvert('entityType', (v) => v as String),
    entityId: $checkedConvert('entityId', (v) => v as String?),
    brand: $checkedConvert(
      'brand',
      (v) =>
          v == null ? null : AdminBrandRef.fromJson(v as Map<String, dynamic>),
    ),
    changes: $checkedConvert(
      'changes',
      (v) =>
          (v as Map<String, dynamic>).map((k, e) => MapEntry(k, e as Object)),
    ),
  );
  return val;
});

Map<String, dynamic> _$AuditLogEntryToJson(AuditLogEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'occurredUtc': instance.occurredUtc.toIso8601String(),
      'actor': instance.actor.toJson(),
      'action': _$AuditLogEntryActionEnumEnumMap[instance.action]!,
      'entityType': instance.entityType,
      'entityId': instance.entityId,
      'brand': instance.brand?.toJson(),
      'changes': instance.changes,
    };

const _$AuditLogEntryActionEnumEnumMap = {
  AuditLogEntryActionEnum.create: 'Create',
  AuditLogEntryActionEnum.update: 'Update',
  AuditLogEntryActionEnum.delete: 'Delete',
  AuditLogEntryActionEnum.view: 'View',
  AuditLogEntryActionEnum.approve: 'Approve',
  AuditLogEntryActionEnum.match: 'Match',
  AuditLogEntryActionEnum.export_: 'Export',
  AuditLogEntryActionEnum.anonymize: 'Anonymize',
  AuditLogEntryActionEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
