// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_payment_notice_match.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminPaymentNoticeMatchCWProxy {
  AdminPaymentNoticeMatch bankTransactionId(String bankTransactionId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminPaymentNoticeMatch(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminPaymentNoticeMatch(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminPaymentNoticeMatch call({String bankTransactionId});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminPaymentNoticeMatch.copyWith(...)` or call `instanceOfAdminPaymentNoticeMatch.copyWith.fieldName(value)` for a single field.
class _$AdminPaymentNoticeMatchCWProxyImpl
    implements _$AdminPaymentNoticeMatchCWProxy {
  const _$AdminPaymentNoticeMatchCWProxyImpl(this._value);

  final AdminPaymentNoticeMatch _value;

  @override
  AdminPaymentNoticeMatch bankTransactionId(String bankTransactionId) =>
      call(bankTransactionId: bankTransactionId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminPaymentNoticeMatch(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminPaymentNoticeMatch(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminPaymentNoticeMatch call({
    Object? bankTransactionId = const $CopyWithPlaceholder(),
  }) {
    return AdminPaymentNoticeMatch(
      bankTransactionId:
          bankTransactionId == const $CopyWithPlaceholder() ||
              bankTransactionId == null
          ? _value.bankTransactionId
          // ignore: cast_nullable_to_non_nullable
          : bankTransactionId as String,
    );
  }
}

extension $AdminPaymentNoticeMatchCopyWith on AdminPaymentNoticeMatch {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminPaymentNoticeMatch.copyWith(...)` or `instanceOfAdminPaymentNoticeMatch.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminPaymentNoticeMatchCWProxy get copyWith =>
      _$AdminPaymentNoticeMatchCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminPaymentNoticeMatch _$AdminPaymentNoticeMatchFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminPaymentNoticeMatch', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['bankTransactionId']);
  final val = AdminPaymentNoticeMatch(
    bankTransactionId: $checkedConvert('bankTransactionId', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$AdminPaymentNoticeMatchToJson(
  AdminPaymentNoticeMatch instance,
) => <String, dynamic>{'bankTransactionId': instance.bankTransactionId};
