// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_account_deletion_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageAccountDeletionResultCWProxy {
  ManageAccountDeletionResult deletedUtc(DateTime deletedUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageAccountDeletionResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageAccountDeletionResult(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageAccountDeletionResult call({DateTime deletedUtc});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageAccountDeletionResult.copyWith(...)` or call `instanceOfManageAccountDeletionResult.copyWith.fieldName(value)` for a single field.
class _$ManageAccountDeletionResultCWProxyImpl
    implements _$ManageAccountDeletionResultCWProxy {
  const _$ManageAccountDeletionResultCWProxyImpl(this._value);

  final ManageAccountDeletionResult _value;

  @override
  ManageAccountDeletionResult deletedUtc(DateTime deletedUtc) =>
      call(deletedUtc: deletedUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageAccountDeletionResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageAccountDeletionResult(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageAccountDeletionResult call({
    Object? deletedUtc = const $CopyWithPlaceholder(),
  }) {
    return ManageAccountDeletionResult(
      deletedUtc:
          deletedUtc == const $CopyWithPlaceholder() || deletedUtc == null
          ? _value.deletedUtc
          // ignore: cast_nullable_to_non_nullable
          : deletedUtc as DateTime,
    );
  }
}

extension $ManageAccountDeletionResultCopyWith on ManageAccountDeletionResult {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageAccountDeletionResult.copyWith(...)` or `instanceOfManageAccountDeletionResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageAccountDeletionResultCWProxy get copyWith =>
      _$ManageAccountDeletionResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageAccountDeletionResult _$ManageAccountDeletionResultFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ManageAccountDeletionResult', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['deletedUtc']);
  final val = ManageAccountDeletionResult(
    deletedUtc: $checkedConvert(
      'deletedUtc',
      (v) => DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$ManageAccountDeletionResultToJson(
  ManageAccountDeletionResult instance,
) => <String, dynamic>{'deletedUtc': instance.deletedUtc.toIso8601String()};
