// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_refresh_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeRefreshRequestCWProxy {
  MeRefreshRequest refreshToken(String refreshToken);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeRefreshRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeRefreshRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  MeRefreshRequest call({String refreshToken});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMeRefreshRequest.copyWith(...)` or call `instanceOfMeRefreshRequest.copyWith.fieldName(value)` for a single field.
class _$MeRefreshRequestCWProxyImpl implements _$MeRefreshRequestCWProxy {
  const _$MeRefreshRequestCWProxyImpl(this._value);

  final MeRefreshRequest _value;

  @override
  MeRefreshRequest refreshToken(String refreshToken) =>
      call(refreshToken: refreshToken);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeRefreshRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeRefreshRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MeRefreshRequest call({Object? refreshToken = const $CopyWithPlaceholder()}) {
    return MeRefreshRequest(
      refreshToken:
          refreshToken == const $CopyWithPlaceholder() || refreshToken == null
          ? _value.refreshToken
          // ignore: cast_nullable_to_non_nullable
          : refreshToken as String,
    );
  }
}

extension $MeRefreshRequestCopyWith on MeRefreshRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMeRefreshRequest.copyWith(...)` or `instanceOfMeRefreshRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeRefreshRequestCWProxy get copyWith => _$MeRefreshRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeRefreshRequest _$MeRefreshRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MeRefreshRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['refreshToken']);
      final val = MeRefreshRequest(
        refreshToken: $checkedConvert('refreshToken', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$MeRefreshRequestToJson(MeRefreshRequest instance) =>
    <String, dynamic>{'refreshToken': instance.refreshToken};
