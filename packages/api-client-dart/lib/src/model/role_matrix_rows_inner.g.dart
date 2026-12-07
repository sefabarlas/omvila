// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'role_matrix_rows_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RoleMatrixRowsInnerCWProxy {
  RoleMatrixRowsInner group(RoleMatrixRowsInnerGroupEnum group);

  RoleMatrixRowsInner permissions(List<String> permissions);

  RoleMatrixRowsInner owner(RoleAccessLevel owner);

  RoleMatrixRowsInner branchManager(RoleAccessLevel branchManager);

  RoleMatrixRowsInner staff(RoleAccessLevel staff);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `RoleMatrixRowsInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// RoleMatrixRowsInner(...).copyWith(id: 12, name: "My name")
  /// ```
  RoleMatrixRowsInner call({
    RoleMatrixRowsInnerGroupEnum group,
    List<String> permissions,
    RoleAccessLevel owner,
    RoleAccessLevel branchManager,
    RoleAccessLevel staff,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfRoleMatrixRowsInner.copyWith(...)` or call `instanceOfRoleMatrixRowsInner.copyWith.fieldName(value)` for a single field.
class _$RoleMatrixRowsInnerCWProxyImpl implements _$RoleMatrixRowsInnerCWProxy {
  const _$RoleMatrixRowsInnerCWProxyImpl(this._value);

  final RoleMatrixRowsInner _value;

  @override
  RoleMatrixRowsInner group(RoleMatrixRowsInnerGroupEnum group) =>
      call(group: group);

  @override
  RoleMatrixRowsInner permissions(List<String> permissions) =>
      call(permissions: permissions);

  @override
  RoleMatrixRowsInner owner(RoleAccessLevel owner) => call(owner: owner);

  @override
  RoleMatrixRowsInner branchManager(RoleAccessLevel branchManager) =>
      call(branchManager: branchManager);

  @override
  RoleMatrixRowsInner staff(RoleAccessLevel staff) => call(staff: staff);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `RoleMatrixRowsInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// RoleMatrixRowsInner(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  RoleMatrixRowsInner call({
    Object? group = const $CopyWithPlaceholder(),
    Object? permissions = const $CopyWithPlaceholder(),
    Object? owner = const $CopyWithPlaceholder(),
    Object? branchManager = const $CopyWithPlaceholder(),
    Object? staff = const $CopyWithPlaceholder(),
  }) {
    return RoleMatrixRowsInner(
      group: group == const $CopyWithPlaceholder() || group == null
          ? _value.group
          // ignore: cast_nullable_to_non_nullable
          : group as RoleMatrixRowsInnerGroupEnum,
      permissions:
          permissions == const $CopyWithPlaceholder() || permissions == null
          ? _value.permissions
          // ignore: cast_nullable_to_non_nullable
          : permissions as List<String>,
      owner: owner == const $CopyWithPlaceholder() || owner == null
          ? _value.owner
          // ignore: cast_nullable_to_non_nullable
          : owner as RoleAccessLevel,
      branchManager:
          branchManager == const $CopyWithPlaceholder() || branchManager == null
          ? _value.branchManager
          // ignore: cast_nullable_to_non_nullable
          : branchManager as RoleAccessLevel,
      staff: staff == const $CopyWithPlaceholder() || staff == null
          ? _value.staff
          // ignore: cast_nullable_to_non_nullable
          : staff as RoleAccessLevel,
    );
  }
}

extension $RoleMatrixRowsInnerCopyWith on RoleMatrixRowsInner {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfRoleMatrixRowsInner.copyWith(...)` or `instanceOfRoleMatrixRowsInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RoleMatrixRowsInnerCWProxy get copyWith =>
      _$RoleMatrixRowsInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RoleMatrixRowsInner _$RoleMatrixRowsInnerFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RoleMatrixRowsInner', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'group',
          'permissions',
          'owner',
          'branchManager',
          'staff',
        ],
      );
      final val = RoleMatrixRowsInner(
        group: $checkedConvert(
          'group',
          (v) => $enumDecode(
            _$RoleMatrixRowsInnerGroupEnumEnumMap,
            v,
            unknownValue: RoleMatrixRowsInnerGroupEnum.unknownDefaultOpenApi,
          ),
        ),
        permissions: $checkedConvert(
          'permissions',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        owner: $checkedConvert(
          'owner',
          (v) => $enumDecode(
            _$RoleAccessLevelEnumMap,
            v,
            unknownValue: RoleAccessLevel.unknownDefaultOpenApi,
          ),
        ),
        branchManager: $checkedConvert(
          'branchManager',
          (v) => $enumDecode(
            _$RoleAccessLevelEnumMap,
            v,
            unknownValue: RoleAccessLevel.unknownDefaultOpenApi,
          ),
        ),
        staff: $checkedConvert(
          'staff',
          (v) => $enumDecode(
            _$RoleAccessLevelEnumMap,
            v,
            unknownValue: RoleAccessLevel.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$RoleMatrixRowsInnerToJson(
  RoleMatrixRowsInner instance,
) => <String, dynamic>{
  'group': _$RoleMatrixRowsInnerGroupEnumEnumMap[instance.group]!,
  'permissions': instance.permissions,
  'owner': _$RoleAccessLevelEnumMap[instance.owner]!,
  'branchManager': _$RoleAccessLevelEnumMap[instance.branchManager]!,
  'staff': _$RoleAccessLevelEnumMap[instance.staff]!,
};

const _$RoleMatrixRowsInnerGroupEnumEnumMap = {
  RoleMatrixRowsInnerGroupEnum.calendarAndAppointments:
      'CalendarAndAppointments',
  RoleMatrixRowsInnerGroupEnum.customerPhone: 'CustomerPhone',
  RoleMatrixRowsInnerGroupEnum.customerCardAndNotes: 'CustomerCardAndNotes',
  RoleMatrixRowsInnerGroupEnum.cashAndPayments: 'CashAndPayments',
  RoleMatrixRowsInnerGroupEnum.reportsAndCommission: 'ReportsAndCommission',
  RoleMatrixRowsInnerGroupEnum.servicesAndPrices: 'ServicesAndPrices',
  RoleMatrixRowsInnerGroupEnum.settings: 'Settings',
  RoleMatrixRowsInnerGroupEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$RoleAccessLevelEnumMap = {
  RoleAccessLevel.all: 'All',
  RoleAccessLevel.branch: 'Branch',
  RoleAccessLevel.own: 'Own',
  RoleAccessLevel.none: 'None',
  RoleAccessLevel.unknownDefaultOpenApi: 'unknown_default_open_api',
};
