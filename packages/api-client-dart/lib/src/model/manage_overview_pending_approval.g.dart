// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_overview_pending_approval.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageOverviewPendingApprovalCWProxy {
  ManageOverviewPendingApproval count(int count);

  ManageOverviewPendingApproval earliestHoldExpiresUtc(
    DateTime? earliestHoldExpiresUtc,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageOverviewPendingApproval(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageOverviewPendingApproval(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageOverviewPendingApproval call({
    int count,
    DateTime? earliestHoldExpiresUtc,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageOverviewPendingApproval.copyWith(...)` or call `instanceOfManageOverviewPendingApproval.copyWith.fieldName(value)` for a single field.
class _$ManageOverviewPendingApprovalCWProxyImpl
    implements _$ManageOverviewPendingApprovalCWProxy {
  const _$ManageOverviewPendingApprovalCWProxyImpl(this._value);

  final ManageOverviewPendingApproval _value;

  @override
  ManageOverviewPendingApproval count(int count) => call(count: count);

  @override
  ManageOverviewPendingApproval earliestHoldExpiresUtc(
    DateTime? earliestHoldExpiresUtc,
  ) => call(earliestHoldExpiresUtc: earliestHoldExpiresUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageOverviewPendingApproval(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageOverviewPendingApproval(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageOverviewPendingApproval call({
    Object? count = const $CopyWithPlaceholder(),
    Object? earliestHoldExpiresUtc = const $CopyWithPlaceholder(),
  }) {
    return ManageOverviewPendingApproval(
      count: count == const $CopyWithPlaceholder() || count == null
          ? _value.count
          // ignore: cast_nullable_to_non_nullable
          : count as int,
      earliestHoldExpiresUtc:
          earliestHoldExpiresUtc == const $CopyWithPlaceholder()
          ? _value.earliestHoldExpiresUtc
          // ignore: cast_nullable_to_non_nullable
          : earliestHoldExpiresUtc as DateTime?,
    );
  }
}

extension $ManageOverviewPendingApprovalCopyWith
    on ManageOverviewPendingApproval {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageOverviewPendingApproval.copyWith(...)` or `instanceOfManageOverviewPendingApproval.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageOverviewPendingApprovalCWProxy get copyWith =>
      _$ManageOverviewPendingApprovalCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageOverviewPendingApproval _$ManageOverviewPendingApprovalFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ManageOverviewPendingApproval', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['count', 'earliestHoldExpiresUtc']);
  final val = ManageOverviewPendingApproval(
    count: $checkedConvert('count', (v) => (v as num).toInt()),
    earliestHoldExpiresUtc: $checkedConvert(
      'earliestHoldExpiresUtc',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$ManageOverviewPendingApprovalToJson(
  ManageOverviewPendingApproval instance,
) => <String, dynamic>{
  'count': instance.count,
  'earliestHoldExpiresUtc': instance.earliestHoldExpiresUtc?.toIso8601String(),
};
