// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'completion_payment.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CompletionPaymentCWProxy {
  CompletionPayment method(CollectedPaymentMethod method);

  CompletionPayment amount(Money amount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CompletionPayment(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CompletionPayment(...).copyWith(id: 12, name: "My name")
  /// ```
  CompletionPayment call({CollectedPaymentMethod method, Money amount});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCompletionPayment.copyWith(...)` or call `instanceOfCompletionPayment.copyWith.fieldName(value)` for a single field.
class _$CompletionPaymentCWProxyImpl implements _$CompletionPaymentCWProxy {
  const _$CompletionPaymentCWProxyImpl(this._value);

  final CompletionPayment _value;

  @override
  CompletionPayment method(CollectedPaymentMethod method) =>
      call(method: method);

  @override
  CompletionPayment amount(Money amount) => call(amount: amount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CompletionPayment(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CompletionPayment(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CompletionPayment call({
    Object? method = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
  }) {
    return CompletionPayment(
      method: method == const $CopyWithPlaceholder() || method == null
          ? _value.method
          // ignore: cast_nullable_to_non_nullable
          : method as CollectedPaymentMethod,
      amount: amount == const $CopyWithPlaceholder() || amount == null
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as Money,
    );
  }
}

extension $CompletionPaymentCopyWith on CompletionPayment {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCompletionPayment.copyWith(...)` or `instanceOfCompletionPayment.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CompletionPaymentCWProxy get copyWith =>
      _$CompletionPaymentCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CompletionPayment _$CompletionPaymentFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CompletionPayment', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['method', 'amount']);
      final val = CompletionPayment(
        method: $checkedConvert(
          'method',
          (v) => $enumDecode(
            _$CollectedPaymentMethodEnumMap,
            v,
            unknownValue: CollectedPaymentMethod.unknownDefaultOpenApi,
          ),
        ),
        amount: $checkedConvert(
          'amount',
          (v) => Money.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CompletionPaymentToJson(CompletionPayment instance) =>
    <String, dynamic>{
      'method': _$CollectedPaymentMethodEnumMap[instance.method]!,
      'amount': instance.amount.toJson(),
    };

const _$CollectedPaymentMethodEnumMap = {
  CollectedPaymentMethod.cash: 'Cash',
  CollectedPaymentMethod.card: 'Card',
  CollectedPaymentMethod.transfer: 'Transfer',
  CollectedPaymentMethod.unknownDefaultOpenApi: 'unknown_default_open_api',
};
