// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_merge_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerMergeRequestCWProxy {
  CustomerMergeRequest sourceBrandCustomerId(String sourceBrandCustomerId);

  CustomerMergeRequest mergeNotes(bool? mergeNotes);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerMergeRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerMergeRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  CustomerMergeRequest call({String sourceBrandCustomerId, bool? mergeNotes});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomerMergeRequest.copyWith(...)` or call `instanceOfCustomerMergeRequest.copyWith.fieldName(value)` for a single field.
class _$CustomerMergeRequestCWProxyImpl
    implements _$CustomerMergeRequestCWProxy {
  const _$CustomerMergeRequestCWProxyImpl(this._value);

  final CustomerMergeRequest _value;

  @override
  CustomerMergeRequest sourceBrandCustomerId(String sourceBrandCustomerId) =>
      call(sourceBrandCustomerId: sourceBrandCustomerId);

  @override
  CustomerMergeRequest mergeNotes(bool? mergeNotes) =>
      call(mergeNotes: mergeNotes);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerMergeRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerMergeRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CustomerMergeRequest call({
    Object? sourceBrandCustomerId = const $CopyWithPlaceholder(),
    Object? mergeNotes = const $CopyWithPlaceholder(),
  }) {
    return CustomerMergeRequest(
      sourceBrandCustomerId:
          sourceBrandCustomerId == const $CopyWithPlaceholder() ||
              sourceBrandCustomerId == null
          ? _value.sourceBrandCustomerId
          // ignore: cast_nullable_to_non_nullable
          : sourceBrandCustomerId as String,
      mergeNotes: mergeNotes == const $CopyWithPlaceholder()
          ? _value.mergeNotes
          // ignore: cast_nullable_to_non_nullable
          : mergeNotes as bool?,
    );
  }
}

extension $CustomerMergeRequestCopyWith on CustomerMergeRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomerMergeRequest.copyWith(...)` or `instanceOfCustomerMergeRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerMergeRequestCWProxy get copyWith =>
      _$CustomerMergeRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerMergeRequest _$CustomerMergeRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerMergeRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['sourceBrandCustomerId']);
  final val = CustomerMergeRequest(
    sourceBrandCustomerId: $checkedConvert(
      'sourceBrandCustomerId',
      (v) => v as String,
    ),
    mergeNotes: $checkedConvert('mergeNotes', (v) => v as bool? ?? true),
  );
  return val;
});

Map<String, dynamic> _$CustomerMergeRequestToJson(
  CustomerMergeRequest instance,
) => <String, dynamic>{
  'sourceBrandCustomerId': instance.sourceBrandCustomerId,
  'mergeNotes': ?instance.mergeNotes,
};
