// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'google_calendar_callback_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GoogleCalendarCallbackRequestCWProxy {
  GoogleCalendarCallbackRequest code(String code);

  GoogleCalendarCallbackRequest state(String state);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `GoogleCalendarCallbackRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// GoogleCalendarCallbackRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  GoogleCalendarCallbackRequest call({String code, String state});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfGoogleCalendarCallbackRequest.copyWith(...)` or call `instanceOfGoogleCalendarCallbackRequest.copyWith.fieldName(value)` for a single field.
class _$GoogleCalendarCallbackRequestCWProxyImpl
    implements _$GoogleCalendarCallbackRequestCWProxy {
  const _$GoogleCalendarCallbackRequestCWProxyImpl(this._value);

  final GoogleCalendarCallbackRequest _value;

  @override
  GoogleCalendarCallbackRequest code(String code) => call(code: code);

  @override
  GoogleCalendarCallbackRequest state(String state) => call(state: state);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `GoogleCalendarCallbackRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// GoogleCalendarCallbackRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  GoogleCalendarCallbackRequest call({
    Object? code = const $CopyWithPlaceholder(),
    Object? state = const $CopyWithPlaceholder(),
  }) {
    return GoogleCalendarCallbackRequest(
      code: code == const $CopyWithPlaceholder() || code == null
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      state: state == const $CopyWithPlaceholder() || state == null
          ? _value.state
          // ignore: cast_nullable_to_non_nullable
          : state as String,
    );
  }
}

extension $GoogleCalendarCallbackRequestCopyWith
    on GoogleCalendarCallbackRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfGoogleCalendarCallbackRequest.copyWith(...)` or `instanceOfGoogleCalendarCallbackRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GoogleCalendarCallbackRequestCWProxy get copyWith =>
      _$GoogleCalendarCallbackRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GoogleCalendarCallbackRequest _$GoogleCalendarCallbackRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('GoogleCalendarCallbackRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['code', 'state']);
  final val = GoogleCalendarCallbackRequest(
    code: $checkedConvert('code', (v) => v as String),
    state: $checkedConvert('state', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$GoogleCalendarCallbackRequestToJson(
  GoogleCalendarCallbackRequest instance,
) => <String, dynamic>{'code': instance.code, 'state': instance.state};
