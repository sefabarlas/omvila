// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_refresh_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminRefreshRequestCWProxy {
  AdminRefreshRequest refreshToken(String refreshToken);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminRefreshRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminRefreshRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminRefreshRequest call({String refreshToken});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminRefreshRequest.copyWith(...)` or call `instanceOfAdminRefreshRequest.copyWith.fieldName(value)` for a single field.
class _$AdminRefreshRequestCWProxyImpl implements _$AdminRefreshRequestCWProxy {
  const _$AdminRefreshRequestCWProxyImpl(this._value);

  final AdminRefreshRequest _value;

  @override
  AdminRefreshRequest refreshToken(String refreshToken) =>
      call(refreshToken: refreshToken);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminRefreshRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminRefreshRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminRefreshRequest call({
    Object? refreshToken = const $CopyWithPlaceholder(),
  }) {
    return AdminRefreshRequest(
      refreshToken:
          refreshToken == const $CopyWithPlaceholder() || refreshToken == null
          ? _value.refreshToken
          // ignore: cast_nullable_to_non_nullable
          : refreshToken as String,
    );
  }
}

extension $AdminRefreshRequestCopyWith on AdminRefreshRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminRefreshRequest.copyWith(...)` or `instanceOfAdminRefreshRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminRefreshRequestCWProxy get copyWith =>
      _$AdminRefreshRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminRefreshRequest _$AdminRefreshRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminRefreshRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['refreshToken']);
      final val = AdminRefreshRequest(
        refreshToken: $checkedConvert('refreshToken', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$AdminRefreshRequestToJson(
  AdminRefreshRequest instance,
) => <String, dynamic>{'refreshToken': instance.refreshToken};
