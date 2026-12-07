// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_auth_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeAuthResultCWProxy {
  MeAuthResult accessToken(String accessToken);

  MeAuthResult expiresInSeconds(int expiresInSeconds);

  MeAuthResult refreshToken(String refreshToken);

  MeAuthResult isNewAccount(bool isNewAccount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeAuthResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeAuthResult(...).copyWith(id: 12, name: "My name")
  /// ```
  MeAuthResult call({
    String accessToken,
    int expiresInSeconds,
    String refreshToken,
    bool isNewAccount,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMeAuthResult.copyWith(...)` or call `instanceOfMeAuthResult.copyWith.fieldName(value)` for a single field.
class _$MeAuthResultCWProxyImpl implements _$MeAuthResultCWProxy {
  const _$MeAuthResultCWProxyImpl(this._value);

  final MeAuthResult _value;

  @override
  MeAuthResult accessToken(String accessToken) =>
      call(accessToken: accessToken);

  @override
  MeAuthResult expiresInSeconds(int expiresInSeconds) =>
      call(expiresInSeconds: expiresInSeconds);

  @override
  MeAuthResult refreshToken(String refreshToken) =>
      call(refreshToken: refreshToken);

  @override
  MeAuthResult isNewAccount(bool isNewAccount) =>
      call(isNewAccount: isNewAccount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeAuthResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeAuthResult(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MeAuthResult call({
    Object? accessToken = const $CopyWithPlaceholder(),
    Object? expiresInSeconds = const $CopyWithPlaceholder(),
    Object? refreshToken = const $CopyWithPlaceholder(),
    Object? isNewAccount = const $CopyWithPlaceholder(),
  }) {
    return MeAuthResult(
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
      refreshToken:
          refreshToken == const $CopyWithPlaceholder() || refreshToken == null
          ? _value.refreshToken
          // ignore: cast_nullable_to_non_nullable
          : refreshToken as String,
      isNewAccount:
          isNewAccount == const $CopyWithPlaceholder() || isNewAccount == null
          ? _value.isNewAccount
          // ignore: cast_nullable_to_non_nullable
          : isNewAccount as bool,
    );
  }
}

extension $MeAuthResultCopyWith on MeAuthResult {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMeAuthResult.copyWith(...)` or `instanceOfMeAuthResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeAuthResultCWProxy get copyWith => _$MeAuthResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeAuthResult _$MeAuthResultFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MeAuthResult', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'accessToken',
          'expiresInSeconds',
          'refreshToken',
          'isNewAccount',
        ],
      );
      final val = MeAuthResult(
        accessToken: $checkedConvert('accessToken', (v) => v as String),
        expiresInSeconds: $checkedConvert(
          'expiresInSeconds',
          (v) => (v as num).toInt(),
        ),
        refreshToken: $checkedConvert('refreshToken', (v) => v as String),
        isNewAccount: $checkedConvert('isNewAccount', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$MeAuthResultToJson(MeAuthResult instance) =>
    <String, dynamic>{
      'accessToken': instance.accessToken,
      'expiresInSeconds': instance.expiresInSeconds,
      'refreshToken': instance.refreshToken,
      'isNewAccount': instance.isNewAccount,
    };
