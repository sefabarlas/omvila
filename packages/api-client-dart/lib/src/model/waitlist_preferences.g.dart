// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'waitlist_preferences.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$WaitlistPreferencesCWProxy {
  WaitlistPreferences serviceIds(List<String> serviceIds);

  WaitlistPreferences preferredStaffId(String? preferredStaffId);

  WaitlistPreferences acceptOtherStaff(bool acceptOtherStaff);

  WaitlistPreferences dates(List<DateTime> dates);

  WaitlistPreferences timeWindows(List<WaitlistTimeWindow> timeWindows);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `WaitlistPreferences(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// WaitlistPreferences(...).copyWith(id: 12, name: "My name")
  /// ```
  WaitlistPreferences call({
    List<String> serviceIds,
    String? preferredStaffId,
    bool acceptOtherStaff,
    List<DateTime> dates,
    List<WaitlistTimeWindow> timeWindows,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfWaitlistPreferences.copyWith(...)` or call `instanceOfWaitlistPreferences.copyWith.fieldName(value)` for a single field.
class _$WaitlistPreferencesCWProxyImpl implements _$WaitlistPreferencesCWProxy {
  const _$WaitlistPreferencesCWProxyImpl(this._value);

  final WaitlistPreferences _value;

  @override
  WaitlistPreferences serviceIds(List<String> serviceIds) =>
      call(serviceIds: serviceIds);

  @override
  WaitlistPreferences preferredStaffId(String? preferredStaffId) =>
      call(preferredStaffId: preferredStaffId);

  @override
  WaitlistPreferences acceptOtherStaff(bool acceptOtherStaff) =>
      call(acceptOtherStaff: acceptOtherStaff);

  @override
  WaitlistPreferences dates(List<DateTime> dates) => call(dates: dates);

  @override
  WaitlistPreferences timeWindows(List<WaitlistTimeWindow> timeWindows) =>
      call(timeWindows: timeWindows);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `WaitlistPreferences(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// WaitlistPreferences(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  WaitlistPreferences call({
    Object? serviceIds = const $CopyWithPlaceholder(),
    Object? preferredStaffId = const $CopyWithPlaceholder(),
    Object? acceptOtherStaff = const $CopyWithPlaceholder(),
    Object? dates = const $CopyWithPlaceholder(),
    Object? timeWindows = const $CopyWithPlaceholder(),
  }) {
    return WaitlistPreferences(
      serviceIds:
          serviceIds == const $CopyWithPlaceholder() || serviceIds == null
          ? _value.serviceIds
          // ignore: cast_nullable_to_non_nullable
          : serviceIds as List<String>,
      preferredStaffId: preferredStaffId == const $CopyWithPlaceholder()
          ? _value.preferredStaffId
          // ignore: cast_nullable_to_non_nullable
          : preferredStaffId as String?,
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
    );
  }
}

extension $WaitlistPreferencesCopyWith on WaitlistPreferences {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfWaitlistPreferences.copyWith(...)` or `instanceOfWaitlistPreferences.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$WaitlistPreferencesCWProxy get copyWith =>
      _$WaitlistPreferencesCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WaitlistPreferences _$WaitlistPreferencesFromJson(Map<String, dynamic> json) =>
    $checkedCreate('WaitlistPreferences', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'serviceIds',
          'acceptOtherStaff',
          'dates',
          'timeWindows',
        ],
      );
      final val = WaitlistPreferences(
        serviceIds: $checkedConvert(
          'serviceIds',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        preferredStaffId: $checkedConvert(
          'preferredStaffId',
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
      );
      return val;
    });

Map<String, dynamic> _$WaitlistPreferencesToJson(
  WaitlistPreferences instance,
) => <String, dynamic>{
  'serviceIds': instance.serviceIds,
  'preferredStaffId': instance.preferredStaffId,
  'acceptOtherStaff': instance.acceptOtherStaff,
  'dates': instance.dates.map(const DateOnlyConverter().toJson).toList(),
  'timeWindows': instance.timeWindows
      .map((e) => _$WaitlistTimeWindowEnumMap[e]!)
      .toList(),
};

const _$WaitlistTimeWindowEnumMap = {
  WaitlistTimeWindow.morning: 'Morning',
  WaitlistTimeWindow.afternoon: 'Afternoon',
  WaitlistTimeWindow.evening: 'Evening',
  WaitlistTimeWindow.unknownDefaultOpenApi: 'unknown_default_open_api',
};
