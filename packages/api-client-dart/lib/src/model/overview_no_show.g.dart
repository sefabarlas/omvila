// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'overview_no_show.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OverviewNoShowCWProxy {
  OverviewNoShow appointmentId(String appointmentId);

  OverviewNoShow startUtc(DateTime startUtc);

  OverviewNoShow customerName(String customerName);

  OverviewNoShow version(String version);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `OverviewNoShow(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// OverviewNoShow(...).copyWith(id: 12, name: "My name")
  /// ````
  OverviewNoShow call({
    String appointmentId,
    DateTime startUtc,
    String customerName,
    String version,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfOverviewNoShow.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfOverviewNoShow.copyWith.fieldName(...)`
class _$OverviewNoShowCWProxyImpl implements _$OverviewNoShowCWProxy {
  const _$OverviewNoShowCWProxyImpl(this._value);

  final OverviewNoShow _value;

  @override
  OverviewNoShow appointmentId(String appointmentId) =>
      this(appointmentId: appointmentId);

  @override
  OverviewNoShow startUtc(DateTime startUtc) => this(startUtc: startUtc);

  @override
  OverviewNoShow customerName(String customerName) =>
      this(customerName: customerName);

  @override
  OverviewNoShow version(String version) => this(version: version);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `OverviewNoShow(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// OverviewNoShow(...).copyWith(id: 12, name: "My name")
  /// ````
  OverviewNoShow call({
    Object? appointmentId = const $CopyWithPlaceholder(),
    Object? startUtc = const $CopyWithPlaceholder(),
    Object? customerName = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return OverviewNoShow(
      appointmentId: appointmentId == const $CopyWithPlaceholder()
          ? _value.appointmentId
          // ignore: cast_nullable_to_non_nullable
          : appointmentId as String,
      startUtc: startUtc == const $CopyWithPlaceholder()
          ? _value.startUtc
          // ignore: cast_nullable_to_non_nullable
          : startUtc as DateTime,
      customerName: customerName == const $CopyWithPlaceholder()
          ? _value.customerName
          // ignore: cast_nullable_to_non_nullable
          : customerName as String,
      version: version == const $CopyWithPlaceholder()
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
    );
  }
}

extension $OverviewNoShowCopyWith on OverviewNoShow {
  /// Returns a callable class that can be used as follows: `instanceOfOverviewNoShow.copyWith(...)` or like so:`instanceOfOverviewNoShow.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OverviewNoShowCWProxy get copyWith => _$OverviewNoShowCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OverviewNoShow _$OverviewNoShowFromJson(Map<String, dynamic> json) =>
    $checkedCreate('OverviewNoShow', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'appointmentId',
          'startUtc',
          'customerName',
          'version',
        ],
      );
      final val = OverviewNoShow(
        appointmentId: $checkedConvert('appointmentId', (v) => v as String),
        startUtc: $checkedConvert(
          'startUtc',
          (v) => DateTime.parse(v as String),
        ),
        customerName: $checkedConvert('customerName', (v) => v as String),
        version: $checkedConvert('version', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$OverviewNoShowToJson(OverviewNoShow instance) =>
    <String, dynamic>{
      'appointmentId': instance.appointmentId,
      'startUtc': instance.startUtc.toIso8601String(),
      'customerName': instance.customerName,
      'version': instance.version,
    };
