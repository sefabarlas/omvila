// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'google_calendar_connect_url.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GoogleCalendarConnectUrlCWProxy {
  GoogleCalendarConnectUrl url(String url);

  GoogleCalendarConnectUrl state(String state);

  GoogleCalendarConnectUrl expiresUtc(DateTime expiresUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `GoogleCalendarConnectUrl(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// GoogleCalendarConnectUrl(...).copyWith(id: 12, name: "My name")
  /// ```
  GoogleCalendarConnectUrl call({
    String url,
    String state,
    DateTime expiresUtc,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfGoogleCalendarConnectUrl.copyWith(...)` or call `instanceOfGoogleCalendarConnectUrl.copyWith.fieldName(value)` for a single field.
class _$GoogleCalendarConnectUrlCWProxyImpl
    implements _$GoogleCalendarConnectUrlCWProxy {
  const _$GoogleCalendarConnectUrlCWProxyImpl(this._value);

  final GoogleCalendarConnectUrl _value;

  @override
  GoogleCalendarConnectUrl url(String url) => call(url: url);

  @override
  GoogleCalendarConnectUrl state(String state) => call(state: state);

  @override
  GoogleCalendarConnectUrl expiresUtc(DateTime expiresUtc) =>
      call(expiresUtc: expiresUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `GoogleCalendarConnectUrl(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// GoogleCalendarConnectUrl(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  GoogleCalendarConnectUrl call({
    Object? url = const $CopyWithPlaceholder(),
    Object? state = const $CopyWithPlaceholder(),
    Object? expiresUtc = const $CopyWithPlaceholder(),
  }) {
    return GoogleCalendarConnectUrl(
      url: url == const $CopyWithPlaceholder() || url == null
          ? _value.url
          // ignore: cast_nullable_to_non_nullable
          : url as String,
      state: state == const $CopyWithPlaceholder() || state == null
          ? _value.state
          // ignore: cast_nullable_to_non_nullable
          : state as String,
      expiresUtc:
          expiresUtc == const $CopyWithPlaceholder() || expiresUtc == null
          ? _value.expiresUtc
          // ignore: cast_nullable_to_non_nullable
          : expiresUtc as DateTime,
    );
  }
}

extension $GoogleCalendarConnectUrlCopyWith on GoogleCalendarConnectUrl {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfGoogleCalendarConnectUrl.copyWith(...)` or `instanceOfGoogleCalendarConnectUrl.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GoogleCalendarConnectUrlCWProxy get copyWith =>
      _$GoogleCalendarConnectUrlCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GoogleCalendarConnectUrl _$GoogleCalendarConnectUrlFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('GoogleCalendarConnectUrl', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['url', 'state', 'expiresUtc']);
  final val = GoogleCalendarConnectUrl(
    url: $checkedConvert('url', (v) => v as String),
    state: $checkedConvert('state', (v) => v as String),
    expiresUtc: $checkedConvert(
      'expiresUtc',
      (v) => DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$GoogleCalendarConnectUrlToJson(
  GoogleCalendarConnectUrl instance,
) => <String, dynamic>{
  'url': instance.url,
  'state': instance.state,
  'expiresUtc': instance.expiresUtc.toIso8601String(),
};
