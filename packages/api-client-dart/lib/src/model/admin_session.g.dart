// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_session.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminSessionCWProxy {
  AdminSession user(AdminSessionUser user);

  AdminSession role(PlatformRole role);

  AdminSession permissions(List<AdminPermission> permissions);

  AdminSession pendingApprovalCount(int pendingApprovalCount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminSession(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminSession(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminSession call({
    AdminSessionUser user,
    PlatformRole role,
    List<AdminPermission> permissions,
    int pendingApprovalCount,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminSession.copyWith(...)` or call `instanceOfAdminSession.copyWith.fieldName(value)` for a single field.
class _$AdminSessionCWProxyImpl implements _$AdminSessionCWProxy {
  const _$AdminSessionCWProxyImpl(this._value);

  final AdminSession _value;

  @override
  AdminSession user(AdminSessionUser user) => call(user: user);

  @override
  AdminSession role(PlatformRole role) => call(role: role);

  @override
  AdminSession permissions(List<AdminPermission> permissions) =>
      call(permissions: permissions);

  @override
  AdminSession pendingApprovalCount(int pendingApprovalCount) =>
      call(pendingApprovalCount: pendingApprovalCount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminSession(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminSession(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminSession call({
    Object? user = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
    Object? permissions = const $CopyWithPlaceholder(),
    Object? pendingApprovalCount = const $CopyWithPlaceholder(),
  }) {
    return AdminSession(
      user: user == const $CopyWithPlaceholder() || user == null
          ? _value.user
          // ignore: cast_nullable_to_non_nullable
          : user as AdminSessionUser,
      role: role == const $CopyWithPlaceholder() || role == null
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as PlatformRole,
      permissions:
          permissions == const $CopyWithPlaceholder() || permissions == null
          ? _value.permissions
          // ignore: cast_nullable_to_non_nullable
          : permissions as List<AdminPermission>,
      pendingApprovalCount:
          pendingApprovalCount == const $CopyWithPlaceholder() ||
              pendingApprovalCount == null
          ? _value.pendingApprovalCount
          // ignore: cast_nullable_to_non_nullable
          : pendingApprovalCount as int,
    );
  }
}

extension $AdminSessionCopyWith on AdminSession {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminSession.copyWith(...)` or `instanceOfAdminSession.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminSessionCWProxy get copyWith => _$AdminSessionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminSession _$AdminSessionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminSession', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'user',
          'role',
          'permissions',
          'pendingApprovalCount',
        ],
      );
      final val = AdminSession(
        user: $checkedConvert(
          'user',
          (v) => AdminSessionUser.fromJson(v as Map<String, dynamic>),
        ),
        role: $checkedConvert(
          'role',
          (v) => $enumDecode(
            _$PlatformRoleEnumMap,
            v,
            unknownValue: PlatformRole.unknownDefaultOpenApi,
          ),
        ),
        permissions: $checkedConvert(
          'permissions',
          (v) => (v as List<dynamic>)
              .map(
                (e) => $enumDecode(
                  _$AdminPermissionEnumMap,
                  e,
                  unknownValue: AdminPermission.unknownDefaultOpenApi,
                ),
              )
              .toList(),
        ),
        pendingApprovalCount: $checkedConvert(
          'pendingApprovalCount',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AdminSessionToJson(AdminSession instance) =>
    <String, dynamic>{
      'user': instance.user.toJson(),
      'role': _$PlatformRoleEnumMap[instance.role]!,
      'permissions': instance.permissions
          .map((e) => _$AdminPermissionEnumMap[e]!)
          .toList(),
      'pendingApprovalCount': instance.pendingApprovalCount,
    };

const _$PlatformRoleEnumMap = {
  PlatformRole.platformAdmin: 'PlatformAdmin',
  PlatformRole.platformSupport: 'PlatformSupport',
  PlatformRole.platformFinance: 'PlatformFinance',
  PlatformRole.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$AdminPermissionEnumMap = {
  AdminPermission.platformPeriodBrandsPeriodView: 'platform.brands.view',
  AdminPermission.platformPeriodBrandsPeriodManage: 'platform.brands.manage',
  AdminPermission.platformPeriodPaymentsPeriodMatch: 'platform.payments.match',
  AdminPermission.platformPeriodSmsSendersPeriodDecide:
      'platform.sms-senders.decide',
  AdminPermission.platformPeriodCreditsPeriodGrant: 'platform.credits.grant',
  AdminPermission.platformPeriodPlansPeriodView: 'platform.plans.view',
  AdminPermission.platformPeriodPlansPeriodManage: 'platform.plans.manage',
  AdminPermission.platformPeriodBillingPeriodManage: 'platform.billing.manage',
  AdminPermission.platformPeriodAuditPeriodView: 'platform.audit.view',
  AdminPermission.platformPeriodAuditPeriodExport: 'platform.audit.export',
  AdminPermission.platformPeriodAppVersionsPeriodView:
      'platform.app-versions.view',
  AdminPermission.platformPeriodAppVersionsPeriodManage:
      'platform.app-versions.manage',
  AdminPermission.unknownDefaultOpenApi: 'unknown_default_open_api',
};
