// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_approval_queue.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminApprovalQueueCWProxy {
  AdminApprovalQueue paymentNoticeCount(int paymentNoticeCount);

  AdminApprovalQueue smsSenderCount(int smsSenderCount);

  AdminApprovalQueue brandClosureCount(int brandClosureCount);

  AdminApprovalQueue oldestSubmittedUtc(DateTime? oldestSubmittedUtc);

  AdminApprovalQueue items(List<AdminApprovalQueueItem> items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminApprovalQueue(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminApprovalQueue(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminApprovalQueue call({
    int paymentNoticeCount,
    int smsSenderCount,
    int brandClosureCount,
    DateTime? oldestSubmittedUtc,
    List<AdminApprovalQueueItem> items,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminApprovalQueue.copyWith(...)` or call `instanceOfAdminApprovalQueue.copyWith.fieldName(value)` for a single field.
class _$AdminApprovalQueueCWProxyImpl implements _$AdminApprovalQueueCWProxy {
  const _$AdminApprovalQueueCWProxyImpl(this._value);

  final AdminApprovalQueue _value;

  @override
  AdminApprovalQueue paymentNoticeCount(int paymentNoticeCount) =>
      call(paymentNoticeCount: paymentNoticeCount);

  @override
  AdminApprovalQueue smsSenderCount(int smsSenderCount) =>
      call(smsSenderCount: smsSenderCount);

  @override
  AdminApprovalQueue brandClosureCount(int brandClosureCount) =>
      call(brandClosureCount: brandClosureCount);

  @override
  AdminApprovalQueue oldestSubmittedUtc(DateTime? oldestSubmittedUtc) =>
      call(oldestSubmittedUtc: oldestSubmittedUtc);

  @override
  AdminApprovalQueue items(List<AdminApprovalQueueItem> items) =>
      call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminApprovalQueue(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminApprovalQueue(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminApprovalQueue call({
    Object? paymentNoticeCount = const $CopyWithPlaceholder(),
    Object? smsSenderCount = const $CopyWithPlaceholder(),
    Object? brandClosureCount = const $CopyWithPlaceholder(),
    Object? oldestSubmittedUtc = const $CopyWithPlaceholder(),
    Object? items = const $CopyWithPlaceholder(),
  }) {
    return AdminApprovalQueue(
      paymentNoticeCount:
          paymentNoticeCount == const $CopyWithPlaceholder() ||
              paymentNoticeCount == null
          ? _value.paymentNoticeCount
          // ignore: cast_nullable_to_non_nullable
          : paymentNoticeCount as int,
      smsSenderCount:
          smsSenderCount == const $CopyWithPlaceholder() ||
              smsSenderCount == null
          ? _value.smsSenderCount
          // ignore: cast_nullable_to_non_nullable
          : smsSenderCount as int,
      brandClosureCount:
          brandClosureCount == const $CopyWithPlaceholder() ||
              brandClosureCount == null
          ? _value.brandClosureCount
          // ignore: cast_nullable_to_non_nullable
          : brandClosureCount as int,
      oldestSubmittedUtc: oldestSubmittedUtc == const $CopyWithPlaceholder()
          ? _value.oldestSubmittedUtc
          // ignore: cast_nullable_to_non_nullable
          : oldestSubmittedUtc as DateTime?,
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<AdminApprovalQueueItem>,
    );
  }
}

extension $AdminApprovalQueueCopyWith on AdminApprovalQueue {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminApprovalQueue.copyWith(...)` or `instanceOfAdminApprovalQueue.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminApprovalQueueCWProxy get copyWith =>
      _$AdminApprovalQueueCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminApprovalQueue _$AdminApprovalQueueFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminApprovalQueue', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'paymentNoticeCount',
          'smsSenderCount',
          'brandClosureCount',
          'oldestSubmittedUtc',
          'items',
        ],
      );
      final val = AdminApprovalQueue(
        paymentNoticeCount: $checkedConvert(
          'paymentNoticeCount',
          (v) => (v as num).toInt(),
        ),
        smsSenderCount: $checkedConvert(
          'smsSenderCount',
          (v) => (v as num).toInt(),
        ),
        brandClosureCount: $checkedConvert(
          'brandClosureCount',
          (v) => (v as num).toInt(),
        ),
        oldestSubmittedUtc: $checkedConvert(
          'oldestSubmittedUtc',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map(
                (e) =>
                    AdminApprovalQueueItem.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AdminApprovalQueueToJson(AdminApprovalQueue instance) =>
    <String, dynamic>{
      'paymentNoticeCount': instance.paymentNoticeCount,
      'smsSenderCount': instance.smsSenderCount,
      'brandClosureCount': instance.brandClosureCount,
      'oldestSubmittedUtc': instance.oldestSubmittedUtc?.toIso8601String(),
      'items': instance.items.map((e) => e.toJson()).toList(),
    };
