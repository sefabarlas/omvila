// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_brand_usage_undelivered_messages.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminBrandUsageUndeliveredMessagesCWProxy {
  AdminBrandUsageUndeliveredMessages attemptedCount(int attemptedCount);

  AdminBrandUsageUndeliveredMessages undeliveredCount(int undeliveredCount);

  AdminBrandUsageUndeliveredMessages reasons(
    List<AdminUndeliveredMessageGroup> reasons,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandUsageUndeliveredMessages(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandUsageUndeliveredMessages(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminBrandUsageUndeliveredMessages call({
    int attemptedCount,
    int undeliveredCount,
    List<AdminUndeliveredMessageGroup> reasons,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminBrandUsageUndeliveredMessages.copyWith(...)` or call `instanceOfAdminBrandUsageUndeliveredMessages.copyWith.fieldName(value)` for a single field.
class _$AdminBrandUsageUndeliveredMessagesCWProxyImpl
    implements _$AdminBrandUsageUndeliveredMessagesCWProxy {
  const _$AdminBrandUsageUndeliveredMessagesCWProxyImpl(this._value);

  final AdminBrandUsageUndeliveredMessages _value;

  @override
  AdminBrandUsageUndeliveredMessages attemptedCount(int attemptedCount) =>
      call(attemptedCount: attemptedCount);

  @override
  AdminBrandUsageUndeliveredMessages undeliveredCount(int undeliveredCount) =>
      call(undeliveredCount: undeliveredCount);

  @override
  AdminBrandUsageUndeliveredMessages reasons(
    List<AdminUndeliveredMessageGroup> reasons,
  ) => call(reasons: reasons);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandUsageUndeliveredMessages(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandUsageUndeliveredMessages(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminBrandUsageUndeliveredMessages call({
    Object? attemptedCount = const $CopyWithPlaceholder(),
    Object? undeliveredCount = const $CopyWithPlaceholder(),
    Object? reasons = const $CopyWithPlaceholder(),
  }) {
    return AdminBrandUsageUndeliveredMessages(
      attemptedCount:
          attemptedCount == const $CopyWithPlaceholder() ||
              attemptedCount == null
          ? _value.attemptedCount
          // ignore: cast_nullable_to_non_nullable
          : attemptedCount as int,
      undeliveredCount:
          undeliveredCount == const $CopyWithPlaceholder() ||
              undeliveredCount == null
          ? _value.undeliveredCount
          // ignore: cast_nullable_to_non_nullable
          : undeliveredCount as int,
      reasons: reasons == const $CopyWithPlaceholder() || reasons == null
          ? _value.reasons
          // ignore: cast_nullable_to_non_nullable
          : reasons as List<AdminUndeliveredMessageGroup>,
    );
  }
}

extension $AdminBrandUsageUndeliveredMessagesCopyWith
    on AdminBrandUsageUndeliveredMessages {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminBrandUsageUndeliveredMessages.copyWith(...)` or `instanceOfAdminBrandUsageUndeliveredMessages.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminBrandUsageUndeliveredMessagesCWProxy get copyWith =>
      _$AdminBrandUsageUndeliveredMessagesCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminBrandUsageUndeliveredMessages _$AdminBrandUsageUndeliveredMessagesFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminBrandUsageUndeliveredMessages', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const ['attemptedCount', 'undeliveredCount', 'reasons'],
  );
  final val = AdminBrandUsageUndeliveredMessages(
    attemptedCount: $checkedConvert(
      'attemptedCount',
      (v) => (v as num).toInt(),
    ),
    undeliveredCount: $checkedConvert(
      'undeliveredCount',
      (v) => (v as num).toInt(),
    ),
    reasons: $checkedConvert(
      'reasons',
      (v) => (v as List<dynamic>)
          .map(
            (e) => AdminUndeliveredMessageGroup.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$AdminBrandUsageUndeliveredMessagesToJson(
  AdminBrandUsageUndeliveredMessages instance,
) => <String, dynamic>{
  'attemptedCount': instance.attemptedCount,
  'undeliveredCount': instance.undeliveredCount,
  'reasons': instance.reasons.map((e) => e.toJson()).toList(),
};
