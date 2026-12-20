// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'staff_detail.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StaffDetailCWProxy {
  StaffDetail id(String id);

  StaffDetail fullName(String fullName);

  StaffDetail displayName(String? displayName);

  StaffDetail title(String? title);

  StaffDetail photoUrl(String? photoUrl);

  StaffDetail calendarColor(String calendarColor);

  StaffDetail isBookableOnline(bool isBookableOnline);

  StaffDetail isActive(bool isActive);

  StaffDetail branchIds(List<String> branchIds);

  StaffDetail role(StaffDetailRoleEnum? role);

  StaffDetail membershipStatus(
    StaffDetailMembershipStatusEnum? membershipStatus,
  );

  StaffDetail phoneMasked(String? phoneMasked);

  StaffDetail phone(String? phone);

  StaffDetail bio(String? bio);

  StaffDetail serviceCommissionPercent(num serviceCommissionPercent);

  StaffDetail saleCommissionPercent(num saleCommissionPercent);

  StaffDetail services(List<StaffServiceAssignment> services);

  StaffDetail workingHours(List<StaffDetailAllOfWorkingHours> workingHours);

  StaffDetail googleCalendarStatus(
    StaffDetailGoogleCalendarStatusEnum? googleCalendarStatus,
  );

  StaffDetail version(String version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StaffDetail(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StaffDetail(...).copyWith(id: 12, name: "My name")
  /// ```
  StaffDetail call({
    String id,
    String fullName,
    String? displayName,
    String? title,
    String? photoUrl,
    String calendarColor,
    bool isBookableOnline,
    bool isActive,
    List<String> branchIds,
    StaffDetailRoleEnum? role,
    StaffDetailMembershipStatusEnum? membershipStatus,
    String? phoneMasked,
    String? phone,
    String? bio,
    num serviceCommissionPercent,
    num saleCommissionPercent,
    List<StaffServiceAssignment> services,
    List<StaffDetailAllOfWorkingHours> workingHours,
    StaffDetailGoogleCalendarStatusEnum? googleCalendarStatus,
    String version,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfStaffDetail.copyWith(...)` or call `instanceOfStaffDetail.copyWith.fieldName(value)` for a single field.
class _$StaffDetailCWProxyImpl implements _$StaffDetailCWProxy {
  const _$StaffDetailCWProxyImpl(this._value);

  final StaffDetail _value;

  @override
  StaffDetail id(String id) => call(id: id);

  @override
  StaffDetail fullName(String fullName) => call(fullName: fullName);

  @override
  StaffDetail displayName(String? displayName) =>
      call(displayName: displayName);

  @override
  StaffDetail title(String? title) => call(title: title);

  @override
  StaffDetail photoUrl(String? photoUrl) => call(photoUrl: photoUrl);

  @override
  StaffDetail calendarColor(String calendarColor) =>
      call(calendarColor: calendarColor);

  @override
  StaffDetail isBookableOnline(bool isBookableOnline) =>
      call(isBookableOnline: isBookableOnline);

  @override
  StaffDetail isActive(bool isActive) => call(isActive: isActive);

  @override
  StaffDetail branchIds(List<String> branchIds) => call(branchIds: branchIds);

  @override
  StaffDetail role(StaffDetailRoleEnum? role) => call(role: role);

  @override
  StaffDetail membershipStatus(
    StaffDetailMembershipStatusEnum? membershipStatus,
  ) => call(membershipStatus: membershipStatus);

  @override
  StaffDetail phoneMasked(String? phoneMasked) =>
      call(phoneMasked: phoneMasked);

  @override
  StaffDetail phone(String? phone) => call(phone: phone);

  @override
  StaffDetail bio(String? bio) => call(bio: bio);

  @override
  StaffDetail serviceCommissionPercent(num serviceCommissionPercent) =>
      call(serviceCommissionPercent: serviceCommissionPercent);

  @override
  StaffDetail saleCommissionPercent(num saleCommissionPercent) =>
      call(saleCommissionPercent: saleCommissionPercent);

  @override
  StaffDetail services(List<StaffServiceAssignment> services) =>
      call(services: services);

  @override
  StaffDetail workingHours(List<StaffDetailAllOfWorkingHours> workingHours) =>
      call(workingHours: workingHours);

  @override
  StaffDetail googleCalendarStatus(
    StaffDetailGoogleCalendarStatusEnum? googleCalendarStatus,
  ) => call(googleCalendarStatus: googleCalendarStatus);

  @override
  StaffDetail version(String version) => call(version: version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StaffDetail(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StaffDetail(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  StaffDetail call({
    Object? id = const $CopyWithPlaceholder(),
    Object? fullName = const $CopyWithPlaceholder(),
    Object? displayName = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? photoUrl = const $CopyWithPlaceholder(),
    Object? calendarColor = const $CopyWithPlaceholder(),
    Object? isBookableOnline = const $CopyWithPlaceholder(),
    Object? isActive = const $CopyWithPlaceholder(),
    Object? branchIds = const $CopyWithPlaceholder(),
    Object? role = const $CopyWithPlaceholder(),
    Object? membershipStatus = const $CopyWithPlaceholder(),
    Object? phoneMasked = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? bio = const $CopyWithPlaceholder(),
    Object? serviceCommissionPercent = const $CopyWithPlaceholder(),
    Object? saleCommissionPercent = const $CopyWithPlaceholder(),
    Object? services = const $CopyWithPlaceholder(),
    Object? workingHours = const $CopyWithPlaceholder(),
    Object? googleCalendarStatus = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return StaffDetail(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      fullName: fullName == const $CopyWithPlaceholder() || fullName == null
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String,
      displayName: displayName == const $CopyWithPlaceholder()
          ? _value.displayName
          // ignore: cast_nullable_to_non_nullable
          : displayName as String?,
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String?,
      photoUrl: photoUrl == const $CopyWithPlaceholder()
          ? _value.photoUrl
          // ignore: cast_nullable_to_non_nullable
          : photoUrl as String?,
      calendarColor:
          calendarColor == const $CopyWithPlaceholder() || calendarColor == null
          ? _value.calendarColor
          // ignore: cast_nullable_to_non_nullable
          : calendarColor as String,
      isBookableOnline:
          isBookableOnline == const $CopyWithPlaceholder() ||
              isBookableOnline == null
          ? _value.isBookableOnline
          // ignore: cast_nullable_to_non_nullable
          : isBookableOnline as bool,
      isActive: isActive == const $CopyWithPlaceholder() || isActive == null
          ? _value.isActive
          // ignore: cast_nullable_to_non_nullable
          : isActive as bool,
      branchIds: branchIds == const $CopyWithPlaceholder() || branchIds == null
          ? _value.branchIds
          // ignore: cast_nullable_to_non_nullable
          : branchIds as List<String>,
      role: role == const $CopyWithPlaceholder()
          ? _value.role
          // ignore: cast_nullable_to_non_nullable
          : role as StaffDetailRoleEnum?,
      membershipStatus: membershipStatus == const $CopyWithPlaceholder()
          ? _value.membershipStatus
          // ignore: cast_nullable_to_non_nullable
          : membershipStatus as StaffDetailMembershipStatusEnum?,
      phoneMasked: phoneMasked == const $CopyWithPlaceholder()
          ? _value.phoneMasked
          // ignore: cast_nullable_to_non_nullable
          : phoneMasked as String?,
      phone: phone == const $CopyWithPlaceholder()
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String?,
      bio: bio == const $CopyWithPlaceholder()
          ? _value.bio
          // ignore: cast_nullable_to_non_nullable
          : bio as String?,
      serviceCommissionPercent:
          serviceCommissionPercent == const $CopyWithPlaceholder() ||
              serviceCommissionPercent == null
          ? _value.serviceCommissionPercent
          // ignore: cast_nullable_to_non_nullable
          : serviceCommissionPercent as num,
      saleCommissionPercent:
          saleCommissionPercent == const $CopyWithPlaceholder() ||
              saleCommissionPercent == null
          ? _value.saleCommissionPercent
          // ignore: cast_nullable_to_non_nullable
          : saleCommissionPercent as num,
      services: services == const $CopyWithPlaceholder() || services == null
          ? _value.services
          // ignore: cast_nullable_to_non_nullable
          : services as List<StaffServiceAssignment>,
      workingHours:
          workingHours == const $CopyWithPlaceholder() || workingHours == null
          ? _value.workingHours
          // ignore: cast_nullable_to_non_nullable
          : workingHours as List<StaffDetailAllOfWorkingHours>,
      googleCalendarStatus: googleCalendarStatus == const $CopyWithPlaceholder()
          ? _value.googleCalendarStatus
          // ignore: cast_nullable_to_non_nullable
          : googleCalendarStatus as StaffDetailGoogleCalendarStatusEnum?,
      version: version == const $CopyWithPlaceholder() || version == null
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
    );
  }
}

extension $StaffDetailCopyWith on StaffDetail {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfStaffDetail.copyWith(...)` or `instanceOfStaffDetail.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StaffDetailCWProxy get copyWith => _$StaffDetailCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StaffDetail _$StaffDetailFromJson(Map<String, dynamic> json) =>
    $checkedCreate('StaffDetail', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'fullName',
          'calendarColor',
          'isBookableOnline',
          'isActive',
          'branchIds',
          'serviceCommissionPercent',
          'saleCommissionPercent',
          'services',
          'workingHours',
          'version',
        ],
      );
      final val = StaffDetail(
        id: $checkedConvert('id', (v) => v as String),
        fullName: $checkedConvert('fullName', (v) => v as String),
        displayName: $checkedConvert('displayName', (v) => v as String?),
        title: $checkedConvert('title', (v) => v as String?),
        photoUrl: $checkedConvert('photoUrl', (v) => v as String?),
        calendarColor: $checkedConvert('calendarColor', (v) => v as String),
        isBookableOnline: $checkedConvert('isBookableOnline', (v) => v as bool),
        isActive: $checkedConvert('isActive', (v) => v as bool),
        branchIds: $checkedConvert(
          'branchIds',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        role: $checkedConvert(
          'role',
          (v) => $enumDecodeNullable(
            _$StaffDetailRoleEnumEnumMap,
            v,
            unknownValue: StaffDetailRoleEnum.unknownDefaultOpenApi,
          ),
        ),
        membershipStatus: $checkedConvert(
          'membershipStatus',
          (v) => $enumDecodeNullable(
            _$StaffDetailMembershipStatusEnumEnumMap,
            v,
            unknownValue: StaffDetailMembershipStatusEnum.unknownDefaultOpenApi,
          ),
        ),
        phoneMasked: $checkedConvert('phoneMasked', (v) => v as String?),
        phone: $checkedConvert('phone', (v) => v as String?),
        bio: $checkedConvert('bio', (v) => v as String?),
        serviceCommissionPercent: $checkedConvert(
          'serviceCommissionPercent',
          (v) => v as num,
        ),
        saleCommissionPercent: $checkedConvert(
          'saleCommissionPercent',
          (v) => v as num,
        ),
        services: $checkedConvert(
          'services',
          (v) => (v as List<dynamic>)
              .map(
                (e) =>
                    StaffServiceAssignment.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
        workingHours: $checkedConvert(
          'workingHours',
          (v) => (v as List<dynamic>)
              .map(
                (e) => StaffDetailAllOfWorkingHours.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
        googleCalendarStatus: $checkedConvert(
          'googleCalendarStatus',
          (v) => $enumDecodeNullable(
            _$StaffDetailGoogleCalendarStatusEnumEnumMap,
            v,
            unknownValue:
                StaffDetailGoogleCalendarStatusEnum.unknownDefaultOpenApi,
          ),
        ),
        version: $checkedConvert('version', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$StaffDetailToJson(StaffDetail instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fullName': instance.fullName,
      'displayName': ?instance.displayName,
      'title': ?instance.title,
      'photoUrl': ?instance.photoUrl,
      'calendarColor': instance.calendarColor,
      'isBookableOnline': instance.isBookableOnline,
      'isActive': instance.isActive,
      'branchIds': instance.branchIds,
      'role': ?_$StaffDetailRoleEnumEnumMap[instance.role],
      'membershipStatus':
          ?_$StaffDetailMembershipStatusEnumEnumMap[instance.membershipStatus],
      'phoneMasked': ?instance.phoneMasked,
      'phone': ?instance.phone,
      'bio': ?instance.bio,
      'serviceCommissionPercent': instance.serviceCommissionPercent,
      'saleCommissionPercent': instance.saleCommissionPercent,
      'services': instance.services.map((e) => e.toJson()).toList(),
      'workingHours': instance.workingHours.map((e) => e.toJson()).toList(),
      'googleCalendarStatus':
          ?_$StaffDetailGoogleCalendarStatusEnumEnumMap[instance
              .googleCalendarStatus],
      'version': instance.version,
    };

const _$StaffDetailRoleEnumEnumMap = {
  StaffDetailRoleEnum.owner: 'Owner',
  StaffDetailRoleEnum.branchManager: 'BranchManager',
  StaffDetailRoleEnum.staff: 'Staff',
  StaffDetailRoleEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$StaffDetailMembershipStatusEnumEnumMap = {
  StaffDetailMembershipStatusEnum.invited: 'Invited',
  StaffDetailMembershipStatusEnum.active: 'Active',
  StaffDetailMembershipStatusEnum.disabled: 'Disabled',
  StaffDetailMembershipStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$StaffDetailGoogleCalendarStatusEnumEnumMap = {
  StaffDetailGoogleCalendarStatusEnum.active: 'Active',
  StaffDetailGoogleCalendarStatusEnum.tokenExpired: 'TokenExpired',
  StaffDetailGoogleCalendarStatusEnum.revoked: 'Revoked',
  StaffDetailGoogleCalendarStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
