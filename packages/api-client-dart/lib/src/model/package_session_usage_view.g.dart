// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'package_session_usage_view.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PackageSessionUsageViewCWProxy {
  PackageSessionUsageView usageId(String usageId);

  PackageSessionUsageView appointmentId(String appointmentId);

  PackageSessionUsageView serviceName(String serviceName);

  PackageSessionUsageView staffName(String? staffName);

  PackageSessionUsageView appointmentStartUtc(DateTime appointmentStartUtc);

  PackageSessionUsageView usedUtc(DateTime usedUtc);

  PackageSessionUsageView isNoShow(bool isNoShow);

  PackageSessionUsageView revertedUtc(DateTime? revertedUtc);

  PackageSessionUsageView revertReason(
    PackageSessionUsageViewRevertReasonEnum? revertReason,
  );

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PackageSessionUsageView(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PackageSessionUsageView(...).copyWith(id: 12, name: "My name")
  /// ````
  PackageSessionUsageView call({
    String usageId,
    String appointmentId,
    String serviceName,
    String? staffName,
    DateTime appointmentStartUtc,
    DateTime usedUtc,
    bool isNoShow,
    DateTime? revertedUtc,
    PackageSessionUsageViewRevertReasonEnum? revertReason,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPackageSessionUsageView.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPackageSessionUsageView.copyWith.fieldName(...)`
class _$PackageSessionUsageViewCWProxyImpl
    implements _$PackageSessionUsageViewCWProxy {
  const _$PackageSessionUsageViewCWProxyImpl(this._value);

  final PackageSessionUsageView _value;

  @override
  PackageSessionUsageView usageId(String usageId) => this(usageId: usageId);

  @override
  PackageSessionUsageView appointmentId(String appointmentId) =>
      this(appointmentId: appointmentId);

  @override
  PackageSessionUsageView serviceName(String serviceName) =>
      this(serviceName: serviceName);

  @override
  PackageSessionUsageView staffName(String? staffName) =>
      this(staffName: staffName);

  @override
  PackageSessionUsageView appointmentStartUtc(DateTime appointmentStartUtc) =>
      this(appointmentStartUtc: appointmentStartUtc);

  @override
  PackageSessionUsageView usedUtc(DateTime usedUtc) => this(usedUtc: usedUtc);

  @override
  PackageSessionUsageView isNoShow(bool isNoShow) => this(isNoShow: isNoShow);

  @override
  PackageSessionUsageView revertedUtc(DateTime? revertedUtc) =>
      this(revertedUtc: revertedUtc);

  @override
  PackageSessionUsageView revertReason(
    PackageSessionUsageViewRevertReasonEnum? revertReason,
  ) => this(revertReason: revertReason);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PackageSessionUsageView(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PackageSessionUsageView(...).copyWith(id: 12, name: "My name")
  /// ````
  PackageSessionUsageView call({
    Object? usageId = const $CopyWithPlaceholder(),
    Object? appointmentId = const $CopyWithPlaceholder(),
    Object? serviceName = const $CopyWithPlaceholder(),
    Object? staffName = const $CopyWithPlaceholder(),
    Object? appointmentStartUtc = const $CopyWithPlaceholder(),
    Object? usedUtc = const $CopyWithPlaceholder(),
    Object? isNoShow = const $CopyWithPlaceholder(),
    Object? revertedUtc = const $CopyWithPlaceholder(),
    Object? revertReason = const $CopyWithPlaceholder(),
  }) {
    return PackageSessionUsageView(
      usageId: usageId == const $CopyWithPlaceholder()
          ? _value.usageId
          // ignore: cast_nullable_to_non_nullable
          : usageId as String,
      appointmentId: appointmentId == const $CopyWithPlaceholder()
          ? _value.appointmentId
          // ignore: cast_nullable_to_non_nullable
          : appointmentId as String,
      serviceName: serviceName == const $CopyWithPlaceholder()
          ? _value.serviceName
          // ignore: cast_nullable_to_non_nullable
          : serviceName as String,
      staffName: staffName == const $CopyWithPlaceholder()
          ? _value.staffName
          // ignore: cast_nullable_to_non_nullable
          : staffName as String?,
      appointmentStartUtc: appointmentStartUtc == const $CopyWithPlaceholder()
          ? _value.appointmentStartUtc
          // ignore: cast_nullable_to_non_nullable
          : appointmentStartUtc as DateTime,
      usedUtc: usedUtc == const $CopyWithPlaceholder()
          ? _value.usedUtc
          // ignore: cast_nullable_to_non_nullable
          : usedUtc as DateTime,
      isNoShow: isNoShow == const $CopyWithPlaceholder()
          ? _value.isNoShow
          // ignore: cast_nullable_to_non_nullable
          : isNoShow as bool,
      revertedUtc: revertedUtc == const $CopyWithPlaceholder()
          ? _value.revertedUtc
          // ignore: cast_nullable_to_non_nullable
          : revertedUtc as DateTime?,
      revertReason: revertReason == const $CopyWithPlaceholder()
          ? _value.revertReason
          // ignore: cast_nullable_to_non_nullable
          : revertReason as PackageSessionUsageViewRevertReasonEnum?,
    );
  }
}

extension $PackageSessionUsageViewCopyWith on PackageSessionUsageView {
  /// Returns a callable class that can be used as follows: `instanceOfPackageSessionUsageView.copyWith(...)` or like so:`instanceOfPackageSessionUsageView.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PackageSessionUsageViewCWProxy get copyWith =>
      _$PackageSessionUsageViewCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PackageSessionUsageView _$PackageSessionUsageViewFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PackageSessionUsageView', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'usageId',
      'appointmentId',
      'serviceName',
      'appointmentStartUtc',
      'usedUtc',
      'isNoShow',
    ],
  );
  final val = PackageSessionUsageView(
    usageId: $checkedConvert('usageId', (v) => v as String),
    appointmentId: $checkedConvert('appointmentId', (v) => v as String),
    serviceName: $checkedConvert('serviceName', (v) => v as String),
    staffName: $checkedConvert('staffName', (v) => v as String?),
    appointmentStartUtc: $checkedConvert(
      'appointmentStartUtc',
      (v) => DateTime.parse(v as String),
    ),
    usedUtc: $checkedConvert('usedUtc', (v) => DateTime.parse(v as String)),
    isNoShow: $checkedConvert('isNoShow', (v) => v as bool),
    revertedUtc: $checkedConvert(
      'revertedUtc',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    revertReason: $checkedConvert(
      'revertReason',
      (v) => $enumDecodeNullable(
        _$PackageSessionUsageViewRevertReasonEnumEnumMap,
        v,
        unknownValue:
            PackageSessionUsageViewRevertReasonEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$PackageSessionUsageViewToJson(
  PackageSessionUsageView instance,
) => <String, dynamic>{
  'usageId': instance.usageId,
  'appointmentId': instance.appointmentId,
  'serviceName': instance.serviceName,
  'staffName': ?instance.staffName,
  'appointmentStartUtc': instance.appointmentStartUtc.toIso8601String(),
  'usedUtc': instance.usedUtc.toIso8601String(),
  'isNoShow': instance.isNoShow,
  'revertedUtc': ?instance.revertedUtc?.toIso8601String(),
  'revertReason':
      ?_$PackageSessionUsageViewRevertReasonEnumEnumMap[instance.revertReason],
};

const _$PackageSessionUsageViewRevertReasonEnumEnumMap = {
  PackageSessionUsageViewRevertReasonEnum.appointmentCancelled:
      'AppointmentCancelled',
  PackageSessionUsageViewRevertReasonEnum.restoredBySalon: 'RestoredBySalon',
  PackageSessionUsageViewRevertReasonEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
