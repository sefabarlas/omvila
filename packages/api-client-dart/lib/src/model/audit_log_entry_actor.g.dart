// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_log_entry_actor.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AuditLogEntryActorCWProxy {
  AuditLogEntryActor type(AuditLogEntryActorTypeEnum type);

  AuditLogEntryActor id(String? id);

  AuditLogEntryActor name(String? name);

  AuditLogEntryActor platformRole(PlatformRole? platformRole);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AuditLogEntryActor(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AuditLogEntryActor(...).copyWith(id: 12, name: "My name")
  /// ```
  AuditLogEntryActor call({
    AuditLogEntryActorTypeEnum type,
    String? id,
    String? name,
    PlatformRole? platformRole,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAuditLogEntryActor.copyWith(...)` or call `instanceOfAuditLogEntryActor.copyWith.fieldName(value)` for a single field.
class _$AuditLogEntryActorCWProxyImpl implements _$AuditLogEntryActorCWProxy {
  const _$AuditLogEntryActorCWProxyImpl(this._value);

  final AuditLogEntryActor _value;

  @override
  AuditLogEntryActor type(AuditLogEntryActorTypeEnum type) => call(type: type);

  @override
  AuditLogEntryActor id(String? id) => call(id: id);

  @override
  AuditLogEntryActor name(String? name) => call(name: name);

  @override
  AuditLogEntryActor platformRole(PlatformRole? platformRole) =>
      call(platformRole: platformRole);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AuditLogEntryActor(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AuditLogEntryActor(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AuditLogEntryActor call({
    Object? type = const $CopyWithPlaceholder(),
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? platformRole = const $CopyWithPlaceholder(),
  }) {
    return AuditLogEntryActor(
      type: type == const $CopyWithPlaceholder() || type == null
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as AuditLogEntryActorTypeEnum,
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String?,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String?,
      platformRole: platformRole == const $CopyWithPlaceholder()
          ? _value.platformRole
          // ignore: cast_nullable_to_non_nullable
          : platformRole as PlatformRole?,
    );
  }
}

extension $AuditLogEntryActorCopyWith on AuditLogEntryActor {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAuditLogEntryActor.copyWith(...)` or `instanceOfAuditLogEntryActor.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AuditLogEntryActorCWProxy get copyWith =>
      _$AuditLogEntryActorCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuditLogEntryActor _$AuditLogEntryActorFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AuditLogEntryActor', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['type', 'id', 'name', 'platformRole'],
      );
      final val = AuditLogEntryActor(
        type: $checkedConvert(
          'type',
          (v) => $enumDecode(
            _$AuditLogEntryActorTypeEnumEnumMap,
            v,
            unknownValue: AuditLogEntryActorTypeEnum.unknownDefaultOpenApi,
          ),
        ),
        id: $checkedConvert('id', (v) => v as String?),
        name: $checkedConvert('name', (v) => v as String?),
        platformRole: $checkedConvert(
          'platformRole',
          (v) => $enumDecodeNullable(
            _$PlatformRoleEnumMap,
            v,
            unknownValue: PlatformRole.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AuditLogEntryActorToJson(AuditLogEntryActor instance) =>
    <String, dynamic>{
      'type': _$AuditLogEntryActorTypeEnumEnumMap[instance.type]!,
      'id': instance.id,
      'name': instance.name,
      'platformRole': _$PlatformRoleEnumMap[instance.platformRole],
    };

const _$AuditLogEntryActorTypeEnumEnumMap = {
  AuditLogEntryActorTypeEnum.user: 'User',
  AuditLogEntryActorTypeEnum.platformUser: 'PlatformUser',
  AuditLogEntryActorTypeEnum.customer: 'Customer',
  AuditLogEntryActorTypeEnum.system: 'System',
  AuditLogEntryActorTypeEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$PlatformRoleEnumMap = {
  PlatformRole.platformAdmin: 'PlatformAdmin',
  PlatformRole.platformSupport: 'PlatformSupport',
  PlatformRole.platformFinance: 'PlatformFinance',
  PlatformRole.unknownDefaultOpenApi: 'unknown_default_open_api',
};
