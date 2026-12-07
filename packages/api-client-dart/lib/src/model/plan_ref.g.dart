// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plan_ref.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PlanRefCWProxy {
  PlanRef code(String code);

  PlanRef name(String name);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PlanRef(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PlanRef(...).copyWith(id: 12, name: "My name")
  /// ```
  PlanRef call({String code, String name});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPlanRef.copyWith(...)` or call `instanceOfPlanRef.copyWith.fieldName(value)` for a single field.
class _$PlanRefCWProxyImpl implements _$PlanRefCWProxy {
  const _$PlanRefCWProxyImpl(this._value);

  final PlanRef _value;

  @override
  PlanRef code(String code) => call(code: code);

  @override
  PlanRef name(String name) => call(name: name);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PlanRef(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PlanRef(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PlanRef call({
    Object? code = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
  }) {
    return PlanRef(
      code: code == const $CopyWithPlaceholder() || code == null
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
    );
  }
}

extension $PlanRefCopyWith on PlanRef {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPlanRef.copyWith(...)` or `instanceOfPlanRef.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PlanRefCWProxy get copyWith => _$PlanRefCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlanRef _$PlanRefFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PlanRef', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['code', 'name']);
      final val = PlanRef(
        code: $checkedConvert('code', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$PlanRefToJson(PlanRef instance) => <String, dynamic>{
  'code': instance.code,
  'name': instance.name,
};
