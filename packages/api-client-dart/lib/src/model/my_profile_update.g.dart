// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_profile_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MyProfileUpdateCWProxy {
  MyProfileUpdate fullName(String? fullName);

  MyProfileUpdate title(String? title);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MyProfileUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MyProfileUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  MyProfileUpdate call({String? fullName, String? title});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMyProfileUpdate.copyWith(...)` or call `instanceOfMyProfileUpdate.copyWith.fieldName(value)` for a single field.
class _$MyProfileUpdateCWProxyImpl implements _$MyProfileUpdateCWProxy {
  const _$MyProfileUpdateCWProxyImpl(this._value);

  final MyProfileUpdate _value;

  @override
  MyProfileUpdate fullName(String? fullName) => call(fullName: fullName);

  @override
  MyProfileUpdate title(String? title) => call(title: title);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MyProfileUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MyProfileUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MyProfileUpdate call({
    Object? fullName = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
  }) {
    return MyProfileUpdate(
      fullName: fullName == const $CopyWithPlaceholder()
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String?,
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String?,
    );
  }
}

extension $MyProfileUpdateCopyWith on MyProfileUpdate {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMyProfileUpdate.copyWith(...)` or `instanceOfMyProfileUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MyProfileUpdateCWProxy get copyWith => _$MyProfileUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MyProfileUpdate _$MyProfileUpdateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MyProfileUpdate', json, ($checkedConvert) {
      final val = MyProfileUpdate(
        fullName: $checkedConvert('fullName', (v) => v as String?),
        title: $checkedConvert('title', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$MyProfileUpdateToJson(MyProfileUpdate instance) =>
    <String, dynamic>{'fullName': ?instance.fullName, 'title': instance.title};
