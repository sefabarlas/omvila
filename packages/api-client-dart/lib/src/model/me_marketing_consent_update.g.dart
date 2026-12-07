// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_marketing_consent_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeMarketingConsentUpdateCWProxy {
  MeMarketingConsentUpdate brandId(String brandId);

  MeMarketingConsentUpdate granted(bool granted);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeMarketingConsentUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeMarketingConsentUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  MeMarketingConsentUpdate call({String brandId, bool granted});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMeMarketingConsentUpdate.copyWith(...)` or call `instanceOfMeMarketingConsentUpdate.copyWith.fieldName(value)` for a single field.
class _$MeMarketingConsentUpdateCWProxyImpl
    implements _$MeMarketingConsentUpdateCWProxy {
  const _$MeMarketingConsentUpdateCWProxyImpl(this._value);

  final MeMarketingConsentUpdate _value;

  @override
  MeMarketingConsentUpdate brandId(String brandId) => call(brandId: brandId);

  @override
  MeMarketingConsentUpdate granted(bool granted) => call(granted: granted);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeMarketingConsentUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeMarketingConsentUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MeMarketingConsentUpdate call({
    Object? brandId = const $CopyWithPlaceholder(),
    Object? granted = const $CopyWithPlaceholder(),
  }) {
    return MeMarketingConsentUpdate(
      brandId: brandId == const $CopyWithPlaceholder() || brandId == null
          ? _value.brandId
          // ignore: cast_nullable_to_non_nullable
          : brandId as String,
      granted: granted == const $CopyWithPlaceholder() || granted == null
          ? _value.granted
          // ignore: cast_nullable_to_non_nullable
          : granted as bool,
    );
  }
}

extension $MeMarketingConsentUpdateCopyWith on MeMarketingConsentUpdate {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMeMarketingConsentUpdate.copyWith(...)` or `instanceOfMeMarketingConsentUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeMarketingConsentUpdateCWProxy get copyWith =>
      _$MeMarketingConsentUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeMarketingConsentUpdate _$MeMarketingConsentUpdateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MeMarketingConsentUpdate', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['brandId', 'granted']);
  final val = MeMarketingConsentUpdate(
    brandId: $checkedConvert('brandId', (v) => v as String),
    granted: $checkedConvert('granted', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$MeMarketingConsentUpdateToJson(
  MeMarketingConsentUpdate instance,
) => <String, dynamic>{
  'brandId': instance.brandId,
  'granted': instance.granted,
};
