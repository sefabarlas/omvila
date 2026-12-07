// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_notification_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeNotificationPageCWProxy {
  MeNotificationPage items(List<MeNotification> items);

  MeNotificationPage nextCursor(String? nextCursor);

  MeNotificationPage unreadCount(int unreadCount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeNotificationPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeNotificationPage(...).copyWith(id: 12, name: "My name")
  /// ```
  MeNotificationPage call({
    List<MeNotification> items,
    String? nextCursor,
    int unreadCount,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMeNotificationPage.copyWith(...)` or call `instanceOfMeNotificationPage.copyWith.fieldName(value)` for a single field.
class _$MeNotificationPageCWProxyImpl implements _$MeNotificationPageCWProxy {
  const _$MeNotificationPageCWProxyImpl(this._value);

  final MeNotificationPage _value;

  @override
  MeNotificationPage items(List<MeNotification> items) => call(items: items);

  @override
  MeNotificationPage nextCursor(String? nextCursor) =>
      call(nextCursor: nextCursor);

  @override
  MeNotificationPage unreadCount(int unreadCount) =>
      call(unreadCount: unreadCount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeNotificationPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeNotificationPage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MeNotificationPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
    Object? unreadCount = const $CopyWithPlaceholder(),
  }) {
    return MeNotificationPage(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<MeNotification>,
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

extension $MeNotificationPageCopyWith on MeNotificationPage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMeNotificationPage.copyWith(...)` or `instanceOfMeNotificationPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeNotificationPageCWProxy get copyWith =>
      _$MeNotificationPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeNotificationPage _$MeNotificationPageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MeNotificationPage', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['items', 'nextCursor', 'unreadCount'],
      );
      final val = MeNotificationPage(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => MeNotification.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
        unreadCount: $checkedConvert('unreadCount', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$MeNotificationPageToJson(MeNotificationPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextCursor': instance.nextCursor,
      'unreadCount': instance.unreadCount,
    };
