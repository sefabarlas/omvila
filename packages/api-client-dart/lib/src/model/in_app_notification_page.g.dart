// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'in_app_notification_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$InAppNotificationPageCWProxy {
  InAppNotificationPage items(List<InAppNotification> items);

  InAppNotificationPage nextCursor(String? nextCursor);

  InAppNotificationPage unreadCount(int unreadCount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `InAppNotificationPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// InAppNotificationPage(...).copyWith(id: 12, name: "My name")
  /// ```
  InAppNotificationPage call({
    List<InAppNotification> items,
    String? nextCursor,
    int unreadCount,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfInAppNotificationPage.copyWith(...)` or call `instanceOfInAppNotificationPage.copyWith.fieldName(value)` for a single field.
class _$InAppNotificationPageCWProxyImpl
    implements _$InAppNotificationPageCWProxy {
  const _$InAppNotificationPageCWProxyImpl(this._value);

  final InAppNotificationPage _value;

  @override
  InAppNotificationPage items(List<InAppNotification> items) =>
      call(items: items);

  @override
  InAppNotificationPage nextCursor(String? nextCursor) =>
      call(nextCursor: nextCursor);

  @override
  InAppNotificationPage unreadCount(int unreadCount) =>
      call(unreadCount: unreadCount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `InAppNotificationPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// InAppNotificationPage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  InAppNotificationPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
    Object? unreadCount = const $CopyWithPlaceholder(),
  }) {
    return InAppNotificationPage(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<InAppNotification>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
      unreadCount:
          unreadCount == const $CopyWithPlaceholder() || unreadCount == null
          ? _value.unreadCount
          // ignore: cast_nullable_to_non_nullable
          : unreadCount as int,
    );
  }
}

extension $InAppNotificationPageCopyWith on InAppNotificationPage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfInAppNotificationPage.copyWith(...)` or `instanceOfInAppNotificationPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$InAppNotificationPageCWProxy get copyWith =>
      _$InAppNotificationPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InAppNotificationPage _$InAppNotificationPageFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('InAppNotificationPage', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items', 'nextCursor', 'unreadCount']);
  final val = InAppNotificationPage(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map((e) => InAppNotification.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
    unreadCount: $checkedConvert('unreadCount', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$InAppNotificationPageToJson(
  InAppNotificationPage instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': instance.nextCursor,
  'unreadCount': instance.unreadCount,
};
