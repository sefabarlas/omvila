// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_overview_pending_approvals.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminOverviewPendingApprovalsCWProxy {
  AdminOverviewPendingApprovals total(int total);

  AdminOverviewPendingApprovals paymentNotices(int paymentNotices);

  AdminOverviewPendingApprovals smsSenders(int smsSenders);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminOverviewPendingApprovals(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminOverviewPendingApprovals(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminOverviewPendingApprovals call({
    int total,
    int paymentNotices,
    int smsSenders,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminOverviewPendingApprovals.copyWith(...)` or call `instanceOfAdminOverviewPendingApprovals.copyWith.fieldName(value)` for a single field.
class _$AdminOverviewPendingApprovalsCWProxyImpl
    implements _$AdminOverviewPendingApprovalsCWProxy {
  const _$AdminOverviewPendingApprovalsCWProxyImpl(this._value);

  final AdminOverviewPendingApprovals _value;

  @override
  AdminOverviewPendingApprovals total(int total) => call(total: total);

  @override
  AdminOverviewPendingApprovals paymentNotices(int paymentNotices) =>
      call(paymentNotices: paymentNotices);

  @override
  AdminOverviewPendingApprovals smsSenders(int smsSenders) =>
      call(smsSenders: smsSenders);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminOverviewPendingApprovals(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminOverviewPendingApprovals(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminOverviewPendingApprovals call({
    Object? total = const $CopyWithPlaceholder(),
    Object? paymentNotices = const $CopyWithPlaceholder(),
    Object? smsSenders = const $CopyWithPlaceholder(),
  }) {
    return AdminOverviewPendingApprovals(
      total: total == const $CopyWithPlaceholder() || total == null
          ? _value.total
          // ignore: cast_nullable_to_non_nullable
          : total as int,
      paymentNotices:
          paymentNotices == const $CopyWithPlaceholder() ||
              paymentNotices == null
          ? _value.paymentNotices
          // ignore: cast_nullable_to_non_nullable
          : paymentNotices as int,
      smsSenders:
          smsSenders == const $CopyWithPlaceholder() || smsSenders == null
          ? _value.smsSenders
          // ignore: cast_nullable_to_non_nullable
          : smsSenders as int,
    );
  }
}

extension $AdminOverviewPendingApprovalsCopyWith
    on AdminOverviewPendingApprovals {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminOverviewPendingApprovals.copyWith(...)` or `instanceOfAdminOverviewPendingApprovals.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminOverviewPendingApprovalsCWProxy get copyWith =>
      _$AdminOverviewPendingApprovalsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminOverviewPendingApprovals _$AdminOverviewPendingApprovalsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminOverviewPendingApprovals', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['total', 'paymentNotices', 'smsSenders'],
  );
  final val = AdminOverviewPendingApprovals(
    total: $checkedConvert('total', (v) => (v as num).toInt()),
    paymentNotices: $checkedConvert(
      'paymentNotices',
      (v) => (v as num).toInt(),
    ),
    smsSenders: $checkedConvert('smsSenders', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$AdminOverviewPendingApprovalsToJson(
  AdminOverviewPendingApprovals instance,
) => <String, dynamic>{
  'total': instance.total,
  'paymentNotices': instance.paymentNotices,
  'smsSenders': instance.smsSenders,
};
