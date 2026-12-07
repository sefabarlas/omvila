// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_logout_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeLogoutRequestCWProxy {
  MeLogoutRequest refreshToken(String? refreshToken);

  MeLogoutRequest pushToken(String? pushToken);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeLogoutRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeLogoutRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  MeLogoutRequest call({String? refreshToken, String? pushToken});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMeLogoutRequest.copyWith(...)` or call `instanceOfMeLogoutRequest.copyWith.fieldName(value)` for a single field.
class _$MeLogoutRequestCWProxyImpl implements _$MeLogoutRequestCWProxy {
  const _$MeLogoutRequestCWProxyImpl(this._value);

  final MeLogoutRequest _value;

  @override
  MeLogoutRequest refreshToken(String? refreshToken) =>
      call(refreshToken: refreshToken);

  @override
  MeLogoutRequest pushToken(String? pushToken) => call(pushToken: pushToken);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeLogoutRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeLogoutRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MeLogoutRequest call({
    Object? refreshToken = const $CopyWithPlaceholder(),
    Object? pushToken = const $CopyWithPlaceholder(),
  }) {
    return MeLogoutRequest(
      refreshToken: refreshToken == const $CopyWithPlaceholder()
          ? _value.refreshToken
          // ignore: cast_nullable_to_non_nullable
          : refreshToken as String?,
      pushToken: pushToken == const $CopyWithPlaceholder()
          ? _value.pushToken
          // ignore: cast_nullable_to_non_nullable
          : pushToken as String?,
    );
  }
}

extension $MeLogoutRequestCopyWith on MeLogoutRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMeLogoutRequest.copyWith(...)` or `instanceOfMeLogoutRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeLogoutRequestCWProxy get copyWith => _$MeLogoutRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeLogoutRequest _$MeLogoutRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MeLogoutRequest', json, ($checkedConvert) {
      final val = MeLogoutRequest(
        refreshToken: $checkedConvert('refreshToken', (v) => v as String?),
        pushToken: $checkedConvert('pushToken', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$MeLogoutRequestToJson(MeLogoutRequest instance) =>
    <String, dynamic>{
      'refreshToken': ?instance.refreshToken,
      'pushToken': ?instance.pushToken,
    };
