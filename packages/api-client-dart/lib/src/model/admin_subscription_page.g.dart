// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_subscription_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminSubscriptionPageCWProxy {
  AdminSubscriptionPage counts(AdminSubscriptionPageCounts counts);

  AdminSubscriptionPage items(List<AdminSubscriptionListItem> items);

  AdminSubscriptionPage nextCursor(String? nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminSubscriptionPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminSubscriptionPage(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminSubscriptionPage call({
    AdminSubscriptionPageCounts counts,
    List<AdminSubscriptionListItem> items,
    String? nextCursor,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminSubscriptionPage.copyWith(...)` or call `instanceOfAdminSubscriptionPage.copyWith.fieldName(value)` for a single field.
class _$AdminSubscriptionPageCWProxyImpl
    implements _$AdminSubscriptionPageCWProxy {
  const _$AdminSubscriptionPageCWProxyImpl(this._value);

  final AdminSubscriptionPage _value;

  @override
  AdminSubscriptionPage counts(AdminSubscriptionPageCounts counts) =>
      call(counts: counts);

  @override
  AdminSubscriptionPage items(List<AdminSubscriptionListItem> items) =>
      call(items: items);

  @override
  AdminSubscriptionPage nextCursor(String? nextCursor) =>
      call(nextCursor: nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminSubscriptionPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminSubscriptionPage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminSubscriptionPage call({
    Object? counts = const $CopyWithPlaceholder(),
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return AdminSubscriptionPage(
      counts: counts == const $CopyWithPlaceholder() || counts == null
          ? _value.counts
          // ignore: cast_nullable_to_non_nullable
          : counts as AdminSubscriptionPageCounts,
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<AdminSubscriptionListItem>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $AdminSubscriptionPageCopyWith on AdminSubscriptionPage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminSubscriptionPage.copyWith(...)` or `instanceOfAdminSubscriptionPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminSubscriptionPageCWProxy get copyWith =>
      _$AdminSubscriptionPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminSubscriptionPage _$AdminSubscriptionPageFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminSubscriptionPage', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['counts', 'items', 'nextCursor']);
  final val = AdminSubscriptionPage(
    counts: $checkedConvert(
      'counts',
      (v) => AdminSubscriptionPageCounts.fromJson(v as Map<String, dynamic>),
    ),
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map(
            (e) =>
                AdminSubscriptionListItem.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$AdminSubscriptionPageToJson(
  AdminSubscriptionPage instance,
) => <String, dynamic>{
  'counts': instance.counts.toJson(),
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': instance.nextCursor,
};
