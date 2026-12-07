// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'branch_ref.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BranchRefCWProxy {
  BranchRef id(String id);

  BranchRef name(String name);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BranchRef(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BranchRef(...).copyWith(id: 12, name: "My name")
  /// ```
  BranchRef call({String id, String name});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfBranchRef.copyWith(...)` or call `instanceOfBranchRef.copyWith.fieldName(value)` for a single field.
class _$BranchRefCWProxyImpl implements _$BranchRefCWProxy {
  const _$BranchRefCWProxyImpl(this._value);

  final BranchRef _value;

  @override
  BranchRef id(String id) => call(id: id);

  @override
  BranchRef name(String name) => call(name: name);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BranchRef(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BranchRef(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  BranchRef call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
  }) {
    return BranchRef(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
    );
  }
}

extension $BranchRefCopyWith on BranchRef {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfBranchRef.copyWith(...)` or `instanceOfBranchRef.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BranchRefCWProxy get copyWith => _$BranchRefCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BranchRef _$BranchRefFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BranchRef', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'name']);
      final val = BranchRef(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$BranchRefToJson(BranchRef instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
};
