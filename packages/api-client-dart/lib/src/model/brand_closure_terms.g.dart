// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brand_closure_terms.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BrandClosureTermsCWProxy {
  BrandClosureTerms archiveAfterDays(int archiveAfterDays);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BrandClosureTerms(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BrandClosureTerms(...).copyWith(id: 12, name: "My name")
  /// ```
  BrandClosureTerms call({int archiveAfterDays});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfBrandClosureTerms.copyWith(...)` or call `instanceOfBrandClosureTerms.copyWith.fieldName(value)` for a single field.
class _$BrandClosureTermsCWProxyImpl implements _$BrandClosureTermsCWProxy {
  const _$BrandClosureTermsCWProxyImpl(this._value);

  final BrandClosureTerms _value;

  @override
  BrandClosureTerms archiveAfterDays(int archiveAfterDays) =>
      call(archiveAfterDays: archiveAfterDays);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BrandClosureTerms(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BrandClosureTerms(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  BrandClosureTerms call({
    Object? archiveAfterDays = const $CopyWithPlaceholder(),
  }) {
    return BrandClosureTerms(
      archiveAfterDays:
          archiveAfterDays == const $CopyWithPlaceholder() ||
              archiveAfterDays == null
          ? _value.archiveAfterDays
          // ignore: cast_nullable_to_non_nullable
          : archiveAfterDays as int,
    );
  }
}

extension $BrandClosureTermsCopyWith on BrandClosureTerms {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfBrandClosureTerms.copyWith(...)` or `instanceOfBrandClosureTerms.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BrandClosureTermsCWProxy get copyWith =>
      _$BrandClosureTermsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BrandClosureTerms _$BrandClosureTermsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BrandClosureTerms', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['archiveAfterDays']);
      final val = BrandClosureTerms(
        archiveAfterDays: $checkedConvert(
          'archiveAfterDays',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$BrandClosureTermsToJson(BrandClosureTerms instance) =>
    <String, dynamic>{'archiveAfterDays': instance.archiveAfterDays};
