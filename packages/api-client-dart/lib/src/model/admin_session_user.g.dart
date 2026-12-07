// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_session_user.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminSessionUserCWProxy {
  AdminSessionUser id(String id);

  AdminSessionUser fullName(String fullName);

  AdminSessionUser phoneMasked(String phoneMasked);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminSessionUser(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminSessionUser(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminSessionUser call({String id, String fullName, String phoneMasked});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminSessionUser.copyWith(...)` or call `instanceOfAdminSessionUser.copyWith.fieldName(value)` for a single field.
class _$AdminSessionUserCWProxyImpl implements _$AdminSessionUserCWProxy {
  const _$AdminSessionUserCWProxyImpl(this._value);

  final AdminSessionUser _value;

  @override
  AdminSessionUser id(String id) => call(id: id);

  @override
  AdminSessionUser fullName(String fullName) => call(fullName: fullName);

  @override
  AdminSessionUser phoneMasked(String phoneMasked) =>
      call(phoneMasked: phoneMasked);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminSessionUser(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminSessionUser(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminSessionUser call({
    Object? id = const $CopyWithPlaceholder(),
    Object? fullName = const $CopyWithPlaceholder(),
    Object? phoneMasked = const $CopyWithPlaceholder(),
  }) {
    return AdminSessionUser(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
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

extension $AdminSessionUserCopyWith on AdminSessionUser {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminSessionUser.copyWith(...)` or `instanceOfAdminSessionUser.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminSessionUserCWProxy get copyWith => _$AdminSessionUserCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminSessionUser _$AdminSessionUserFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminSessionUser', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'fullName', 'phoneMasked']);
      final val = AdminSessionUser(
        id: $checkedConvert('id', (v) => v as String),
        fullName: $checkedConvert('fullName', (v) => v as String),
        phoneMasked: $checkedConvert('phoneMasked', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$AdminSessionUserToJson(AdminSessionUser instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fullName': instance.fullName,
      'phoneMasked': instance.phoneMasked,
    };
