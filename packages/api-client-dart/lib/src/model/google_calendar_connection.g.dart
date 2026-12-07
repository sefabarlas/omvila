// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'google_calendar_connection.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GoogleCalendarConnectionCWProxy {
  GoogleCalendarConnection status(GoogleCalendarConnectionStatusEnum status);

  GoogleCalendarConnection accountEmailMasked(String? accountEmailMasked);

  GoogleCalendarConnection accountEmail(String? accountEmail);

  GoogleCalendarConnection connectedUtc(DateTime? connectedUtc);

  GoogleCalendarConnection lastSyncedUtc(DateTime? lastSyncedUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `GoogleCalendarConnection(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// GoogleCalendarConnection(...).copyWith(id: 12, name: "My name")
  /// ```
  GoogleCalendarConnection call({
    GoogleCalendarConnectionStatusEnum status,
    String? accountEmailMasked,
    String? accountEmail,
    DateTime? connectedUtc,
    DateTime? lastSyncedUtc,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfGoogleCalendarConnection.copyWith(...)` or call `instanceOfGoogleCalendarConnection.copyWith.fieldName(value)` for a single field.
class _$GoogleCalendarConnectionCWProxyImpl
    implements _$GoogleCalendarConnectionCWProxy {
  const _$GoogleCalendarConnectionCWProxyImpl(this._value);

  final GoogleCalendarConnection _value;

  @override
  GoogleCalendarConnection status(GoogleCalendarConnectionStatusEnum status) =>
      call(status: status);

  @override
  GoogleCalendarConnection accountEmailMasked(String? accountEmailMasked) =>
      call(accountEmailMasked: accountEmailMasked);

  @override
  GoogleCalendarConnection accountEmail(String? accountEmail) =>
      call(accountEmail: accountEmail);

  @override
  GoogleCalendarConnection connectedUtc(DateTime? connectedUtc) =>
      call(connectedUtc: connectedUtc);

  @override
  GoogleCalendarConnection lastSyncedUtc(DateTime? lastSyncedUtc) =>
      call(lastSyncedUtc: lastSyncedUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `GoogleCalendarConnection(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// GoogleCalendarConnection(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  GoogleCalendarConnection call({
    Object? status = const $CopyWithPlaceholder(),
    Object? accountEmailMasked = const $CopyWithPlaceholder(),
    Object? accountEmail = const $CopyWithPlaceholder(),
    Object? connectedUtc = const $CopyWithPlaceholder(),
    Object? lastSyncedUtc = const $CopyWithPlaceholder(),
  }) {
    return GoogleCalendarConnection(
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as GoogleCalendarConnectionStatusEnum,
      accountEmailMasked: accountEmailMasked == const $CopyWithPlaceholder()
          ? _value.accountEmailMasked
          // ignore: cast_nullable_to_non_nullable
          : accountEmailMasked as String?,
      accountEmail: accountEmail == const $CopyWithPlaceholder()
          ? _value.accountEmail
          // ignore: cast_nullable_to_non_nullable
          : accountEmail as String?,
      connectedUtc: connectedUtc == const $CopyWithPlaceholder()
          ? _value.connectedUtc
          // ignore: cast_nullable_to_non_nullable
          : connectedUtc as DateTime?,
      lastSyncedUtc: lastSyncedUtc == const $CopyWithPlaceholder()
          ? _value.lastSyncedUtc
          // ignore: cast_nullable_to_non_nullable
          : lastSyncedUtc as DateTime?,
    );
  }
}

extension $GoogleCalendarConnectionCopyWith on GoogleCalendarConnection {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfGoogleCalendarConnection.copyWith(...)` or `instanceOfGoogleCalendarConnection.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GoogleCalendarConnectionCWProxy get copyWith =>
      _$GoogleCalendarConnectionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GoogleCalendarConnection _$GoogleCalendarConnectionFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('GoogleCalendarConnection', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['status']);
  final val = GoogleCalendarConnection(
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$GoogleCalendarConnectionStatusEnumEnumMap,
        v,
        unknownValue: GoogleCalendarConnectionStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    accountEmailMasked: $checkedConvert(
      'accountEmailMasked',
      (v) => v as String?,
    ),
    accountEmail: $checkedConvert('accountEmail', (v) => v as String?),
    connectedUtc: $checkedConvert(
      'connectedUtc',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    lastSyncedUtc: $checkedConvert(
      'lastSyncedUtc',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$GoogleCalendarConnectionToJson(
  GoogleCalendarConnection instance,
) => <String, dynamic>{
  'status': _$GoogleCalendarConnectionStatusEnumEnumMap[instance.status]!,
  'accountEmailMasked': ?instance.accountEmailMasked,
  'accountEmail': ?instance.accountEmail,
  'connectedUtc': ?instance.connectedUtc?.toIso8601String(),
  'lastSyncedUtc': ?instance.lastSyncedUtc?.toIso8601String(),
};

const _$GoogleCalendarConnectionStatusEnumEnumMap = {
  GoogleCalendarConnectionStatusEnum.notConnected: 'NotConnected',
  GoogleCalendarConnectionStatusEnum.active: 'Active',
  GoogleCalendarConnectionStatusEnum.tokenExpired: 'TokenExpired',
  GoogleCalendarConnectionStatusEnum.revoked: 'Revoked',
  GoogleCalendarConnectionStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
