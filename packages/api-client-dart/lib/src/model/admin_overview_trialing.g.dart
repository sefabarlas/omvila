// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_overview_trialing.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminOverviewTrialingCWProxy {
  AdminOverviewTrialing count(int count);

  AdminOverviewTrialing endingThisWeek(int endingThisWeek);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminOverviewTrialing(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminOverviewTrialing(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminOverviewTrialing call({int count, int endingThisWeek});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminOverviewTrialing.copyWith(...)` or call `instanceOfAdminOverviewTrialing.copyWith.fieldName(value)` for a single field.
class _$AdminOverviewTrialingCWProxyImpl
    implements _$AdminOverviewTrialingCWProxy {
  const _$AdminOverviewTrialingCWProxyImpl(this._value);

  final AdminOverviewTrialing _value;

  @override
  AdminOverviewTrialing count(int count) => call(count: count);

  @override
  AdminOverviewTrialing endingThisWeek(int endingThisWeek) =>
      call(endingThisWeek: endingThisWeek);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminOverviewTrialing(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminOverviewTrialing(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminOverviewTrialing call({
    Object? count = const $CopyWithPlaceholder(),
    Object? endingThisWeek = const $CopyWithPlaceholder(),
  }) {
    return AdminOverviewTrialing(
      count: count == const $CopyWithPlaceholder() || count == null
          ? _value.count
          // ignore: cast_nullable_to_non_nullable
          : count as int,
      endingThisWeek:
          endingThisWeek == const $CopyWithPlaceholder() ||
              endingThisWeek == null
          ? _value.endingThisWeek
          // ignore: cast_nullable_to_non_nullable
          : endingThisWeek as int,
    );
  }
}

extension $AdminOverviewTrialingCopyWith on AdminOverviewTrialing {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminOverviewTrialing.copyWith(...)` or `instanceOfAdminOverviewTrialing.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminOverviewTrialingCWProxy get copyWith =>
      _$AdminOverviewTrialingCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminOverviewTrialing _$AdminOverviewTrialingFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminOverviewTrialing', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['count', 'endingThisWeek']);
  final val = AdminOverviewTrialing(
    count: $checkedConvert('count', (v) => (v as num).toInt()),
    endingThisWeek: $checkedConvert(
      'endingThisWeek',
      (v) => (v as num).toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$AdminOverviewTrialingToJson(
  AdminOverviewTrialing instance,
) => <String, dynamic>{
  'count': instance.count,
  'endingThisWeek': instance.endingThisWeek,
};
