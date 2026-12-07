// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_checklist.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OnboardingChecklistCWProxy {
  OnboardingChecklist completedCount(int completedCount);

  OnboardingChecklist totalCount(int totalCount);

  OnboardingChecklist steps(List<OnboardingChecklistStepsInner> steps);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OnboardingChecklist(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OnboardingChecklist(...).copyWith(id: 12, name: "My name")
  /// ```
  OnboardingChecklist call({
    int completedCount,
    int totalCount,
    List<OnboardingChecklistStepsInner> steps,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfOnboardingChecklist.copyWith(...)` or call `instanceOfOnboardingChecklist.copyWith.fieldName(value)` for a single field.
class _$OnboardingChecklistCWProxyImpl implements _$OnboardingChecklistCWProxy {
  const _$OnboardingChecklistCWProxyImpl(this._value);

  final OnboardingChecklist _value;

  @override
  OnboardingChecklist completedCount(int completedCount) =>
      call(completedCount: completedCount);

  @override
  OnboardingChecklist totalCount(int totalCount) =>
      call(totalCount: totalCount);

  @override
  OnboardingChecklist steps(List<OnboardingChecklistStepsInner> steps) =>
      call(steps: steps);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OnboardingChecklist(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OnboardingChecklist(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  OnboardingChecklist call({
    Object? completedCount = const $CopyWithPlaceholder(),
    Object? totalCount = const $CopyWithPlaceholder(),
    Object? steps = const $CopyWithPlaceholder(),
  }) {
    return OnboardingChecklist(
      completedCount:
          completedCount == const $CopyWithPlaceholder() ||
              completedCount == null
          ? _value.completedCount
          // ignore: cast_nullable_to_non_nullable
          : completedCount as int,
      totalCount:
          totalCount == const $CopyWithPlaceholder() || totalCount == null
          ? _value.totalCount
          // ignore: cast_nullable_to_non_nullable
          : totalCount as int,
      steps: steps == const $CopyWithPlaceholder() || steps == null
          ? _value.steps
          // ignore: cast_nullable_to_non_nullable
          : steps as List<OnboardingChecklistStepsInner>,
    );
  }
}

extension $OnboardingChecklistCopyWith on OnboardingChecklist {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfOnboardingChecklist.copyWith(...)` or `instanceOfOnboardingChecklist.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OnboardingChecklistCWProxy get copyWith =>
      _$OnboardingChecklistCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OnboardingChecklist _$OnboardingChecklistFromJson(Map<String, dynamic> json) =>
    $checkedCreate('OnboardingChecklist', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['completedCount', 'totalCount', 'steps'],
      );
      final val = OnboardingChecklist(
        completedCount: $checkedConvert(
          'completedCount',
          (v) => (v as num).toInt(),
        ),
        totalCount: $checkedConvert('totalCount', (v) => (v as num).toInt()),
        steps: $checkedConvert(
          'steps',
          (v) => (v as List<dynamic>)
              .map(
                (e) => OnboardingChecklistStepsInner.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$OnboardingChecklistToJson(
  OnboardingChecklist instance,
) => <String, dynamic>{
  'completedCount': instance.completedCount,
  'totalCount': instance.totalCount,
  'steps': instance.steps.map((e) => e.toJson()).toList(),
};
