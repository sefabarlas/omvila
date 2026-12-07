// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_user_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageUserUpdateCWProxy {
  ManageUserUpdate role(MembershipRole role);

  ManageUserUpdate branchIds(List<String> branchIds);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageUserUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageUserUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageUserUpdate call({MembershipRole role, List<String> branchIds});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageUserUpdate.copyWith(...)` or call `instanceOfManageUserUpdate.copyWith.fieldName(value)` for a single field.
class _$ManageUserUpdateCWProxyImpl implements _$ManageUserUpdateCWProxy {
  const _$ManageUserUpdateCWProxyImpl(this._value);

  final ManageUserUpdate _value;

  @override
  ManageUserUpdate role(MembershipRole role) => call(role: role);

  @override
  ManageUserUpdate branchIds(List<String> branchIds) =>
      call(branchIds: branchIds);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageUserUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageUserUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageUserUpdate call({
    Object? role = const $CopyWithPlaceholder(),
    Object? branchIds = const $CopyWithPlaceholder(),
  }) {
    return ManageUserUpdate(
      role: role == const $CopyWithPlaceholder() || role == null
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as MembershipRole,
      branchIds: branchIds == const $CopyWithPlaceholder() || branchIds == null
          ? _value.branchIds
          // ignore: cast_nullable_to_non_nullable
          : branchIds as List<String>,
    );
  }
}

extension $ManageUserUpdateCopyWith on ManageUserUpdate {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageUserUpdate.copyWith(...)` or `instanceOfManageUserUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageUserUpdateCWProxy get copyWith => _$ManageUserUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageUserUpdate _$ManageUserUpdateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ManageUserUpdate', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['role', 'branchIds']);
      final val = ManageUserUpdate(
        role: $checkedConvert(
          'role',
          (v) => $enumDecode(
            _$MembershipRoleEnumMap,
            v,
            unknownValue: MembershipRole.unknownDefaultOpenApi,
          ),
        ),
        branchIds: $checkedConvert(
          'branchIds',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ManageUserUpdateToJson(ManageUserUpdate instance) =>
    <String, dynamic>{
      'role': _$MembershipRoleEnumMap[instance.role]!,
      'branchIds': instance.branchIds,
    };

const _$MembershipRoleEnumMap = {
  MembershipRole.owner: 'Owner',
  MembershipRole.branchManager: 'BranchManager',
  MembershipRole.staff: 'Staff',
  MembershipRole.unknownDefaultOpenApi: 'unknown_default_open_api',
};
