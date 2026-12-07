// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'waitlist_offer_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$WaitlistOfferRequestCWProxy {
  WaitlistOfferRequest startUtc(DateTime startUtc);

  WaitlistOfferRequest staffId(String staffId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `WaitlistOfferRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// WaitlistOfferRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  WaitlistOfferRequest call({DateTime startUtc, String staffId});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfWaitlistOfferRequest.copyWith(...)` or call `instanceOfWaitlistOfferRequest.copyWith.fieldName(value)` for a single field.
class _$WaitlistOfferRequestCWProxyImpl
    implements _$WaitlistOfferRequestCWProxy {
  const _$WaitlistOfferRequestCWProxyImpl(this._value);

  final WaitlistOfferRequest _value;

  @override
  WaitlistOfferRequest startUtc(DateTime startUtc) => call(startUtc: startUtc);

  @override
  WaitlistOfferRequest staffId(String staffId) => call(staffId: staffId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `WaitlistOfferRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// WaitlistOfferRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  WaitlistOfferRequest call({
    Object? startUtc = const $CopyWithPlaceholder(),
    Object? staffId = const $CopyWithPlaceholder(),
  }) {
    return WaitlistOfferRequest(
      startUtc: startUtc == const $CopyWithPlaceholder() || startUtc == null
          ? _value.startUtc
          // ignore: cast_nullable_to_non_nullable
          : startUtc as DateTime,
      staffId: staffId == const $CopyWithPlaceholder() || staffId == null
          ? _value.staffId
          // ignore: cast_nullable_to_non_nullable
          : staffId as String,
    );
  }
}

extension $WaitlistOfferRequestCopyWith on WaitlistOfferRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfWaitlistOfferRequest.copyWith(...)` or `instanceOfWaitlistOfferRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$WaitlistOfferRequestCWProxy get copyWith =>
      _$WaitlistOfferRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WaitlistOfferRequest _$WaitlistOfferRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('WaitlistOfferRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['startUtc', 'staffId']);
  final val = WaitlistOfferRequest(
    startUtc: $checkedConvert('startUtc', (v) => DateTime.parse(v as String)),
    staffId: $checkedConvert('staffId', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$WaitlistOfferRequestToJson(
  WaitlistOfferRequest instance,
) => <String, dynamic>{
  'startUtc': instance.startUtc.toIso8601String(),
  'staffId': instance.staffId,
};
