// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_profile_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MyProfileUpdateCWProxy {
  MyProfileUpdate fullName(String? fullName);

  MyProfileUpdate title(String? title);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MyProfileUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MyProfileUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  MyProfileUpdate call({String? fullName, String? title});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMyProfileUpdate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMyProfileUpdate.copyWith.fieldName(...)`
class _$MyProfileUpdateCWProxyImpl implements _$MyProfileUpdateCWProxy {
  const _$MyProfileUpdateCWProxyImpl(this._value);

  final MyProfileUpdate _value;

  @override
  MyProfileUpdate fullName(String? fullName) => this(fullName: fullName);

  @override
  MyProfileUpdate title(String? title) => this(title: title);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MyProfileUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MyProfileUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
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
  /// Returns a callable class that can be used as follows: `instanceOfMyProfileUpdate.copyWith(...)` or like so:`instanceOfMyProfileUpdate.copyWith.fieldName(...)`.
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
