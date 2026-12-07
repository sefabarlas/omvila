// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_branch_ref.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeBranchRefCWProxy {
  MeBranchRef id(String id);

  MeBranchRef name(String name);

  MeBranchRef district(String district);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeBranchRef(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeBranchRef(...).copyWith(id: 12, name: "My name")
  /// ```
  MeBranchRef call({String id, String name, String district});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMeBranchRef.copyWith(...)` or call `instanceOfMeBranchRef.copyWith.fieldName(value)` for a single field.
class _$MeBranchRefCWProxyImpl implements _$MeBranchRefCWProxy {
  const _$MeBranchRefCWProxyImpl(this._value);

  final MeBranchRef _value;

  @override
  MeBranchRef id(String id) => call(id: id);

  @override
  MeBranchRef name(String name) => call(name: name);

  @override
  MeBranchRef district(String district) => call(district: district);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeBranchRef(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeBranchRef(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MeBranchRef call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? district = const $CopyWithPlaceholder(),
  }) {
    return MeBranchRef(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      district: district == const $CopyWithPlaceholder() || district == null
          ? _value.district
          // ignore: cast_nullable_to_non_nullable
          : district as String,
    );
  }
}

extension $MeBranchRefCopyWith on MeBranchRef {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMeBranchRef.copyWith(...)` or `instanceOfMeBranchRef.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeBranchRefCWProxy get copyWith => _$MeBranchRefCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeBranchRef _$MeBranchRefFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MeBranchRef', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'name', 'district']);
      final val = MeBranchRef(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        district: $checkedConvert('district', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$MeBranchRefToJson(MeBranchRef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'district': instance.district,
    };
