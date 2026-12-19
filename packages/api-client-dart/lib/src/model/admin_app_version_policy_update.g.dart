// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_app_version_policy_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminAppVersionPolicyUpdateCWProxy {
  AdminAppVersionPolicyUpdate minimumVersion(String minimumVersion);

  AdminAppVersionPolicyUpdate recommendedVersion(String recommendedVersion);

  AdminAppVersionPolicyUpdate storeAvailabilityConfirmed(
    bool storeAvailabilityConfirmed,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminAppVersionPolicyUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminAppVersionPolicyUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminAppVersionPolicyUpdate call({
    String minimumVersion,
    String recommendedVersion,
    bool storeAvailabilityConfirmed,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminAppVersionPolicyUpdate.copyWith(...)` or call `instanceOfAdminAppVersionPolicyUpdate.copyWith.fieldName(value)` for a single field.
class _$AdminAppVersionPolicyUpdateCWProxyImpl
    implements _$AdminAppVersionPolicyUpdateCWProxy {
  const _$AdminAppVersionPolicyUpdateCWProxyImpl(this._value);

  final AdminAppVersionPolicyUpdate _value;

  @override
  AdminAppVersionPolicyUpdate minimumVersion(String minimumVersion) =>
      call(minimumVersion: minimumVersion);

  @override
  AdminAppVersionPolicyUpdate recommendedVersion(String recommendedVersion) =>
      call(recommendedVersion: recommendedVersion);

  @override
  AdminAppVersionPolicyUpdate storeAvailabilityConfirmed(
    bool storeAvailabilityConfirmed,
  ) => call(storeAvailabilityConfirmed: storeAvailabilityConfirmed);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminAppVersionPolicyUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminAppVersionPolicyUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminAppVersionPolicyUpdate call({
    Object? minimumVersion = const $CopyWithPlaceholder(),
    Object? recommendedVersion = const $CopyWithPlaceholder(),
    Object? storeAvailabilityConfirmed = const $CopyWithPlaceholder(),
  }) {
    return AdminAppVersionPolicyUpdate(
      minimumVersion:
          minimumVersion == const $CopyWithPlaceholder() ||
              minimumVersion == null
          ? _value.minimumVersion
          // ignore: cast_nullable_to_non_nullable
          : minimumVersion as String,
      recommendedVersion:
          recommendedVersion == const $CopyWithPlaceholder() ||
              recommendedVersion == null
          ? _value.recommendedVersion
          // ignore: cast_nullable_to_non_nullable
          : recommendedVersion as String,
      storeAvailabilityConfirmed:
          storeAvailabilityConfirmed == const $CopyWithPlaceholder() ||
              storeAvailabilityConfirmed == null
          ? _value.storeAvailabilityConfirmed
          // ignore: cast_nullable_to_non_nullable
          : storeAvailabilityConfirmed as bool,
    );
  }
}

extension $AdminAppVersionPolicyUpdateCopyWith on AdminAppVersionPolicyUpdate {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminAppVersionPolicyUpdate.copyWith(...)` or `instanceOfAdminAppVersionPolicyUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminAppVersionPolicyUpdateCWProxy get copyWith =>
      _$AdminAppVersionPolicyUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminAppVersionPolicyUpdate _$AdminAppVersionPolicyUpdateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminAppVersionPolicyUpdate', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'minimumVersion',
      'recommendedVersion',
      'storeAvailabilityConfirmed',
    ],
  );
  final val = AdminAppVersionPolicyUpdate(
    minimumVersion: $checkedConvert('minimumVersion', (v) => v as String),
    recommendedVersion: $checkedConvert(
      'recommendedVersion',
      (v) => v as String,
    ),
    storeAvailabilityConfirmed: $checkedConvert(
      'storeAvailabilityConfirmed',
      (v) => v as bool,
    ),
  );
  return val;
});

Map<String, dynamic> _$AdminAppVersionPolicyUpdateToJson(
  AdminAppVersionPolicyUpdate instance,
) => <String, dynamic>{
  'minimumVersion': instance.minimumVersion,
  'recommendedVersion': instance.recommendedVersion,
  'storeAvailabilityConfirmed': instance.storeAvailabilityConfirmed,
};
