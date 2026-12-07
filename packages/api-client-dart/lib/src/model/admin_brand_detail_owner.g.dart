// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_brand_detail_owner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminBrandDetailOwnerCWProxy {
  AdminBrandDetailOwner fullName(String fullName);

  AdminBrandDetailOwner phoneMasked(String phoneMasked);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandDetailOwner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandDetailOwner(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminBrandDetailOwner call({String fullName, String phoneMasked});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminBrandDetailOwner.copyWith(...)` or call `instanceOfAdminBrandDetailOwner.copyWith.fieldName(value)` for a single field.
class _$AdminBrandDetailOwnerCWProxyImpl
    implements _$AdminBrandDetailOwnerCWProxy {
  const _$AdminBrandDetailOwnerCWProxyImpl(this._value);

  final AdminBrandDetailOwner _value;

  @override
  AdminBrandDetailOwner fullName(String fullName) => call(fullName: fullName);

  @override
  AdminBrandDetailOwner phoneMasked(String phoneMasked) =>
      call(phoneMasked: phoneMasked);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandDetailOwner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandDetailOwner(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminBrandDetailOwner call({
    Object? fullName = const $CopyWithPlaceholder(),
    Object? phoneMasked = const $CopyWithPlaceholder(),
  }) {
    return AdminBrandDetailOwner(
      fullName: fullName == const $CopyWithPlaceholder() || fullName == null
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String,
      phoneMasked:
          phoneMasked == const $CopyWithPlaceholder() || phoneMasked == null
          ? _value.phoneMasked
          // ignore: cast_nullable_to_non_nullable
          : phoneMasked as String,
    );
  }
}

extension $AdminBrandDetailOwnerCopyWith on AdminBrandDetailOwner {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminBrandDetailOwner.copyWith(...)` or `instanceOfAdminBrandDetailOwner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminBrandDetailOwnerCWProxy get copyWith =>
      _$AdminBrandDetailOwnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminBrandDetailOwner _$AdminBrandDetailOwnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminBrandDetailOwner', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['fullName', 'phoneMasked']);
  final val = AdminBrandDetailOwner(
    fullName: $checkedConvert('fullName', (v) => v as String),
    phoneMasked: $checkedConvert('phoneMasked', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$AdminBrandDetailOwnerToJson(
  AdminBrandDetailOwner instance,
) => <String, dynamic>{
  'fullName': instance.fullName,
  'phoneMasked': instance.phoneMasked,
};
