// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_deletion_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerDeletionRequestCWProxy {
  CustomerDeletionRequest confirmFullName(String confirmFullName);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerDeletionRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerDeletionRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  CustomerDeletionRequest call({String confirmFullName});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomerDeletionRequest.copyWith(...)` or call `instanceOfCustomerDeletionRequest.copyWith.fieldName(value)` for a single field.
class _$CustomerDeletionRequestCWProxyImpl
    implements _$CustomerDeletionRequestCWProxy {
  const _$CustomerDeletionRequestCWProxyImpl(this._value);

  final CustomerDeletionRequest _value;

  @override
  CustomerDeletionRequest confirmFullName(String confirmFullName) =>
      call(confirmFullName: confirmFullName);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerDeletionRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerDeletionRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CustomerDeletionRequest call({
    Object? confirmFullName = const $CopyWithPlaceholder(),
  }) {
    return CustomerDeletionRequest(
      confirmFullName:
          confirmFullName == const $CopyWithPlaceholder() ||
              confirmFullName == null
          ? _value.confirmFullName
          // ignore: cast_nullable_to_non_nullable
          : confirmFullName as String,
    );
  }
}

extension $CustomerDeletionRequestCopyWith on CustomerDeletionRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomerDeletionRequest.copyWith(...)` or `instanceOfCustomerDeletionRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerDeletionRequestCWProxy get copyWith =>
      _$CustomerDeletionRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerDeletionRequest _$CustomerDeletionRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerDeletionRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['confirmFullName']);
  final val = CustomerDeletionRequest(
    confirmFullName: $checkedConvert('confirmFullName', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$CustomerDeletionRequestToJson(
  CustomerDeletionRequest instance,
) => <String, dynamic>{'confirmFullName': instance.confirmFullName};
