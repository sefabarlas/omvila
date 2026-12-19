// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'staff_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StaffUpdateCWProxy {
  StaffUpdate fullName(String? fullName);

  StaffUpdate displayName(String? displayName);

  StaffUpdate title(String? title);

  StaffUpdate bio(String? bio);

  StaffUpdate role(StaffUpdateRoleEnum? role);

  StaffUpdate calendarColor(String? calendarColor);

  StaffUpdate branchIds(List<String>? branchIds);

  StaffUpdate serviceCommissionPercent(num? serviceCommissionPercent);

  StaffUpdate saleCommissionPercent(num? saleCommissionPercent);

  StaffUpdate isBookableOnline(bool? isBookableOnline);

  StaffUpdate isActive(bool? isActive);

  StaffUpdate phone(String? phone);

  StaffUpdate sendInvite(bool? sendInvite);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StaffUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StaffUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  StaffUpdate call({
    String? fullName,
    String? displayName,
    String? title,
    String? bio,
    StaffUpdateRoleEnum? role,
    String? calendarColor,
    List<String>? branchIds,
    num? serviceCommissionPercent,
    num? saleCommissionPercent,
    bool? isBookableOnline,
    bool? isActive,
    String? phone,
    bool? sendInvite,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfStaffUpdate.copyWith(...)` or call `instanceOfStaffUpdate.copyWith.fieldName(value)` for a single field.
class _$StaffUpdateCWProxyImpl implements _$StaffUpdateCWProxy {
  const _$StaffUpdateCWProxyImpl(this._value);

  final StaffUpdate _value;

  @override
  StaffUpdate fullName(String? fullName) => call(fullName: fullName);

  @override
  StaffUpdate displayName(String? displayName) =>
      call(displayName: displayName);

  @override
  StaffUpdate title(String? title) => call(title: title);

  @override
  StaffUpdate bio(String? bio) => call(bio: bio);

  @override
  StaffUpdate role(StaffUpdateRoleEnum? role) => call(role: role);

  @override
  StaffUpdate calendarColor(String? calendarColor) =>
      call(calendarColor: calendarColor);

  @override
  StaffUpdate branchIds(List<String>? branchIds) => call(branchIds: branchIds);

  @override
  StaffUpdate serviceCommissionPercent(num? serviceCommissionPercent) =>
      call(serviceCommissionPercent: serviceCommissionPercent);

  @override
  StaffUpdate saleCommissionPercent(num? saleCommissionPercent) =>
      call(saleCommissionPercent: saleCommissionPercent);

  @override
  StaffUpdate isBookableOnline(bool? isBookableOnline) =>
      call(isBookableOnline: isBookableOnline);

  @override
  StaffUpdate isActive(bool? isActive) => call(isActive: isActive);

  @override
  StaffUpdate phone(String? phone) => call(phone: phone);

  @override
  StaffUpdate sendInvite(bool? sendInvite) => call(sendInvite: sendInvite);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StaffUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StaffUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  StaffUpdate call({
    Object? fullName = const $CopyWithPlaceholder(),
    Object? displayName = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? bio = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
    Object? calendarColor = const $CopyWithPlaceholder(),
    Object? branchIds = const $CopyWithPlaceholder(),
    Object? serviceCommissionPercent = const $CopyWithPlaceholder(),
    Object? saleCommissionPercent = const $CopyWithPlaceholder(),
    Object? isBookableOnline = const $CopyWithPlaceholder(),
    Object? isActive = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? sendInvite = const $CopyWithPlaceholder(),
  }) {
    return StaffUpdate(
      fullName: fullName == const $CopyWithPlaceholder()
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String?,
      displayName: displayName == const $CopyWithPlaceholder()
          ? _value.displayName
          // ignore: cast_nullable_to_non_nullable
          : displayName as String?,
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String?,
      bio: bio == const $CopyWithPlaceholder()
          ? _value.bio
          // ignore: cast_nullable_to_non_nullable
          : bio as String?,
      role: role == const $CopyWithPlaceholder()
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as StaffUpdateRoleEnum?,
      calendarColor: calendarColor == const $CopyWithPlaceholder()
          ? _value.calendarColor
          // ignore: cast_nullable_to_non_nullable
          : calendarColor as String?,
      branchIds: branchIds == const $CopyWithPlaceholder()
          ? _value.branchIds
          // ignore: cast_nullable_to_non_nullable
          : branchIds as List<String>?,
      serviceCommissionPercent:
          serviceCommissionPercent == const $CopyWithPlaceholder()
          ? _value.serviceCommissionPercent
          // ignore: cast_nullable_to_non_nullable
          : serviceCommissionPercent as num?,
      saleCommissionPercent:
          saleCommissionPercent == const $CopyWithPlaceholder()
          ? _value.saleCommissionPercent
          // ignore: cast_nullable_to_non_nullable
          : saleCommissionPercent as num?,
      isBookableOnline: isBookableOnline == const $CopyWithPlaceholder()
          ? _value.isBookableOnline
          // ignore: cast_nullable_to_non_nullable
          : isBookableOnline as bool?,
      isActive: isActive == const $CopyWithPlaceholder()
          ? _value.isActive
          // ignore: cast_nullable_to_non_nullable
          : isActive as bool?,
      phone: phone == const $CopyWithPlaceholder()
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String?,
      sendInvite: sendInvite == const $CopyWithPlaceholder()
          ? _value.sendInvite
          // ignore: cast_nullable_to_non_nullable
          : sendInvite as bool?,
    );
  }
}

extension $StaffUpdateCopyWith on StaffUpdate {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfStaffUpdate.copyWith(...)` or `instanceOfStaffUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StaffUpdateCWProxy get copyWith => _$StaffUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StaffUpdate _$StaffUpdateFromJson(Map<String, dynamic> json) => $checkedCreate(
  'StaffUpdate',
  json,
  ($checkedConvert) {
    final val = StaffUpdate(
      fullName: $checkedConvert('fullName', (v) => v as String?),
      displayName: $checkedConvert('displayName', (v) => v as String?),
      title: $checkedConvert('title', (v) => v as String?),
      bio: $checkedConvert('bio', (v) => v as String?),
      role: $checkedConvert(
        'role',
        (v) => $enumDecodeNullable(
          _$StaffUpdateRoleEnumEnumMap,
          v,
          unknownValue: StaffUpdateRoleEnum.unknownDefaultOpenApi,
        ),
      ),
      calendarColor: $checkedConvert('calendarColor', (v) => v as String?),
      branchIds: $checkedConvert(
        'branchIds',
        (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
      ),
      serviceCommissionPercent: $checkedConvert(
        'serviceCommissionPercent',
        (v) => v as num?,
      ),
      saleCommissionPercent: $checkedConvert(
        'saleCommissionPercent',
        (v) => v as num?,
      ),
      isBookableOnline: $checkedConvert('isBookableOnline', (v) => v as bool?),
      isActive: $checkedConvert('isActive', (v) => v as bool?),
      phone: $checkedConvert('phone', (v) => v as String?),
      sendInvite: $checkedConvert('sendInvite', (v) => v as bool? ?? true),
    );
    return val;
  },
);

Map<String, dynamic> _$StaffUpdateToJson(StaffUpdate instance) =>
    <String, dynamic>{
      'fullName': ?instance.fullName,
      'displayName': instance.displayName,
      'title': instance.title,
      'bio': instance.bio,
      'role': ?_$StaffUpdateRoleEnumEnumMap[instance.role],
      'calendarColor': ?instance.calendarColor,
      'branchIds': ?instance.branchIds,
      'serviceCommissionPercent': ?instance.serviceCommissionPercent,
      'saleCommissionPercent': ?instance.saleCommissionPercent,
      'isBookableOnline': ?instance.isBookableOnline,
      'isActive': ?instance.isActive,
      'phone': ?instance.phone,
      'sendInvite': ?instance.sendInvite,
    };

const _$StaffUpdateRoleEnumEnumMap = {
  StaffUpdateRoleEnum.branchManager: 'BranchManager',
  StaffUpdateRoleEnum.staff: 'Staff',
  StaffUpdateRoleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
