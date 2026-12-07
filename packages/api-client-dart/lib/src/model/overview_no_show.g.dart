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

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OverviewNoShow(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OverviewNoShow(...).copyWith(id: 12, name: "My name")
  /// ```
  OverviewNoShow call({
    String appointmentId,
    DateTime startUtc,
    String customerName,
    String version,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfOverviewNoShow.copyWith(...)` or call `instanceOfOverviewNoShow.copyWith.fieldName(value)` for a single field.
class _$OverviewNoShowCWProxyImpl implements _$OverviewNoShowCWProxy {
  const _$OverviewNoShowCWProxyImpl(this._value);

  final OverviewNoShow _value;

  @override
  OverviewNoShow appointmentId(String appointmentId) =>
      call(appointmentId: appointmentId);

  @override
  OverviewNoShow startUtc(DateTime startUtc) => call(startUtc: startUtc);

  @override
  OverviewNoShow customerName(String customerName) =>
      call(customerName: customerName);

  @override
  OverviewNoShow version(String version) => call(version: version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OverviewNoShow(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OverviewNoShow(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  OverviewNoShow call({
    Object? appointmentId = const $CopyWithPlaceholder(),
    Object? startUtc = const $CopyWithPlaceholder(),
    Object? customerName = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return OverviewNoShow(
      appointmentId:
          appointmentId == const $CopyWithPlaceholder() || appointmentId == null
          ? _value.appointmentId
          // ignore: cast_nullable_to_non_nullable
          : appointmentId as String,
      startUtc: startUtc == const $CopyWithPlaceholder() || startUtc == null
          ? _value.startUtc
          // ignore: cast_nullable_to_non_nullable
          : startUtc as DateTime,
      customerName:
          customerName == const $CopyWithPlaceholder() || customerName == null
          ? _value.customerName
          // ignore: cast_nullable_to_non_nullable
          : customerName as String,
      version: version == const $CopyWithPlaceholder() || version == null
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
    );
  }
}

extension $OverviewNoShowCopyWith on OverviewNoShow {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfOverviewNoShow.copyWith(...)` or `instanceOfOverviewNoShow.copyWith.fieldName(...)`.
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
