// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift_voucher_redemption_view.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GiftVoucherRedemptionViewCWProxy {
  GiftVoucherRedemptionView id(String id);

  GiftVoucherRedemptionView appointmentId(String appointmentId);

  GiftVoucherRedemptionView branchId(String branchId);

  GiftVoucherRedemptionView amount(Money amount);

  GiftVoucherRedemptionView redeemedUtc(DateTime redeemedUtc);

  GiftVoucherRedemptionView customer(CustomerRef? customer);

  GiftVoucherRedemptionView serviceNames(List<String> serviceNames);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `GiftVoucherRedemptionView(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// GiftVoucherRedemptionView(...).copyWith(id: 12, name: "My name")
  /// ```
  GiftVoucherRedemptionView call({
    String id,
    String appointmentId,
    String branchId,
    Money amount,
    DateTime redeemedUtc,
    CustomerRef? customer,
    List<String> serviceNames,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfGiftVoucherRedemptionView.copyWith(...)` or call `instanceOfGiftVoucherRedemptionView.copyWith.fieldName(value)` for a single field.
class _$GiftVoucherRedemptionViewCWProxyImpl
    implements _$GiftVoucherRedemptionViewCWProxy {
  const _$GiftVoucherRedemptionViewCWProxyImpl(this._value);

  final GiftVoucherRedemptionView _value;

  @override
  GiftVoucherRedemptionView id(String id) => call(id: id);

  @override
  GiftVoucherRedemptionView appointmentId(String appointmentId) =>
      call(appointmentId: appointmentId);

  @override
  GiftVoucherRedemptionView branchId(String branchId) =>
      call(branchId: branchId);

  @override
  GiftVoucherRedemptionView amount(Money amount) => call(amount: amount);

  @override
  GiftVoucherRedemptionView redeemedUtc(DateTime redeemedUtc) =>
      call(redeemedUtc: redeemedUtc);

  @override
  GiftVoucherRedemptionView customer(CustomerRef? customer) =>
      call(customer: customer);

  @override
  GiftVoucherRedemptionView serviceNames(List<String> serviceNames) =>
      call(serviceNames: serviceNames);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `GiftVoucherRedemptionView(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// GiftVoucherRedemptionView(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  GiftVoucherRedemptionView call({
    Object? id = const $CopyWithPlaceholder(),
    Object? appointmentId = const $CopyWithPlaceholder(),
    Object? branchId = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
    Object? redeemedUtc = const $CopyWithPlaceholder(),
    Object? customer = const $CopyWithPlaceholder(),
    Object? serviceNames = const $CopyWithPlaceholder(),
  }) {
    return GiftVoucherRedemptionView(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      appointmentId:
          appointmentId == const $CopyWithPlaceholder() || appointmentId == null
          ? _value.appointmentId
          // ignore: cast_nullable_to_non_nullable
          : appointmentId as String,
      branchId: branchId == const $CopyWithPlaceholder() || branchId == null
          ? _value.branchId
          // ignore: cast_nullable_to_non_nullable
          : branchId as String,
      amount: amount == const $CopyWithPlaceholder() || amount == null
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as Money,
      redeemedUtc:
          redeemedUtc == const $CopyWithPlaceholder() || redeemedUtc == null
          ? _value.redeemedUtc
          // ignore: cast_nullable_to_non_nullable
          : redeemedUtc as DateTime,
      customer: customer == const $CopyWithPlaceholder()
          ? _value.customer
          // ignore: cast_nullable_to_non_nullable
          : customer as CustomerRef?,
      serviceNames:
          serviceNames == const $CopyWithPlaceholder() || serviceNames == null
          ? _value.serviceNames
          // ignore: cast_nullable_to_non_nullable
          : serviceNames as List<String>,
    );
  }
}

extension $GiftVoucherRedemptionViewCopyWith on GiftVoucherRedemptionView {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfGiftVoucherRedemptionView.copyWith(...)` or `instanceOfGiftVoucherRedemptionView.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GiftVoucherRedemptionViewCWProxy get copyWith =>
      _$GiftVoucherRedemptionViewCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GiftVoucherRedemptionView _$GiftVoucherRedemptionViewFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('GiftVoucherRedemptionView', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'appointmentId',
      'branchId',
      'amount',
      'redeemedUtc',
      'serviceNames',
    ],
  );
  final val = GiftVoucherRedemptionView(
    id: $checkedConvert('id', (v) => v as String),
    appointmentId: $checkedConvert('appointmentId', (v) => v as String),
    branchId: $checkedConvert('branchId', (v) => v as String),
    amount: $checkedConvert(
      'amount',
      (v) => Money.fromJson(v as Map<String, dynamic>),
    ),
    redeemedUtc: $checkedConvert(
      'redeemedUtc',
      (v) => DateTime.parse(v as String),
    ),
    customer: $checkedConvert(
      'customer',
      (v) => v == null ? null : CustomerRef.fromJson(v as Map<String, dynamic>),
    ),
    serviceNames: $checkedConvert(
      'serviceNames',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$GiftVoucherRedemptionViewToJson(
  GiftVoucherRedemptionView instance,
) => <String, dynamic>{
  'id': instance.id,
  'appointmentId': instance.appointmentId,
  'branchId': instance.branchId,
  'amount': instance.amount.toJson(),
  'redeemedUtc': instance.redeemedUtc.toIso8601String(),
  'customer': ?instance.customer?.toJson(),
  'serviceNames': instance.serviceNames,
};
