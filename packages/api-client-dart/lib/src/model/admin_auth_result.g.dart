// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_auth_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminAuthResultCWProxy {
  AdminAuthResult accessToken(String accessToken);

  AdminAuthResult expiresInSeconds(int expiresInSeconds);

  AdminAuthResult refreshToken(
    @Deprecated('refreshToken has been deprecated') String? refreshToken,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminAuthResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminAuthResult(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminAuthResult call({
    String accessToken,
    int expiresInSeconds,
    @Deprecated('refreshToken has been deprecated') String? refreshToken,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminAuthResult.copyWith(...)` or call `instanceOfAdminAuthResult.copyWith.fieldName(value)` for a single field.
class _$AdminAuthResultCWProxyImpl implements _$AdminAuthResultCWProxy {
  const _$AdminAuthResultCWProxyImpl(this._value);

  final AdminAuthResult _value;

  @override
  AdminAuthResult accessToken(String accessToken) =>
      call(accessToken: accessToken);

  @override
  AdminAuthResult expiresInSeconds(int expiresInSeconds) =>
      call(expiresInSeconds: expiresInSeconds);

  @override
  AdminAuthResult refreshToken(
    @Deprecated('refreshToken has been deprecated') String? refreshToken,
  ) => call(refreshToken: refreshToken);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminAuthResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminAuthResult(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminAuthResult call({
    Object? accessToken = const $CopyWithPlaceholder(),
    Object? expiresInSeconds = const $CopyWithPlaceholder(),
    @Deprecated('refreshToken has been deprecated')
    Object? refreshToken = const $CopyWithPlaceholder(),
  }) {
    return AdminAuthResult(
      accessToken:
          accessToken == const $CopyWithPlaceholder() || accessToken == null
          ? _value.accessToken
          // ignore: cast_nullable_to_non_nullable
          : accessToken as String,
      expiresInSeconds:
          expiresInSeconds == const $CopyWithPlaceholder() ||
              expiresInSeconds == null
          ? _value.expiresInSeconds
          // ignore: cast_nullable_to_non_nullable
          : expiresInSeconds as int,
      refreshToken: refreshToken == const $CopyWithPlaceholder()
          ? _value.refreshToken
          // ignore: cast_nullable_to_non_nullable
          : refreshToken as String?,
    );
  }
}

extension $AdminAuthResultCopyWith on AdminAuthResult {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminAuthResult.copyWith(...)` or `instanceOfAdminAuthResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminAuthResultCWProxy get copyWith => _$AdminAuthResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminAuthResult _$AdminAuthResultFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminAuthResult', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['accessToken', 'expiresInSeconds']);
      final val = AdminAuthResult(
        accessToken: $checkedConvert('accessToken', (v) => v as String),
        expiresInSeconds: $checkedConvert(
          'expiresInSeconds',
          (v) => (v as num).toInt(),
        ),
        refreshToken: $checkedConvert('refreshToken', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$AdminAuthResultToJson(AdminAuthResult instance) =>
    <String, dynamic>{
      'accessToken': instance.accessToken,
      'expiresInSeconds': instance.expiresInSeconds,
      'refreshToken': ?instance.refreshToken,
    };
