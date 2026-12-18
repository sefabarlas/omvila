// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_brand_closure_rejection.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminBrandClosureRejectionCWProxy {
  AdminBrandClosureRejection message(String message);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandClosureRejection(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandClosureRejection(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminBrandClosureRejection call({String message});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminBrandClosureRejection.copyWith(...)` or call `instanceOfAdminBrandClosureRejection.copyWith.fieldName(value)` for a single field.
class _$AdminBrandClosureRejectionCWProxyImpl
    implements _$AdminBrandClosureRejectionCWProxy {
  const _$AdminBrandClosureRejectionCWProxyImpl(this._value);

  final AdminBrandClosureRejection _value;

  @override
  AdminBrandClosureRejection message(String message) => call(message: message);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandClosureRejection(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandClosureRejection(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminBrandClosureRejection call({
    Object? message = const $CopyWithPlaceholder(),
  }) {
    return AdminBrandClosureRejection(
      message: message == const $CopyWithPlaceholder() || message == null
          ? _value.message
          // ignore: cast_nullable_to_non_nullable
          : message as String,
    );
  }
}

extension $AdminBrandClosureRejectionCopyWith on AdminBrandClosureRejection {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminBrandClosureRejection.copyWith(...)` or `instanceOfAdminBrandClosureRejection.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminBrandClosureRejectionCWProxy get copyWith =>
      _$AdminBrandClosureRejectionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminBrandClosureRejection _$AdminBrandClosureRejectionFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminBrandClosureRejection', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['message']);
  final val = AdminBrandClosureRejection(
    message: $checkedConvert('message', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$AdminBrandClosureRejectionToJson(
  AdminBrandClosureRejection instance,
) => <String, dynamic>{'message': instance.message};
