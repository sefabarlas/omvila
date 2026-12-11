// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift_voucher_cancel_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GiftVoucherCancelRequestCWProxy {
  GiftVoucherCancelRequest reason(String reason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `GiftVoucherCancelRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// GiftVoucherCancelRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  GiftVoucherCancelRequest call({String reason});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfGiftVoucherCancelRequest.copyWith(...)` or call `instanceOfGiftVoucherCancelRequest.copyWith.fieldName(value)` for a single field.
class _$GiftVoucherCancelRequestCWProxyImpl
    implements _$GiftVoucherCancelRequestCWProxy {
  const _$GiftVoucherCancelRequestCWProxyImpl(this._value);

  final GiftVoucherCancelRequest _value;

  @override
  GiftVoucherCancelRequest reason(String reason) => call(reason: reason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `GiftVoucherCancelRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// GiftVoucherCancelRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  GiftVoucherCancelRequest call({
    Object? reason = const $CopyWithPlaceholder(),
  }) {
    return GiftVoucherCancelRequest(
      reason: reason == const $CopyWithPlaceholder() || reason == null
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String,
    );
  }
}

extension $GiftVoucherCancelRequestCopyWith on GiftVoucherCancelRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfGiftVoucherCancelRequest.copyWith(...)` or `instanceOfGiftVoucherCancelRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GiftVoucherCancelRequestCWProxy get copyWith =>
      _$GiftVoucherCancelRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GiftVoucherCancelRequest _$GiftVoucherCancelRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('GiftVoucherCancelRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['reason']);
  final val = GiftVoucherCancelRequest(
    reason: $checkedConvert('reason', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$GiftVoucherCancelRequestToJson(
  GiftVoucherCancelRequest instance,
) => <String, dynamic>{'reason': instance.reason};
