// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'branch_create.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BranchCreateCWProxy {
  BranchCreate name(String name);

  BranchCreate addressLine(String addressLine);

  BranchCreate district(String district);

  BranchCreate city(String city);

  BranchCreate phone(String? phone);

  BranchCreate copyWorkingHoursFromBranchId(
    String? copyWorkingHoursFromBranchId,
  );

  BranchCreate copyServicePricesFromBranchId(
    String? copyServicePricesFromBranchId,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BranchCreate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BranchCreate(...).copyWith(id: 12, name: "My name")
  /// ```
  BranchCreate call({
    String name,
    String addressLine,
    String district,
    String city,
    String? phone,
    String? copyWorkingHoursFromBranchId,
    String? copyServicePricesFromBranchId,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfBranchCreate.copyWith(...)` or call `instanceOfBranchCreate.copyWith.fieldName(value)` for a single field.
class _$BranchCreateCWProxyImpl implements _$BranchCreateCWProxy {
  const _$BranchCreateCWProxyImpl(this._value);

  final BranchCreate _value;

  @override
  BranchCreate name(String name) => call(name: name);

  @override
  BranchCreate addressLine(String addressLine) =>
      call(addressLine: addressLine);

  @override
  BranchCreate district(String district) => call(district: district);

  @override
  BranchCreate city(String city) => call(city: city);

  @override
  BranchCreate phone(String? phone) => call(phone: phone);

  @override
  BranchCreate copyWorkingHoursFromBranchId(
    String? copyWorkingHoursFromBranchId,
  ) => call(copyWorkingHoursFromBranchId: copyWorkingHoursFromBranchId);

  @override
  BranchCreate copyServicePricesFromBranchId(
    String? copyServicePricesFromBranchId,
  ) => call(copyServicePricesFromBranchId: copyServicePricesFromBranchId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BranchCreate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BranchCreate(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  BranchCreate call({
    Object? name = const $CopyWithPlaceholder(),
    Object? addressLine = const $CopyWithPlaceholder(),
    Object? district = const $CopyWithPlaceholder(),
    Object? city = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? copyWorkingHoursFromBranchId = const $CopyWithPlaceholder(),
    Object? copyServicePricesFromBranchId = const $CopyWithPlaceholder(),
  }) {
    return BranchCreate(
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      addressLine:
          addressLine == const $CopyWithPlaceholder() || addressLine == null
          ? _value.addressLine
          // ignore: cast_nullable_to_non_nullable
          : addressLine as String,
      district: district == const $CopyWithPlaceholder() || district == null
          ? _value.district
          // ignore: cast_nullable_to_non_nullable
          : district as String,
      city: city == const $CopyWithPlaceholder() || city == null
          ? _value.city
          // ignore: cast_nullable_to_non_nullable
          : city as String,
      phone: phone == const $CopyWithPlaceholder()
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String?,
      copyWorkingHoursFromBranchId:
          copyWorkingHoursFromBranchId == const $CopyWithPlaceholder()
          ? _value.copyWorkingHoursFromBranchId
          // ignore: cast_nullable_to_non_nullable
          : copyWorkingHoursFromBranchId as String?,
      copyServicePricesFromBranchId:
          copyServicePricesFromBranchId == const $CopyWithPlaceholder()
          ? _value.copyServicePricesFromBranchId
          // ignore: cast_nullable_to_non_nullable
          : copyServicePricesFromBranchId as String?,
    );
  }
}

extension $BranchCreateCopyWith on BranchCreate {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfBranchCreate.copyWith(...)` or `instanceOfBranchCreate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BranchCreateCWProxy get copyWith => _$BranchCreateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BranchCreate _$BranchCreateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BranchCreate', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['name', 'addressLine', 'district', 'city'],
      );
      final val = BranchCreate(
        name: $checkedConvert('name', (v) => v as String),
        addressLine: $checkedConvert('addressLine', (v) => v as String),
        district: $checkedConvert('district', (v) => v as String),
        city: $checkedConvert('city', (v) => v as String),
        phone: $checkedConvert('phone', (v) => v as String?),
        copyWorkingHoursFromBranchId: $checkedConvert(
          'copyWorkingHoursFromBranchId',
          (v) => v as String?,
        ),
        copyServicePricesFromBranchId: $checkedConvert(
          'copyServicePricesFromBranchId',
          (v) => v as String?,
        ),
      );
      return val;
    });

Map<String, dynamic> _$BranchCreateToJson(BranchCreate instance) =>
    <String, dynamic>{
      'name': instance.name,
      'addressLine': instance.addressLine,
      'district': instance.district,
      'city': instance.city,
      'phone': instance.phone,
      'copyWorkingHoursFromBranchId': instance.copyWorkingHoursFromBranchId,
      'copyServicePricesFromBranchId': instance.copyServicePricesFromBranchId,
    };
