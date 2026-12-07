// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plan_features.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PlanFeaturesCWProxy {
  PlanFeatures walkInQueue(bool walkInQueue);

  PlanFeatures waitlist(bool waitlist);

  PlanFeatures packages(bool packages);

  PlanFeatures crossBranchReports(bool crossBranchReports);

  PlanFeatures prioritySupport(bool prioritySupport);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PlanFeatures(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PlanFeatures(...).copyWith(id: 12, name: "My name")
  /// ```
  PlanFeatures call({
    bool walkInQueue,
    bool waitlist,
    bool packages,
    bool crossBranchReports,
    bool prioritySupport,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPlanFeatures.copyWith(...)` or call `instanceOfPlanFeatures.copyWith.fieldName(value)` for a single field.
class _$PlanFeaturesCWProxyImpl implements _$PlanFeaturesCWProxy {
  const _$PlanFeaturesCWProxyImpl(this._value);

  final PlanFeatures _value;

  @override
  PlanFeatures walkInQueue(bool walkInQueue) => call(walkInQueue: walkInQueue);

  @override
  PlanFeatures waitlist(bool waitlist) => call(waitlist: waitlist);

  @override
  PlanFeatures packages(bool packages) => call(packages: packages);

  @override
  PlanFeatures crossBranchReports(bool crossBranchReports) =>
      call(crossBranchReports: crossBranchReports);

  @override
  PlanFeatures prioritySupport(bool prioritySupport) =>
      call(prioritySupport: prioritySupport);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PlanFeatures(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PlanFeatures(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PlanFeatures call({
    Object? walkInQueue = const $CopyWithPlaceholder(),
    Object? waitlist = const $CopyWithPlaceholder(),
    Object? packages = const $CopyWithPlaceholder(),
    Object? crossBranchReports = const $CopyWithPlaceholder(),
    Object? prioritySupport = const $CopyWithPlaceholder(),
  }) {
    return PlanFeatures(
      walkInQueue:
          walkInQueue == const $CopyWithPlaceholder() || walkInQueue == null
          ? _value.walkInQueue
          // ignore: cast_nullable_to_non_nullable
          : walkInQueue as bool,
      waitlist: waitlist == const $CopyWithPlaceholder() || waitlist == null
          ? _value.waitlist
          // ignore: cast_nullable_to_non_nullable
          : waitlist as bool,
      packages: packages == const $CopyWithPlaceholder() || packages == null
          ? _value.packages
          // ignore: cast_nullable_to_non_nullable
          : packages as bool,
      crossBranchReports:
          crossBranchReports == const $CopyWithPlaceholder() ||
              crossBranchReports == null
          ? _value.crossBranchReports
          // ignore: cast_nullable_to_non_nullable
          : crossBranchReports as bool,
      prioritySupport:
          prioritySupport == const $CopyWithPlaceholder() ||
              prioritySupport == null
          ? _value.prioritySupport
          // ignore: cast_nullable_to_non_nullable
          : prioritySupport as bool,
    );
  }
}

extension $PlanFeaturesCopyWith on PlanFeatures {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPlanFeatures.copyWith(...)` or `instanceOfPlanFeatures.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PlanFeaturesCWProxy get copyWith => _$PlanFeaturesCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlanFeatures _$PlanFeaturesFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PlanFeatures', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'walkInQueue',
          'waitlist',
          'packages',
          'crossBranchReports',
          'prioritySupport',
        ],
      );
      final val = PlanFeatures(
        walkInQueue: $checkedConvert('walkInQueue', (v) => v as bool),
        waitlist: $checkedConvert('waitlist', (v) => v as bool),
        packages: $checkedConvert('packages', (v) => v as bool),
        crossBranchReports: $checkedConvert(
          'crossBranchReports',
          (v) => v as bool,
        ),
        prioritySupport: $checkedConvert('prioritySupport', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$PlanFeaturesToJson(PlanFeatures instance) =>
    <String, dynamic>{
      'walkInQueue': instance.walkInQueue,
      'waitlist': instance.waitlist,
      'packages': instance.packages,
      'crossBranchReports': instance.crossBranchReports,
      'prioritySupport': instance.prioritySupport,
    };
