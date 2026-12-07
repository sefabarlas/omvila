// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'deposit_refund_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DepositRefundRequestCWProxy {
  DepositRefundRequest amount(Money amount);

  DepositRefundRequest note(String? note);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DepositRefundRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DepositRefundRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  DepositRefundRequest call({Money amount, String? note});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfDepositRefundRequest.copyWith(...)` or call `instanceOfDepositRefundRequest.copyWith.fieldName(value)` for a single field.
class _$DepositRefundRequestCWProxyImpl
    implements _$DepositRefundRequestCWProxy {
  const _$DepositRefundRequestCWProxyImpl(this._value);

  final DepositRefundRequest _value;

  @override
  DepositRefundRequest amount(Money amount) => call(amount: amount);

  @override
  DepositRefundRequest note(String? note) => call(note: note);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DepositRefundRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DepositRefundRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  DepositRefundRequest call({
    Object? amount = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
  }) {
    return DepositRefundRequest(
      amount: amount == const $CopyWithPlaceholder() || amount == null
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as Money,
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
    );
  }
}

extension $DepositRefundRequestCopyWith on DepositRefundRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfDepositRefundRequest.copyWith(...)` or `instanceOfDepositRefundRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DepositRefundRequestCWProxy get copyWith =>
      _$DepositRefundRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DepositRefundRequest _$DepositRefundRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DepositRefundRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['amount']);
  final val = DepositRefundRequest(
    amount: $checkedConvert(
      'amount',
      (v) => Money.fromJson(v as Map<String, dynamic>),
    ),
    note: $checkedConvert('note', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$DepositRefundRequestToJson(
  DepositRefundRequest instance,
) => <String, dynamic>{
  'amount': instance.amount.toJson(),
  'note': instance.note,
};
