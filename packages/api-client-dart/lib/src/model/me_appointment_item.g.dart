// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_appointment_item.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeAppointmentItemCWProxy {
  MeAppointmentItem serviceId(String serviceId);

  MeAppointmentItem serviceName(String serviceName);

  MeAppointmentItem staffId(String? staffId);

  MeAppointmentItem staffName(String? staffName);

  MeAppointmentItem staffPhotoUrl(String? staffPhotoUrl);

  MeAppointmentItem startUtc(DateTime startUtc);

  MeAppointmentItem endUtc(DateTime endUtc);

  MeAppointmentItem price(Money price);

  MeAppointmentItem paidFromPackage(bool paidFromPackage);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeAppointmentItem(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeAppointmentItem(...).copyWith(id: 12, name: "My name")
  /// ```
  MeAppointmentItem call({
    String serviceId,
    String serviceName,
    String? staffId,
    String? staffName,
    String? staffPhotoUrl,
    DateTime startUtc,
    DateTime endUtc,
    Money price,
    bool paidFromPackage,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMeAppointmentItem.copyWith(...)` or call `instanceOfMeAppointmentItem.copyWith.fieldName(value)` for a single field.
class _$MeAppointmentItemCWProxyImpl implements _$MeAppointmentItemCWProxy {
  const _$MeAppointmentItemCWProxyImpl(this._value);

  final MeAppointmentItem _value;

  @override
  MeAppointmentItem serviceId(String serviceId) => call(serviceId: serviceId);

  @override
  MeAppointmentItem serviceName(String serviceName) =>
      call(serviceName: serviceName);

  @override
  MeAppointmentItem staffId(String? staffId) => call(staffId: staffId);

  @override
  MeAppointmentItem staffName(String? staffName) => call(staffName: staffName);

  @override
  MeAppointmentItem staffPhotoUrl(String? staffPhotoUrl) =>
      call(staffPhotoUrl: staffPhotoUrl);

  @override
  MeAppointmentItem startUtc(DateTime startUtc) => call(startUtc: startUtc);

  @override
  MeAppointmentItem endUtc(DateTime endUtc) => call(endUtc: endUtc);

  @override
  MeAppointmentItem price(Money price) => call(price: price);

  @override
  MeAppointmentItem paidFromPackage(bool paidFromPackage) =>
      call(paidFromPackage: paidFromPackage);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeAppointmentItem(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeAppointmentItem(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MeAppointmentItem call({
    Object? serviceId = const $CopyWithPlaceholder(),
    Object? serviceName = const $CopyWithPlaceholder(),
    Object? staffId = const $CopyWithPlaceholder(),
    Object? staffName = const $CopyWithPlaceholder(),
    Object? staffPhotoUrl = const $CopyWithPlaceholder(),
    Object? startUtc = const $CopyWithPlaceholder(),
    Object? endUtc = const $CopyWithPlaceholder(),
    Object? price = const $CopyWithPlaceholder(),
    Object? paidFromPackage = const $CopyWithPlaceholder(),
  }) {
    return MeAppointmentItem(
      serviceId: serviceId == const $CopyWithPlaceholder() || serviceId == null
          ? _value.serviceId
          // ignore: cast_nullable_to_non_nullable
          : serviceId as String,
      serviceName:
          serviceName == const $CopyWithPlaceholder() || serviceName == null
          ? _value.serviceName
          // ignore: cast_nullable_to_non_nullable
          : serviceName as String,
      staffId: staffId == const $CopyWithPlaceholder()
          ? _value.staffId
          // ignore: cast_nullable_to_non_nullable
          : staffId as String?,
      staffName: staffName == const $CopyWithPlaceholder()
          ? _value.staffName
          // ignore: cast_nullable_to_non_nullable
          : staffName as String?,
      staffPhotoUrl: staffPhotoUrl == const $CopyWithPlaceholder()
          ? _value.staffPhotoUrl
          // ignore: cast_nullable_to_non_nullable
          : staffPhotoUrl as String?,
      startUtc: startUtc == const $CopyWithPlaceholder() || startUtc == null
          ? _value.startUtc
          // ignore: cast_nullable_to_non_nullable
          : startUtc as DateTime,
      endUtc: endUtc == const $CopyWithPlaceholder() || endUtc == null
          ? _value.endUtc
          // ignore: cast_nullable_to_non_nullable
          : endUtc as DateTime,
      price: price == const $CopyWithPlaceholder() || price == null
          ? _value.price
          // ignore: cast_nullable_to_non_nullable
          : price as Money,
      paidFromPackage:
          paidFromPackage == const $CopyWithPlaceholder() ||
              paidFromPackage == null
          ? _value.paidFromPackage
          // ignore: cast_nullable_to_non_nullable
          : paidFromPackage as bool,
    );
  }
}

extension $MeAppointmentItemCopyWith on MeAppointmentItem {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMeAppointmentItem.copyWith(...)` or `instanceOfMeAppointmentItem.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeAppointmentItemCWProxy get copyWith =>
      _$MeAppointmentItemCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeAppointmentItem _$MeAppointmentItemFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MeAppointmentItem', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'serviceId',
          'serviceName',
          'startUtc',
          'endUtc',
          'price',
          'paidFromPackage',
        ],
      );
      final val = MeAppointmentItem(
        serviceId: $checkedConvert('serviceId', (v) => v as String),
        serviceName: $checkedConvert('serviceName', (v) => v as String),
        staffId: $checkedConvert('staffId', (v) => v as String?),
        staffName: $checkedConvert('staffName', (v) => v as String?),
        staffPhotoUrl: $checkedConvert('staffPhotoUrl', (v) => v as String?),
        startUtc: $checkedConvert(
          'startUtc',
          (v) => DateTime.parse(v as String),
        ),
        endUtc: $checkedConvert('endUtc', (v) => DateTime.parse(v as String)),
        price: $checkedConvert(
          'price',
          (v) => Money.fromJson(v as Map<String, dynamic>),
        ),
        paidFromPackage: $checkedConvert('paidFromPackage', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$MeAppointmentItemToJson(MeAppointmentItem instance) =>
    <String, dynamic>{
      'serviceId': instance.serviceId,
      'serviceName': instance.serviceName,
      'staffId': ?instance.staffId,
      'staffName': ?instance.staffName,
      'staffPhotoUrl': ?instance.staffPhotoUrl,
      'startUtc': instance.startUtc.toIso8601String(),
      'endUtc': instance.endUtc.toIso8601String(),
      'price': instance.price.toJson(),
      'paidFromPackage': instance.paidFromPackage,
    };
