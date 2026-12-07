// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_waitlist_join.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicWaitlistJoinCWProxy {
  PublicWaitlistJoin preferences(WaitlistPreferences preferences);

  PublicWaitlistJoin fullName(String fullName);

  PublicWaitlistJoin privacyNoticeAcknowledged(bool privacyNoticeAcknowledged);

  PublicWaitlistJoin privacyNoticeVersion(String privacyNoticeVersion);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicWaitlistJoin(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicWaitlistJoin(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicWaitlistJoin call({
    WaitlistPreferences preferences,
    String fullName,
    bool privacyNoticeAcknowledged,
    String privacyNoticeVersion,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicWaitlistJoin.copyWith(...)` or call `instanceOfPublicWaitlistJoin.copyWith.fieldName(value)` for a single field.
class _$PublicWaitlistJoinCWProxyImpl implements _$PublicWaitlistJoinCWProxy {
  const _$PublicWaitlistJoinCWProxyImpl(this._value);

  final PublicWaitlistJoin _value;

  @override
  PublicWaitlistJoin preferences(WaitlistPreferences preferences) =>
      call(preferences: preferences);

  @override
  PublicWaitlistJoin fullName(String fullName) => call(fullName: fullName);

  @override
  PublicWaitlistJoin privacyNoticeAcknowledged(
    bool privacyNoticeAcknowledged,
  ) => call(privacyNoticeAcknowledged: privacyNoticeAcknowledged);

  @override
  PublicWaitlistJoin privacyNoticeVersion(String privacyNoticeVersion) =>
      call(privacyNoticeVersion: privacyNoticeVersion);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicWaitlistJoin(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicWaitlistJoin(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicWaitlistJoin call({
    Object? preferences = const $CopyWithPlaceholder(),
    Object? fullName = const $CopyWithPlaceholder(),
    Object? privacyNoticeAcknowledged = const $CopyWithPlaceholder(),
    Object? privacyNoticeVersion = const $CopyWithPlaceholder(),
  }) {
    return PublicWaitlistJoin(
      preferences:
          preferences == const $CopyWithPlaceholder() || preferences == null
          ? _value.preferences
          // ignore: cast_nullable_to_non_nullable
          : preferences as WaitlistPreferences,
      fullName: fullName == const $CopyWithPlaceholder() || fullName == null
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String,
      privacyNoticeAcknowledged:
          privacyNoticeAcknowledged == const $CopyWithPlaceholder() ||
              privacyNoticeAcknowledged == null
          ? _value.privacyNoticeAcknowledged
          // ignore: cast_nullable_to_non_nullable
          : privacyNoticeAcknowledged as bool,
      privacyNoticeVersion:
          privacyNoticeVersion == const $CopyWithPlaceholder() ||
              privacyNoticeVersion == null
          ? _value.privacyNoticeVersion
          // ignore: cast_nullable_to_non_nullable
          : privacyNoticeVersion as String,
    );
  }
}

extension $PublicWaitlistJoinCopyWith on PublicWaitlistJoin {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicWaitlistJoin.copyWith(...)` or `instanceOfPublicWaitlistJoin.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicWaitlistJoinCWProxy get copyWith =>
      _$PublicWaitlistJoinCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicWaitlistJoin _$PublicWaitlistJoinFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PublicWaitlistJoin', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'preferences',
          'fullName',
          'privacyNoticeAcknowledged',
          'privacyNoticeVersion',
        ],
      );
      final val = PublicWaitlistJoin(
        preferences: $checkedConvert(
          'preferences',
          (v) => WaitlistPreferences.fromJson(v as Map<String, dynamic>),
        ),
        fullName: $checkedConvert('fullName', (v) => v as String),
        privacyNoticeAcknowledged: $checkedConvert(
          'privacyNoticeAcknowledged',
          (v) => v as bool,
        ),
        privacyNoticeVersion: $checkedConvert(
          'privacyNoticeVersion',
          (v) => v as String,
        ),
      );
      return val;
    });

Map<String, dynamic> _$PublicWaitlistJoinToJson(PublicWaitlistJoin instance) =>
    <String, dynamic>{
      'preferences': instance.preferences.toJson(),
      'fullName': instance.fullName,
      'privacyNoticeAcknowledged': instance.privacyNoticeAcknowledged,
      'privacyNoticeVersion': instance.privacyNoticeVersion,
    };
