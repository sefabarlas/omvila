// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_detail_customer.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AppointmentDetailCustomerCWProxy {
  AppointmentDetailCustomer brandCustomerId(String brandCustomerId);

  AppointmentDetailCustomer fullName(String fullName);

  AppointmentDetailCustomer phone(String? phone);

  AppointmentDetailCustomer phoneMasked(String? phoneMasked);

  AppointmentDetailCustomer visitCount(int visitCount);

  AppointmentDetailCustomer lastVisitLabel(String? lastVisitLabel);

  AppointmentDetailCustomer lastVisitOn(DateTime? lastVisitOn);

  AppointmentDetailCustomer isNew(bool? isNew);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AppointmentDetailCustomer(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AppointmentDetailCustomer(...).copyWith(id: 12, name: "My name")
  /// ```
  AppointmentDetailCustomer call({
    String brandCustomerId,
    String fullName,
    String? phone,
    String? phoneMasked,
    int visitCount,
    String? lastVisitLabel,
    DateTime? lastVisitOn,
    bool? isNew,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAppointmentDetailCustomer.copyWith(...)` or call `instanceOfAppointmentDetailCustomer.copyWith.fieldName(value)` for a single field.
class _$AppointmentDetailCustomerCWProxyImpl
    implements _$AppointmentDetailCustomerCWProxy {
  const _$AppointmentDetailCustomerCWProxyImpl(this._value);

  final AppointmentDetailCustomer _value;

  @override
  AppointmentDetailCustomer brandCustomerId(String brandCustomerId) =>
      call(brandCustomerId: brandCustomerId);

  @override
  AppointmentDetailCustomer fullName(String fullName) =>
      call(fullName: fullName);

  @override
  AppointmentDetailCustomer phone(String? phone) => call(phone: phone);

  @override
  AppointmentDetailCustomer phoneMasked(String? phoneMasked) =>
      call(phoneMasked: phoneMasked);

  @override
  AppointmentDetailCustomer visitCount(int visitCount) =>
      call(visitCount: visitCount);

  @override
  AppointmentDetailCustomer lastVisitLabel(String? lastVisitLabel) =>
      call(lastVisitLabel: lastVisitLabel);

  @override
  AppointmentDetailCustomer lastVisitOn(DateTime? lastVisitOn) =>
      call(lastVisitOn: lastVisitOn);

  @override
  AppointmentDetailCustomer isNew(bool? isNew) => call(isNew: isNew);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AppointmentDetailCustomer(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AppointmentDetailCustomer(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AppointmentDetailCustomer call({
    Object? brandCustomerId = const $CopyWithPlaceholder(),
    Object? fullName = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? phoneMasked = const $CopyWithPlaceholder(),
    Object? visitCount = const $CopyWithPlaceholder(),
    Object? lastVisitLabel = const $CopyWithPlaceholder(),
    Object? lastVisitOn = const $CopyWithPlaceholder(),
    Object? isNew = const $CopyWithPlaceholder(),
  }) {
    return AppointmentDetailCustomer(
      brandCustomerId:
          brandCustomerId == const $CopyWithPlaceholder() ||
              brandCustomerId == null
          ? _value.brandCustomerId
          // ignore: cast_nullable_to_non_nullable
          : brandCustomerId as String,
      fullName: fullName == const $CopyWithPlaceholder() || fullName == null
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String,
      phone: phone == const $CopyWithPlaceholder()
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String?,
      phoneMasked: phoneMasked == const $CopyWithPlaceholder()
          ? _value.phoneMasked
          // ignore: cast_nullable_to_non_nullable
          : phoneMasked as String?,
      visitCount:
          visitCount == const $CopyWithPlaceholder() || visitCount == null
          ? _value.visitCount
          // ignore: cast_nullable_to_non_nullable
          : visitCount as int,
      lastVisitLabel: lastVisitLabel == const $CopyWithPlaceholder()
          ? _value.lastVisitLabel
          // ignore: cast_nullable_to_non_nullable
          : lastVisitLabel as String?,
      lastVisitOn: lastVisitOn == const $CopyWithPlaceholder()
          ? _value.lastVisitOn
          // ignore: cast_nullable_to_non_nullable
          : lastVisitOn as DateTime?,
      isNew: isNew == const $CopyWithPlaceholder()
          ? _value.isNew
          // ignore: cast_nullable_to_non_nullable
          : isNew as bool?,
    );
  }
}

extension $AppointmentDetailCustomerCopyWith on AppointmentDetailCustomer {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAppointmentDetailCustomer.copyWith(...)` or `instanceOfAppointmentDetailCustomer.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AppointmentDetailCustomerCWProxy get copyWith =>
      _$AppointmentDetailCustomerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppointmentDetailCustomer _$AppointmentDetailCustomerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AppointmentDetailCustomer', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['brandCustomerId', 'fullName', 'visitCount'],
  );
  final val = AppointmentDetailCustomer(
    brandCustomerId: $checkedConvert('brandCustomerId', (v) => v as String),
    fullName: $checkedConvert('fullName', (v) => v as String),
    phone: $checkedConvert('phone', (v) => v as String?),
    phoneMasked: $checkedConvert('phoneMasked', (v) => v as String?),
    visitCount: $checkedConvert('visitCount', (v) => (v as num).toInt()),
    lastVisitLabel: $checkedConvert('lastVisitLabel', (v) => v as String?),
    lastVisitOn: $checkedConvert(
      'lastVisitOn',
      (v) => _$JsonConverterFromJson<String, DateTime>(
        v,
        const DateOnlyConverter().fromJson,
      ),
    ),
    isNew: $checkedConvert('isNew', (v) => v as bool?),
  );
  return val;
});

Map<String, dynamic> _$AppointmentDetailCustomerToJson(
  AppointmentDetailCustomer instance,
) => <String, dynamic>{
  'brandCustomerId': instance.brandCustomerId,
  'fullName': instance.fullName,
  'phone': ?instance.phone,
  'phoneMasked': ?instance.phoneMasked,
  'visitCount': instance.visitCount,
  'lastVisitLabel': ?instance.lastVisitLabel,
  'lastVisitOn': ?_$JsonConverterToJson<String, DateTime>(
    instance.lastVisitOn,
    const DateOnlyConverter().toJson,
  ),
  'isNew': ?instance.isNew,
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
