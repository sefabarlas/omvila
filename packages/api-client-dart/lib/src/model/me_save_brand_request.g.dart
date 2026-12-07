// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_save_brand_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeSaveBrandRequestCWProxy {
  MeSaveBrandRequest brandSlug(String brandSlug);

  MeSaveBrandRequest source_(MeSaveBrandRequestSource_Enum source_);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeSaveBrandRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeSaveBrandRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  MeSaveBrandRequest call({
    String brandSlug,
    MeSaveBrandRequestSource_Enum source_,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMeSaveBrandRequest.copyWith(...)` or call `instanceOfMeSaveBrandRequest.copyWith.fieldName(value)` for a single field.
class _$MeSaveBrandRequestCWProxyImpl implements _$MeSaveBrandRequestCWProxy {
  const _$MeSaveBrandRequestCWProxyImpl(this._value);

  final MeSaveBrandRequest _value;

  @override
  MeSaveBrandRequest brandSlug(String brandSlug) => call(brandSlug: brandSlug);

  @override
  MeSaveBrandRequest source_(MeSaveBrandRequestSource_Enum source_) =>
      call(source_: source_);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeSaveBrandRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeSaveBrandRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MeSaveBrandRequest call({
    Object? brandSlug = const $CopyWithPlaceholder(),
    Object? source_ = const $CopyWithPlaceholder(),
  }) {
    return MeSaveBrandRequest(
      brandSlug: brandSlug == const $CopyWithPlaceholder() || brandSlug == null
          ? _value.brandSlug
          // ignore: cast_nullable_to_non_nullable
          : brandSlug as String,
      source_: source_ == const $CopyWithPlaceholder() || source_ == null
          ? _value.source_
          // ignore: cast_nullable_to_non_nullable
          : source_ as MeSaveBrandRequestSource_Enum,
    );
  }
}

extension $MeSaveBrandRequestCopyWith on MeSaveBrandRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMeSaveBrandRequest.copyWith(...)` or `instanceOfMeSaveBrandRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeSaveBrandRequestCWProxy get copyWith =>
      _$MeSaveBrandRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeSaveBrandRequest _$MeSaveBrandRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MeSaveBrandRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['brandSlug', 'source']);
      final val = MeSaveBrandRequest(
        brandSlug: $checkedConvert('brandSlug', (v) => v as String),
        source_: $checkedConvert(
          'source',
          (v) => $enumDecode(
            _$MeSaveBrandRequestSource_EnumEnumMap,
            v,
            unknownValue: MeSaveBrandRequestSource_Enum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    }, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$MeSaveBrandRequestToJson(MeSaveBrandRequest instance) =>
    <String, dynamic>{
      'brandSlug': instance.brandSlug,
      'source': _$MeSaveBrandRequestSource_EnumEnumMap[instance.source_]!,
    };

const _$MeSaveBrandRequestSource_EnumEnumMap = {
  MeSaveBrandRequestSource_Enum.qr: 'Qr',
  MeSaveBrandRequestSource_Enum.link: 'Link',
  MeSaveBrandRequestSource_Enum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
