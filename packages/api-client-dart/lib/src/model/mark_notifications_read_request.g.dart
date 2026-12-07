// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mark_notifications_read_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MarkNotificationsReadRequestCWProxy {
  MarkNotificationsReadRequest notificationIds(Set<String>? notificationIds);

  MarkNotificationsReadRequest all(bool? all);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MarkNotificationsReadRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MarkNotificationsReadRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  MarkNotificationsReadRequest call({Set<String>? notificationIds, bool? all});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMarkNotificationsReadRequest.copyWith(...)` or call `instanceOfMarkNotificationsReadRequest.copyWith.fieldName(value)` for a single field.
class _$MarkNotificationsReadRequestCWProxyImpl
    implements _$MarkNotificationsReadRequestCWProxy {
  const _$MarkNotificationsReadRequestCWProxyImpl(this._value);

  final MarkNotificationsReadRequest _value;

  @override
  MarkNotificationsReadRequest notificationIds(Set<String>? notificationIds) =>
      call(notificationIds: notificationIds);

  @override
  MarkNotificationsReadRequest all(bool? all) => call(all: all);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MarkNotificationsReadRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MarkNotificationsReadRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MarkNotificationsReadRequest call({
    Object? notificationIds = const $CopyWithPlaceholder(),
    Object? all = const $CopyWithPlaceholder(),
  }) {
    return MarkNotificationsReadRequest(
      notificationIds: notificationIds == const $CopyWithPlaceholder()
          ? _value.notificationIds
          // ignore: cast_nullable_to_non_nullable
          : notificationIds as Set<String>?,
      all: all == const $CopyWithPlaceholder()
          ? _value.all
          // ignore: cast_nullable_to_non_nullable
          : all as bool?,
    );
  }
}

extension $MarkNotificationsReadRequestCopyWith
    on MarkNotificationsReadRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMarkNotificationsReadRequest.copyWith(...)` or `instanceOfMarkNotificationsReadRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MarkNotificationsReadRequestCWProxy get copyWith =>
      _$MarkNotificationsReadRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MarkNotificationsReadRequest _$MarkNotificationsReadRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MarkNotificationsReadRequest', json, ($checkedConvert) {
  final val = MarkNotificationsReadRequest(
    notificationIds: $checkedConvert(
      'notificationIds',
      (v) => (v as List<dynamic>?)?.map((e) => e as String).toSet(),
    ),
    all: $checkedConvert('all', (v) => v as bool?),
  );
  return val;
});

Map<String, dynamic> _$MarkNotificationsReadRequestToJson(
  MarkNotificationsReadRequest instance,
) => <String, dynamic>{
  'notificationIds': ?instance.notificationIds?.toList(),
  'all': ?instance.all,
};
