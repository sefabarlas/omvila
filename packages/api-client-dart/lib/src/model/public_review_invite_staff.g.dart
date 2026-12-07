// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_review_invite_staff.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicReviewInviteStaffCWProxy {
  PublicReviewInviteStaff name(String name);

  PublicReviewInviteStaff photoUrl(String? photoUrl);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicReviewInviteStaff(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicReviewInviteStaff(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicReviewInviteStaff call({String name, String? photoUrl});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicReviewInviteStaff.copyWith(...)` or call `instanceOfPublicReviewInviteStaff.copyWith.fieldName(value)` for a single field.
class _$PublicReviewInviteStaffCWProxyImpl
    implements _$PublicReviewInviteStaffCWProxy {
  const _$PublicReviewInviteStaffCWProxyImpl(this._value);

  final PublicReviewInviteStaff _value;

  @override
  PublicReviewInviteStaff name(String name) => call(name: name);

  @override
  PublicReviewInviteStaff photoUrl(String? photoUrl) =>
      call(photoUrl: photoUrl);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicReviewInviteStaff(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicReviewInviteStaff(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicReviewInviteStaff call({
    Object? name = const $CopyWithPlaceholder(),
    Object? photoUrl = const $CopyWithPlaceholder(),
  }) {
    return PublicReviewInviteStaff(
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      photoUrl: photoUrl == const $CopyWithPlaceholder()
          ? _value.photoUrl
          // ignore: cast_nullable_to_non_nullable
          : photoUrl as String?,
    );
  }
}

extension $PublicReviewInviteStaffCopyWith on PublicReviewInviteStaff {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicReviewInviteStaff.copyWith(...)` or `instanceOfPublicReviewInviteStaff.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicReviewInviteStaffCWProxy get copyWith =>
      _$PublicReviewInviteStaffCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicReviewInviteStaff _$PublicReviewInviteStaffFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PublicReviewInviteStaff', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['name']);
  final val = PublicReviewInviteStaff(
    name: $checkedConvert('name', (v) => v as String),
    photoUrl: $checkedConvert('photoUrl', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$PublicReviewInviteStaffToJson(
  PublicReviewInviteStaff instance,
) => <String, dynamic>{'name': instance.name, 'photoUrl': ?instance.photoUrl};
