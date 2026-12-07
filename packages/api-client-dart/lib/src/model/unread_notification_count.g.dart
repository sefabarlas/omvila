// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unread_notification_count.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$UnreadNotificationCountCWProxy {
  UnreadNotificationCount unreadCount(int unreadCount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `UnreadNotificationCount(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// UnreadNotificationCount(...).copyWith(id: 12, name: "My name")
  /// ```
  UnreadNotificationCount call({int unreadCount});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfUnreadNotificationCount.copyWith(...)` or call `instanceOfUnreadNotificationCount.copyWith.fieldName(value)` for a single field.
class _$UnreadNotificationCountCWProxyImpl
    implements _$UnreadNotificationCountCWProxy {
  const _$UnreadNotificationCountCWProxyImpl(this._value);

  final UnreadNotificationCount _value;

  @override
  UnreadNotificationCount unreadCount(int unreadCount) =>
      call(unreadCount: unreadCount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `UnreadNotificationCount(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// UnreadNotificationCount(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  UnreadNotificationCount call({
    Object? unreadCount = const $CopyWithPlaceholder(),
  }) {
    return UnreadNotificationCount(
      unreadCount:
          unreadCount == const $CopyWithPlaceholder() || unreadCount == null
          ? _value.unreadCount
          // ignore: cast_nullable_to_non_nullable
          : unreadCount as int,
    );
  }
}

extension $UnreadNotificationCountCopyWith on UnreadNotificationCount {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfUnreadNotificationCount.copyWith(...)` or `instanceOfUnreadNotificationCount.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$UnreadNotificationCountCWProxy get copyWith =>
      _$UnreadNotificationCountCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UnreadNotificationCount _$UnreadNotificationCountFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('UnreadNotificationCount', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['unreadCount']);
  final val = UnreadNotificationCount(
    unreadCount: $checkedConvert('unreadCount', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$UnreadNotificationCountToJson(
  UnreadNotificationCount instance,
) => <String, dynamic>{'unreadCount': instance.unreadCount};
