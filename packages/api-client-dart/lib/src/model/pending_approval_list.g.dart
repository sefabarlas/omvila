// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_approval_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PendingApprovalListCWProxy {
  PendingApprovalList generatedUtc(DateTime generatedUtc);

  PendingApprovalList totalCount(int totalCount);

  PendingApprovalList earliestHoldExpiresUtc(DateTime? earliestHoldExpiresUtc);

  PendingApprovalList items(List<PendingApprovalItem> items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PendingApprovalList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PendingApprovalList(...).copyWith(id: 12, name: "My name")
  /// ```
  PendingApprovalList call({
    DateTime generatedUtc,
    int totalCount,
    DateTime? earliestHoldExpiresUtc,
    List<PendingApprovalItem> items,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPendingApprovalList.copyWith(...)` or call `instanceOfPendingApprovalList.copyWith.fieldName(value)` for a single field.
class _$PendingApprovalListCWProxyImpl implements _$PendingApprovalListCWProxy {
  const _$PendingApprovalListCWProxyImpl(this._value);

  final PendingApprovalList _value;

  @override
  PendingApprovalList generatedUtc(DateTime generatedUtc) =>
      call(generatedUtc: generatedUtc);

  @override
  PendingApprovalList totalCount(int totalCount) =>
      call(totalCount: totalCount);

  @override
  PendingApprovalList earliestHoldExpiresUtc(
    DateTime? earliestHoldExpiresUtc,
  ) => call(earliestHoldExpiresUtc: earliestHoldExpiresUtc);

  @override
  PendingApprovalList items(List<PendingApprovalItem> items) =>
      call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PendingApprovalList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PendingApprovalList(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PendingApprovalList call({
    Object? generatedUtc = const $CopyWithPlaceholder(),
    Object? totalCount = const $CopyWithPlaceholder(),
    Object? earliestHoldExpiresUtc = const $CopyWithPlaceholder(),
    Object? items = const $CopyWithPlaceholder(),
  }) {
    return PendingApprovalList(
      generatedUtc:
          generatedUtc == const $CopyWithPlaceholder() || generatedUtc == null
          ? _value.generatedUtc
          // ignore: cast_nullable_to_non_nullable
          : generatedUtc as DateTime,
      totalCount:
          totalCount == const $CopyWithPlaceholder() || totalCount == null
          ? _value.totalCount
          // ignore: cast_nullable_to_non_nullable
          : totalCount as int,
      earliestHoldExpiresUtc:
          earliestHoldExpiresUtc == const $CopyWithPlaceholder()
          ? _value.earliestHoldExpiresUtc
          // ignore: cast_nullable_to_non_nullable
          : earliestHoldExpiresUtc as DateTime?,
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<PendingApprovalItem>,
    );
  }
}

extension $PendingApprovalListCopyWith on PendingApprovalList {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPendingApprovalList.copyWith(...)` or `instanceOfPendingApprovalList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PendingApprovalListCWProxy get copyWith =>
      _$PendingApprovalListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PendingApprovalList _$PendingApprovalListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PendingApprovalList', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'generatedUtc',
          'totalCount',
          'earliestHoldExpiresUtc',
          'items',
        ],
      );
      final val = PendingApprovalList(
        generatedUtc: $checkedConvert(
          'generatedUtc',
          (v) => DateTime.parse(v as String),
        ),
        totalCount: $checkedConvert('totalCount', (v) => (v as num).toInt()),
        earliestHoldExpiresUtc: $checkedConvert(
          'earliestHoldExpiresUtc',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map(
                (e) => PendingApprovalItem.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PendingApprovalListToJson(
  PendingApprovalList instance,
) => <String, dynamic>{
  'generatedUtc': instance.generatedUtc.toIso8601String(),
  'totalCount': instance.totalCount,
  'earliestHoldExpiresUtc': instance.earliestHoldExpiresUtc?.toIso8601String(),
  'items': instance.items.map((e) => e.toJson()).toList(),
};
