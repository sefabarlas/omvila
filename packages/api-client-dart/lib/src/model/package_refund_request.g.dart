// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'package_refund_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PackageRefundRequestCWProxy {
  PackageRefundRequest amount(Money amount);

  PackageRefundRequest note(String? note);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PackageRefundRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PackageRefundRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  PackageRefundRequest call({Money amount, String? note});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPackageRefundRequest.copyWith(...)` or call `instanceOfPackageRefundRequest.copyWith.fieldName(value)` for a single field.
class _$PackageRefundRequestCWProxyImpl
    implements _$PackageRefundRequestCWProxy {
  const _$PackageRefundRequestCWProxyImpl(this._value);

  final PackageRefundRequest _value;

  @override
  PackageRefundRequest amount(Money amount) => call(amount: amount);

  @override
  PackageRefundRequest note(String? note) => call(note: note);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PackageRefundRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PackageRefundRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PackageRefundRequest call({
    Object? amount = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
  }) {
    return PackageRefundRequest(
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

extension $PackageRefundRequestCopyWith on PackageRefundRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPackageRefundRequest.copyWith(...)` or `instanceOfPackageRefundRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PackageRefundRequestCWProxy get copyWith =>
      _$PackageRefundRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PackageRefundRequest _$PackageRefundRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PackageRefundRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['amount']);
  final val = PackageRefundRequest(
    amount: $checkedConvert(
      'amount',
      (v) => Money.fromJson(v as Map<String, dynamic>),
    ),
    note: $checkedConvert('note', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$PackageRefundRequestToJson(
  PackageRefundRequest instance,
) => <String, dynamic>{
  'amount': instance.amount.toJson(),
  'note': instance.note,
};
