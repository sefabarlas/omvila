// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_overview_walk_ins.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageOverviewWalkInsCWProxy {
  ManageOverviewWalkIns waitingCount(int waitingCount);

  ManageOverviewWalkIns estimatedWaitMinutesForNew(
    int? estimatedWaitMinutesForNew,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageOverviewWalkIns(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageOverviewWalkIns(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageOverviewWalkIns call({
    int waitingCount,
    int? estimatedWaitMinutesForNew,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageOverviewWalkIns.copyWith(...)` or call `instanceOfManageOverviewWalkIns.copyWith.fieldName(value)` for a single field.
class _$ManageOverviewWalkInsCWProxyImpl
    implements _$ManageOverviewWalkInsCWProxy {
  const _$ManageOverviewWalkInsCWProxyImpl(this._value);

  final ManageOverviewWalkIns _value;

  @override
  ManageOverviewWalkIns waitingCount(int waitingCount) =>
      call(waitingCount: waitingCount);

  @override
  ManageOverviewWalkIns estimatedWaitMinutesForNew(
    int? estimatedWaitMinutesForNew,
  ) => call(estimatedWaitMinutesForNew: estimatedWaitMinutesForNew);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageOverviewWalkIns(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageOverviewWalkIns(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageOverviewWalkIns call({
    Object? waitingCount = const $CopyWithPlaceholder(),
    Object? estimatedWaitMinutesForNew = const $CopyWithPlaceholder(),
  }) {
    return ManageOverviewWalkIns(
      waitingCount:
          waitingCount == const $CopyWithPlaceholder() || waitingCount == null
          ? _value.waitingCount
          // ignore: cast_nullable_to_non_nullable
          : waitingCount as int,
      estimatedWaitMinutesForNew:
          estimatedWaitMinutesForNew == const $CopyWithPlaceholder()
          ? _value.estimatedWaitMinutesForNew
          // ignore: cast_nullable_to_non_nullable
          : estimatedWaitMinutesForNew as int?,
    );
  }
}

extension $ManageOverviewWalkInsCopyWith on ManageOverviewWalkIns {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageOverviewWalkIns.copyWith(...)` or `instanceOfManageOverviewWalkIns.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageOverviewWalkInsCWProxy get copyWith =>
      _$ManageOverviewWalkInsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageOverviewWalkIns _$ManageOverviewWalkInsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ManageOverviewWalkIns', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['waitingCount', 'estimatedWaitMinutesForNew'],
  );
  final val = ManageOverviewWalkIns(
    waitingCount: $checkedConvert('waitingCount', (v) => (v as num).toInt()),
    estimatedWaitMinutesForNew: $checkedConvert(
      'estimatedWaitMinutesForNew',
      (v) => (v as num?)?.toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$ManageOverviewWalkInsToJson(
  ManageOverviewWalkIns instance,
) => <String, dynamic>{
  'waitingCount': instance.waitingCount,
  'estimatedWaitMinutesForNew': instance.estimatedWaitMinutesForNew,
};
