// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_brand_session.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminBrandSessionCWProxy {
  AdminBrandSession id(String id);

  AdminBrandSession fullName(String fullName);

  AdminBrandSession role(MembershipRole role);

  AdminBrandSession client(AdminBrandSessionClientEnum client);

  AdminBrandSession signedInUtc(DateTime signedInUtc);

  AdminBrandSession lastActiveUtc(DateTime lastActiveUtc);

  AdminBrandSession closedUtc(DateTime? closedUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandSession(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandSession(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminBrandSession call({
    String id,
    String fullName,
    MembershipRole role,
    AdminBrandSessionClientEnum client,
    DateTime signedInUtc,
    DateTime lastActiveUtc,
    DateTime? closedUtc,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminBrandSession.copyWith(...)` or call `instanceOfAdminBrandSession.copyWith.fieldName(value)` for a single field.
class _$AdminBrandSessionCWProxyImpl implements _$AdminBrandSessionCWProxy {
  const _$AdminBrandSessionCWProxyImpl(this._value);

  final AdminBrandSession _value;

  @override
  AdminBrandSession id(String id) => call(id: id);

  @override
  AdminBrandSession fullName(String fullName) => call(fullName: fullName);

  @override
  AdminBrandSession role(MembershipRole role) => call(role: role);

  @override
  AdminBrandSession client(AdminBrandSessionClientEnum client) =>
      call(client: client);

  @override
  AdminBrandSession signedInUtc(DateTime signedInUtc) =>
      call(signedInUtc: signedInUtc);

  @override
  AdminBrandSession lastActiveUtc(DateTime lastActiveUtc) =>
      call(lastActiveUtc: lastActiveUtc);

  @override
  AdminBrandSession closedUtc(DateTime? closedUtc) =>
      call(closedUtc: closedUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandSession(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandSession(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminBrandSession call({
    Object? id = const $CopyWithPlaceholder(),
    Object? fullName = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
    Object? client = const $CopyWithPlaceholder(),
    Object? signedInUtc = const $CopyWithPlaceholder(),
    Object? lastActiveUtc = const $CopyWithPlaceholder(),
    Object? closedUtc = const $CopyWithPlaceholder(),
  }) {
    return AdminBrandSession(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      fullName: fullName == const $CopyWithPlaceholder() || fullName == null
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String,
      role: role == const $CopyWithPlaceholder() || role == null
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as MembershipRole,
      client: client == const $CopyWithPlaceholder() || client == null
          ? _value.client
          // ignore: cast_nullable_to_non_nullable
          : client as AdminBrandSessionClientEnum,
      signedInUtc:
          signedInUtc == const $CopyWithPlaceholder() || signedInUtc == null
          ? _value.signedInUtc
          // ignore: cast_nullable_to_non_nullable
          : signedInUtc as DateTime,
      lastActiveUtc:
          lastActiveUtc == const $CopyWithPlaceholder() || lastActiveUtc == null
          ? _value.lastActiveUtc
          // ignore: cast_nullable_to_non_nullable
          : lastActiveUtc as DateTime,
      closedUtc: closedUtc == const $CopyWithPlaceholder()
          ? _value.closedUtc
          // ignore: cast_nullable_to_non_nullable
          : closedUtc as DateTime?,
    );
  }
}

extension $AdminBrandSessionCopyWith on AdminBrandSession {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminBrandSession.copyWith(...)` or `instanceOfAdminBrandSession.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminBrandSessionCWProxy get copyWith =>
      _$AdminBrandSessionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminBrandSession _$AdminBrandSessionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminBrandSession', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'fullName',
          'role',
          'client',
          'signedInUtc',
          'lastActiveUtc',
          'closedUtc',
        ],
      );
      final val = AdminBrandSession(
        id: $checkedConvert('id', (v) => v as String),
        fullName: $checkedConvert('fullName', (v) => v as String),
        role: $checkedConvert(
          'role',
          (v) => $enumDecode(
            _$MembershipRoleEnumMap,
            v,
            unknownValue: MembershipRole.unknownDefaultOpenApi,
          ),
        ),
        client: $checkedConvert(
          'client',
          (v) => $enumDecode(
            _$AdminBrandSessionClientEnumEnumMap,
            v,
            unknownValue: AdminBrandSessionClientEnum.unknownDefaultOpenApi,
          ),
        ),
        signedInUtc: $checkedConvert(
          'signedInUtc',
          (v) => DateTime.parse(v as String),
        ),
        lastActiveUtc: $checkedConvert(
          'lastActiveUtc',
          (v) => DateTime.parse(v as String),
        ),
        closedUtc: $checkedConvert(
          'closedUtc',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AdminBrandSessionToJson(AdminBrandSession instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fullName': instance.fullName,
      'role': _$MembershipRoleEnumMap[instance.role]!,
      'client': _$AdminBrandSessionClientEnumEnumMap[instance.client]!,
      'signedInUtc': instance.signedInUtc.toIso8601String(),
      'lastActiveUtc': instance.lastActiveUtc.toIso8601String(),
      'closedUtc': instance.closedUtc?.toIso8601String(),
    };

const _$MembershipRoleEnumMap = {
  MembershipRole.owner: 'Owner',
  MembershipRole.branchManager: 'BranchManager',
  MembershipRole.staff: 'Staff',
  MembershipRole.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$AdminBrandSessionClientEnumEnumMap = {
  AdminBrandSessionClientEnum.web: 'Web',
  AdminBrandSessionClientEnum.businessApp: 'BusinessApp',
  AdminBrandSessionClientEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
