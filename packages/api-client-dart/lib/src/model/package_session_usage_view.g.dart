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

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PackageSessionUsageView(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PackageSessionUsageView(...).copyWith(id: 12, name: "My name")
  /// ```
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

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPackageSessionUsageView.copyWith(...)` or call `instanceOfPackageSessionUsageView.copyWith.fieldName(value)` for a single field.
class _$PackageSessionUsageViewCWProxyImpl
    implements _$PackageSessionUsageViewCWProxy {
  const _$PackageSessionUsageViewCWProxyImpl(this._value);

  final PackageSessionUsageView _value;

  @override
  PackageSessionUsageView usageId(String usageId) => call(usageId: usageId);

  @override
  PackageSessionUsageView appointmentId(String appointmentId) =>
      call(appointmentId: appointmentId);

  @override
  PackageSessionUsageView serviceName(String serviceName) =>
      call(serviceName: serviceName);

  @override
  PackageSessionUsageView staffName(String? staffName) =>
      call(staffName: staffName);

  @override
  PackageSessionUsageView appointmentStartUtc(DateTime appointmentStartUtc) =>
      call(appointmentStartUtc: appointmentStartUtc);

  @override
  PackageSessionUsageView usedUtc(DateTime usedUtc) => call(usedUtc: usedUtc);

  @override
  PackageSessionUsageView isNoShow(bool isNoShow) => call(isNoShow: isNoShow);

  @override
  PackageSessionUsageView revertedUtc(DateTime? revertedUtc) =>
      call(revertedUtc: revertedUtc);

  @override
  PackageSessionUsageView revertReason(
    PackageSessionUsageViewRevertReasonEnum? revertReason,
  ) => call(revertReason: revertReason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PackageSessionUsageView(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PackageSessionUsageView(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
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
      usageId: usageId == const $CopyWithPlaceholder() || usageId == null
          ? _value.usageId
          // ignore: cast_nullable_to_non_nullable
          : usageId as String,
      appointmentId:
          appointmentId == const $CopyWithPlaceholder() || appointmentId == null
          ? _value.appointmentId
          // ignore: cast_nullable_to_non_nullable
          : appointmentId as String,
      serviceName:
          serviceName == const $CopyWithPlaceholder() || serviceName == null
          ? _value.serviceName
          // ignore: cast_nullable_to_non_nullable
          : serviceName as String,
      staffName: staffName == const $CopyWithPlaceholder()
          ? _value.staffName
          // ignore: cast_nullable_to_non_nullable
          : staffName as String?,
      appointmentStartUtc:
          appointmentStartUtc == const $CopyWithPlaceholder() ||
              appointmentStartUtc == null
          ? _value.appointmentStartUtc
          // ignore: cast_nullable_to_non_nullable
          : appointmentStartUtc as DateTime,
      usedUtc: usedUtc == const $CopyWithPlaceholder() || usedUtc == null
          ? _value.usedUtc
          // ignore: cast_nullable_to_non_nullable
          : usedUtc as DateTime,
      isNoShow: isNoShow == const $CopyWithPlaceholder() || isNoShow == null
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
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPackageSessionUsageView.copyWith(...)` or `instanceOfPackageSessionUsageView.copyWith.fieldName(...)`.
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
