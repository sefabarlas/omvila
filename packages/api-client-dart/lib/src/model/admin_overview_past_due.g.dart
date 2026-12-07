// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_overview_past_due.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminOverviewPastDueCWProxy {
  AdminOverviewPastDue count(int count);

  AdminOverviewPastDue readOnlySoon(int readOnlySoon);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminOverviewPastDue(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminOverviewPastDue(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminOverviewPastDue call({int count, int readOnlySoon});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminOverviewPastDue.copyWith(...)` or call `instanceOfAdminOverviewPastDue.copyWith.fieldName(value)` for a single field.
class _$AdminOverviewPastDueCWProxyImpl
    implements _$AdminOverviewPastDueCWProxy {
  const _$AdminOverviewPastDueCWProxyImpl(this._value);

  final AdminOverviewPastDue _value;

  @override
  AdminOverviewPastDue count(int count) => call(count: count);

  @override
  AdminOverviewPastDue readOnlySoon(int readOnlySoon) =>
      call(readOnlySoon: readOnlySoon);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminOverviewPastDue(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminOverviewPastDue(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminOverviewPastDue call({
    Object? count = const $CopyWithPlaceholder(),
    Object? readOnlySoon = const $CopyWithPlaceholder(),
  }) {
    return AdminOverviewPastDue(
      count: count == const $CopyWithPlaceholder() || count == null
          ? _value.count
          // ignore: cast_nullable_to_non_nullable
          : count as int,
      readOnlySoon:
          readOnlySoon == const $CopyWithPlaceholder() || readOnlySoon == null
          ? _value.readOnlySoon
          // ignore: cast_nullable_to_non_nullable
          : readOnlySoon as int,
    );
  }
}

extension $AdminOverviewPastDueCopyWith on AdminOverviewPastDue {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminOverviewPastDue.copyWith(...)` or `instanceOfAdminOverviewPastDue.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminOverviewPastDueCWProxy get copyWith =>
      _$AdminOverviewPastDueCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminOverviewPastDue _$AdminOverviewPastDueFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminOverviewPastDue', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['count', 'readOnlySoon']);
  final val = AdminOverviewPastDue(
    count: $checkedConvert('count', (v) => (v as num).toInt()),
    readOnlySoon: $checkedConvert('readOnlySoon', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$AdminOverviewPastDueToJson(
  AdminOverviewPastDue instance,
) => <String, dynamic>{
  'count': instance.count,
  'readOnlySoon': instance.readOnlySoon,
};
