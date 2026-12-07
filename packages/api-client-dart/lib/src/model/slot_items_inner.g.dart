// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'slot_items_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SlotItemsInnerCWProxy {
  SlotItemsInner serviceId(String serviceId);

  SlotItemsInner staffId(String staffId);

  SlotItemsInner staffName(String? staffName);

  SlotItemsInner startUtc(DateTime startUtc);

  SlotItemsInner endUtc(DateTime endUtc);

  SlotItemsInner price(Money? price);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SlotItemsInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SlotItemsInner(...).copyWith(id: 12, name: "My name")
  /// ```
  SlotItemsInner call({
    String serviceId,
    String staffId,
    String? staffName,
    DateTime startUtc,
    DateTime endUtc,
    Money? price,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfSlotItemsInner.copyWith(...)` or call `instanceOfSlotItemsInner.copyWith.fieldName(value)` for a single field.
class _$SlotItemsInnerCWProxyImpl implements _$SlotItemsInnerCWProxy {
  const _$SlotItemsInnerCWProxyImpl(this._value);

  final SlotItemsInner _value;

  @override
  SlotItemsInner serviceId(String serviceId) => call(serviceId: serviceId);

  @override
  SlotItemsInner staffId(String staffId) => call(staffId: staffId);

  @override
  SlotItemsInner staffName(String? staffName) => call(staffName: staffName);

  @override
  SlotItemsInner startUtc(DateTime startUtc) => call(startUtc: startUtc);

  @override
  SlotItemsInner endUtc(DateTime endUtc) => call(endUtc: endUtc);

  @override
  SlotItemsInner price(Money? price) => call(price: price);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SlotItemsInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SlotItemsInner(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  SlotItemsInner call({
    Object? serviceId = const $CopyWithPlaceholder(),
    Object? staffId = const $CopyWithPlaceholder(),
    Object? staffName = const $CopyWithPlaceholder(),
    Object? startUtc = const $CopyWithPlaceholder(),
    Object? endUtc = const $CopyWithPlaceholder(),
    Object? price = const $CopyWithPlaceholder(),
  }) {
    return SlotItemsInner(
      serviceId: serviceId == const $CopyWithPlaceholder() || serviceId == null
          ? _value.serviceId
          // ignore: cast_nullable_to_non_nullable
          : serviceId as String,
      staffId: staffId == const $CopyWithPlaceholder() || staffId == null
          ? _value.staffId
          // ignore: cast_nullable_to_non_nullable
          : staffId as String,
      staffName: staffName == const $CopyWithPlaceholder()
          ? _value.staffName
          // ignore: cast_nullable_to_non_nullable
          : staffName as String?,
      startUtc: startUtc == const $CopyWithPlaceholder() || startUtc == null
          ? _value.startUtc
          // ignore: cast_nullable_to_non_nullable
          : startUtc as DateTime,
      endUtc: endUtc == const $CopyWithPlaceholder() || endUtc == null
          ? _value.endUtc
          // ignore: cast_nullable_to_non_nullable
          : endUtc as DateTime,
      price: price == const $CopyWithPlaceholder()
          ? _value.price
          // ignore: cast_nullable_to_non_nullable
          : price as Money?,
    );
  }
}

extension $SlotItemsInnerCopyWith on SlotItemsInner {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfSlotItemsInner.copyWith(...)` or `instanceOfSlotItemsInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SlotItemsInnerCWProxy get copyWith => _$SlotItemsInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SlotItemsInner _$SlotItemsInnerFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SlotItemsInner', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['serviceId', 'staffId', 'startUtc', 'endUtc'],
      );
      final val = SlotItemsInner(
        serviceId: $checkedConvert('serviceId', (v) => v as String),
        staffId: $checkedConvert('staffId', (v) => v as String),
        staffName: $checkedConvert('staffName', (v) => v as String?),
        startUtc: $checkedConvert(
          'startUtc',
          (v) => DateTime.parse(v as String),
        ),
        endUtc: $checkedConvert('endUtc', (v) => DateTime.parse(v as String)),
        price: $checkedConvert(
          'price',
          (v) => v == null ? null : Money.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SlotItemsInnerToJson(SlotItemsInner instance) =>
    <String, dynamic>{
      'serviceId': instance.serviceId,
      'staffId': instance.staffId,
      'staffName': ?instance.staffName,
      'startUtc': instance.startUtc.toIso8601String(),
      'endUtc': instance.endUtc.toIso8601String(),
      'price': ?instance.price?.toJson(),
    };
