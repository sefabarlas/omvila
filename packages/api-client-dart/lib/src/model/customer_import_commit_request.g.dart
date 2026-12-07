// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_import_commit_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerImportCommitRequestCWProxy {
  CustomerImportCommitRequest sendInfoSms(bool? sendInfoSms);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerImportCommitRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerImportCommitRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  CustomerImportCommitRequest call({bool? sendInfoSms});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomerImportCommitRequest.copyWith(...)` or call `instanceOfCustomerImportCommitRequest.copyWith.fieldName(value)` for a single field.
class _$CustomerImportCommitRequestCWProxyImpl
    implements _$CustomerImportCommitRequestCWProxy {
  const _$CustomerImportCommitRequestCWProxyImpl(this._value);

  final CustomerImportCommitRequest _value;

  @override
  CustomerImportCommitRequest sendInfoSms(bool? sendInfoSms) =>
      call(sendInfoSms: sendInfoSms);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerImportCommitRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerImportCommitRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CustomerImportCommitRequest call({
    Object? sendInfoSms = const $CopyWithPlaceholder(),
  }) {
    return CustomerImportCommitRequest(
      sendInfoSms: sendInfoSms == const $CopyWithPlaceholder()
          ? _value.sendInfoSms
          // ignore: cast_nullable_to_non_nullable
          : sendInfoSms as bool?,
    );
  }
}

extension $CustomerImportCommitRequestCopyWith on CustomerImportCommitRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomerImportCommitRequest.copyWith(...)` or `instanceOfCustomerImportCommitRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerImportCommitRequestCWProxy get copyWith =>
      _$CustomerImportCommitRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerImportCommitRequest _$CustomerImportCommitRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerImportCommitRequest', json, ($checkedConvert) {
  final val = CustomerImportCommitRequest(
    sendInfoSms: $checkedConvert('sendInfoSms', (v) => v as bool? ?? false),
  );
  return val;
});

Map<String, dynamic> _$CustomerImportCommitRequestToJson(
  CustomerImportCommitRequest instance,
) => <String, dynamic>{'sendInfoSms': ?instance.sendInfoSms};
