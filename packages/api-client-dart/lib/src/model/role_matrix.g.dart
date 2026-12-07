// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'role_matrix.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RoleMatrixCWProxy {
  RoleMatrix rows(List<RoleMatrixRowsInner> rows);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `RoleMatrix(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// RoleMatrix(...).copyWith(id: 12, name: "My name")
  /// ```
  RoleMatrix call({List<RoleMatrixRowsInner> rows});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfRoleMatrix.copyWith(...)` or call `instanceOfRoleMatrix.copyWith.fieldName(value)` for a single field.
class _$RoleMatrixCWProxyImpl implements _$RoleMatrixCWProxy {
  const _$RoleMatrixCWProxyImpl(this._value);

  final RoleMatrix _value;

  @override
  RoleMatrix rows(List<RoleMatrixRowsInner> rows) => call(rows: rows);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `RoleMatrix(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// RoleMatrix(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  RoleMatrix call({Object? rows = const $CopyWithPlaceholder()}) {
    return RoleMatrix(
      rows: rows == const $CopyWithPlaceholder() || rows == null
          ? _value.rows
          // ignore: cast_nullable_to_non_nullable
          : rows as List<RoleMatrixRowsInner>,
    );
  }
}

extension $RoleMatrixCopyWith on RoleMatrix {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfRoleMatrix.copyWith(...)` or `instanceOfRoleMatrix.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RoleMatrixCWProxy get copyWith => _$RoleMatrixCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RoleMatrix _$RoleMatrixFromJson(Map<String, dynamic> json) => $checkedCreate(
  'RoleMatrix',
  json,
  ($checkedConvert) {
    $checkKeys(json, requiredKeys: const ['rows']);
    final val = RoleMatrix(
      rows: $checkedConvert(
        'rows',
        (v) => (v as List<dynamic>)
            .map((e) => RoleMatrixRowsInner.fromJson(e as Map<String, dynamic>))
            .toList(),
      ),
    );
    return val;
  },
);

Map<String, dynamic> _$RoleMatrixToJson(RoleMatrix instance) =>
    <String, dynamic>{'rows': instance.rows.map((e) => e.toJson()).toList()};
