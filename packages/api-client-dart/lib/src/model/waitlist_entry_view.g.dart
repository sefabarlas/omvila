// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'waitlist_entry_view.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$WaitlistEntryViewCWProxy {
  WaitlistEntryView id(String id);

  WaitlistEntryView branchId(String branchId);

  WaitlistEntryView status(WaitlistEntryStatus status);

  WaitlistEntryView customer(CustomerRef customer);

  WaitlistEntryView serviceIds(List<String> serviceIds);

  WaitlistEntryView serviceNames(List<String> serviceNames);

  WaitlistEntryView preferredStaffId(String? preferredStaffId);

  WaitlistEntryView preferredStaffName(String? preferredStaffName);

  WaitlistEntryView acceptOtherStaff(bool acceptOtherStaff);

  WaitlistEntryView dates(List<DateTime> dates);

  WaitlistEntryView timeWindows(List<WaitlistTimeWindow> timeWindows);

  WaitlistEntryView note(String? note);

  WaitlistEntryView joinedUtc(DateTime joinedUtc);

  WaitlistEntryView source_(WaitlistEntryViewSource_Enum source_);

  WaitlistEntryView pendingOffer(WaitlistOfferView? pendingOffer);

  WaitlistEntryView version(String version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `WaitlistEntryView(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// WaitlistEntryView(...).copyWith(id: 12, name: "My name")
  /// ```
  WaitlistEntryView call({
    String id,
    String branchId,
    WaitlistEntryStatus status,
    CustomerRef customer,
    List<String> serviceIds,
    List<String> serviceNames,
    String? preferredStaffId,
    String? preferredStaffName,
    bool acceptOtherStaff,
    List<DateTime> dates,
    List<WaitlistTimeWindow> timeWindows,
    String? note,
    DateTime joinedUtc,
    WaitlistEntryViewSource_Enum source_,
    WaitlistOfferView? pendingOffer,
    String version,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfWaitlistEntryView.copyWith(...)` or call `instanceOfWaitlistEntryView.copyWith.fieldName(value)` for a single field.
class _$WaitlistEntryViewCWProxyImpl implements _$WaitlistEntryViewCWProxy {
  const _$WaitlistEntryViewCWProxyImpl(this._value);

  final WaitlistEntryView _value;

  @override
  WaitlistEntryView id(String id) => call(id: id);

  @override
  WaitlistEntryView branchId(String branchId) => call(branchId: branchId);

  @override
  WaitlistEntryView status(WaitlistEntryStatus status) => call(status: status);

  @override
  WaitlistEntryView customer(CustomerRef customer) => call(customer: customer);

  @override
  WaitlistEntryView serviceIds(List<String> serviceIds) =>
      call(serviceIds: serviceIds);

  @override
  WaitlistEntryView serviceNames(List<String> serviceNames) =>
      call(serviceNames: serviceNames);

  @override
  WaitlistEntryView preferredStaffId(String? preferredStaffId) =>
      call(preferredStaffId: preferredStaffId);

  @override
  WaitlistEntryView preferredStaffName(String? preferredStaffName) =>
      call(preferredStaffName: preferredStaffName);

  @override
  WaitlistEntryView acceptOtherStaff(bool acceptOtherStaff) =>
      call(acceptOtherStaff: acceptOtherStaff);

  @override
  WaitlistEntryView dates(List<DateTime> dates) => call(dates: dates);

  @override
  WaitlistEntryView timeWindows(List<WaitlistTimeWindow> timeWindows) =>
      call(timeWindows: timeWindows);

  @override
  WaitlistEntryView note(String? note) => call(note: note);

  @override
  WaitlistEntryView joinedUtc(DateTime joinedUtc) => call(joinedUtc: joinedUtc);

  @override
  WaitlistEntryView source_(WaitlistEntryViewSource_Enum source_) =>
      call(source_: source_);

  @override
  WaitlistEntryView pendingOffer(WaitlistOfferView? pendingOffer) =>
      call(pendingOffer: pendingOffer);

  @override
  WaitlistEntryView version(String version) => call(version: version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `WaitlistEntryView(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// WaitlistEntryView(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  WaitlistEntryView call({
    Object? id = const $CopyWithPlaceholder(),
    Object? branchId = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? customer = const $CopyWithPlaceholder(),
    Object? serviceIds = const $CopyWithPlaceholder(),
    Object? serviceNames = const $CopyWithPlaceholder(),
    Object? preferredStaffId = const $CopyWithPlaceholder(),
    Object? preferredStaffName = const $CopyWithPlaceholder(),
    Object? acceptOtherStaff = const $CopyWithPlaceholder(),
    Object? dates = const $CopyWithPlaceholder(),
    Object? timeWindows = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
    Object? joinedUtc = const $CopyWithPlaceholder(),
    Object? source_ = const $CopyWithPlaceholder(),
    Object? pendingOffer = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return WaitlistEntryView(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      branchId: branchId == const $CopyWithPlaceholder() || branchId == null
          ? _value.branchId
          // ignore: cast_nullable_to_non_nullable
          : branchId as String,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as WaitlistEntryStatus,
      customer: customer == const $CopyWithPlaceholder() || customer == null
          ? _value.customer
          // ignore: cast_nullable_to_non_nullable
          : customer as CustomerRef,
      serviceIds:
          serviceIds == const $CopyWithPlaceholder() || serviceIds == null
          ? _value.serviceIds
          // ignore: cast_nullable_to_non_nullable
          : serviceIds as List<String>,
      serviceNames:
          serviceNames == const $CopyWithPlaceholder() || serviceNames == null
          ? _value.serviceNames
          // ignore: cast_nullable_to_non_nullable
          : serviceNames as List<String>,
      preferredStaffId: preferredStaffId == const $CopyWithPlaceholder()
          ? _value.preferredStaffId
          // ignore: cast_nullable_to_non_nullable
          : preferredStaffId as String?,
      preferredStaffName: preferredStaffName == const $CopyWithPlaceholder()
          ? _value.preferredStaffName
          // ignore: cast_nullable_to_non_nullable
          : preferredStaffName as String?,
      acceptOtherStaff:
          acceptOtherStaff == const $CopyWithPlaceholder() ||
              acceptOtherStaff == null
          ? _value.acceptOtherStaff
          // ignore: cast_nullable_to_non_nullable
          : acceptOtherStaff as bool,
      dates: dates == const $CopyWithPlaceholder() || dates == null
          ? _value.dates
          // ignore: cast_nullable_to_non_nullable
          : dates as List<DateTime>,
      timeWindows:
          timeWindows == const $CopyWithPlaceholder() || timeWindows == null
          ? _value.timeWindows
          // ignore: cast_nullable_to_non_nullable
          : timeWindows as List<WaitlistTimeWindow>,
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
      joinedUtc: joinedUtc == const $CopyWithPlaceholder() || joinedUtc == null
          ? _value.joinedUtc
          // ignore: cast_nullable_to_non_nullable
          : joinedUtc as DateTime,
      source_: source_ == const $CopyWithPlaceholder() || source_ == null
          ? _value.source_
          // ignore: cast_nullable_to_non_nullable
          : source_ as WaitlistEntryViewSource_Enum,
      pendingOffer: pendingOffer == const $CopyWithPlaceholder()
          ? _value.pendingOffer
          // ignore: cast_nullable_to_non_nullable
          : pendingOffer as WaitlistOfferView?,
      version: version == const $CopyWithPlaceholder() || version == null
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
    );
  }
}

extension $WaitlistEntryViewCopyWith on WaitlistEntryView {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfWaitlistEntryView.copyWith(...)` or `instanceOfWaitlistEntryView.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$WaitlistEntryViewCWProxy get copyWith =>
      _$WaitlistEntryViewCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WaitlistEntryView _$WaitlistEntryViewFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('WaitlistEntryView', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'branchId',
      'status',
      'customer',
      'serviceIds',
      'serviceNames',
      'acceptOtherStaff',
      'dates',
      'timeWindows',
      'joinedUtc',
      'source',
      'pendingOffer',
      'version',
    ],
  );
  final val = WaitlistEntryView(
    id: $checkedConvert('id', (v) => v as String),
    branchId: $checkedConvert('branchId', (v) => v as String),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$WaitlistEntryStatusEnumMap,
        v,
        unknownValue: WaitlistEntryStatus.unknownDefaultOpenApi,
      ),
    ),
    customer: $checkedConvert(
      'customer',
      (v) => CustomerRef.fromJson(v as Map<String, dynamic>),
    ),
    serviceIds: $checkedConvert(
      'serviceIds',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    serviceNames: $checkedConvert(
      'serviceNames',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    preferredStaffId: $checkedConvert('preferredStaffId', (v) => v as String?),
    preferredStaffName: $checkedConvert(
      'preferredStaffName',
      (v) => v as String?,
    ),
    acceptOtherStaff: $checkedConvert('acceptOtherStaff', (v) => v as bool),
    dates: $checkedConvert(
      'dates',
      (v) => (v as List<dynamic>)
          .map((e) => const DateOnlyConverter().fromJson(e as String))
          .toList(),
    ),
    timeWindows: $checkedConvert(
      'timeWindows',
      (v) => (v as List<dynamic>)
          .map(
            (e) => $enumDecode(
              _$WaitlistTimeWindowEnumMap,
              e,
              unknownValue: WaitlistTimeWindow.unknownDefaultOpenApi,
            ),
          )
          .toList(),
    ),
    note: $checkedConvert('note', (v) => v as String?),
    joinedUtc: $checkedConvert('joinedUtc', (v) => DateTime.parse(v as String)),
    source_: $checkedConvert(
      'source',
      (v) => $enumDecode(
        _$WaitlistEntryViewSource_EnumEnumMap,
        v,
        unknownValue: WaitlistEntryViewSource_Enum.unknownDefaultOpenApi,
      ),
    ),
    pendingOffer: $checkedConvert(
      'pendingOffer',
      (v) => v == null
          ? null
          : WaitlistOfferView.fromJson(v as Map<String, dynamic>),
    ),
    version: $checkedConvert('version', (v) => v as String),
  );
  return val;
}, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$WaitlistEntryViewToJson(WaitlistEntryView instance) =>
    <String, dynamic>{
      'id': instance.id,
      'branchId': instance.branchId,
      'status': _$WaitlistEntryStatusEnumMap[instance.status]!,
      'customer': instance.customer.toJson(),
      'serviceIds': instance.serviceIds,
      'serviceNames': instance.serviceNames,
      'preferredStaffId': ?instance.preferredStaffId,
      'preferredStaffName': ?instance.preferredStaffName,
      'acceptOtherStaff': instance.acceptOtherStaff,
      'dates': instance.dates.map(const DateOnlyConverter().toJson).toList(),
      'timeWindows': instance.timeWindows
          .map((e) => _$WaitlistTimeWindowEnumMap[e]!)
          .toList(),
      'note': ?instance.note,
      'joinedUtc': instance.joinedUtc.toIso8601String(),
      'source': _$WaitlistEntryViewSource_EnumEnumMap[instance.source_]!,
      'pendingOffer': instance.pendingOffer?.toJson(),
      'version': instance.version,
    };

const _$WaitlistEntryStatusEnumMap = {
  WaitlistEntryStatus.waiting: 'Waiting',
  WaitlistEntryStatus.converted: 'Converted',
  WaitlistEntryStatus.cancelled: 'Cancelled',
  WaitlistEntryStatus.expired: 'Expired',
  WaitlistEntryStatus.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$WaitlistTimeWindowEnumMap = {
  WaitlistTimeWindow.morning: 'Morning',
  WaitlistTimeWindow.afternoon: 'Afternoon',
  WaitlistTimeWindow.evening: 'Evening',
  WaitlistTimeWindow.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$WaitlistEntryViewSource_EnumEnumMap = {
  WaitlistEntryViewSource_Enum.online: 'Online',
  WaitlistEntryViewSource_Enum.panel: 'Panel',
  WaitlistEntryViewSource_Enum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
