// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_checklist_steps_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OnboardingChecklistStepsInnerCWProxy {
  OnboardingChecklistStepsInner key(OnboardingChecklistStepsInnerKeyEnum key);

  OnboardingChecklistStepsInner done(bool done);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OnboardingChecklistStepsInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OnboardingChecklistStepsInner(...).copyWith(id: 12, name: "My name")
  /// ```
  OnboardingChecklistStepsInner call({
    OnboardingChecklistStepsInnerKeyEnum key,
    bool done,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfOnboardingChecklistStepsInner.copyWith(...)` or call `instanceOfOnboardingChecklistStepsInner.copyWith.fieldName(value)` for a single field.
class _$OnboardingChecklistStepsInnerCWProxyImpl
    implements _$OnboardingChecklistStepsInnerCWProxy {
  const _$OnboardingChecklistStepsInnerCWProxyImpl(this._value);

  final OnboardingChecklistStepsInner _value;

  @override
  OnboardingChecklistStepsInner key(OnboardingChecklistStepsInnerKeyEnum key) =>
      call(key: key);

  @override
  OnboardingChecklistStepsInner done(bool done) => call(done: done);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OnboardingChecklistStepsInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OnboardingChecklistStepsInner(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  OnboardingChecklistStepsInner call({
    Object? key = const $CopyWithPlaceholder(),
    Object? done = const $CopyWithPlaceholder(),
  }) {
    return OnboardingChecklistStepsInner(
      key: key == const $CopyWithPlaceholder() || key == null
          ? _value.key
          // ignore: cast_nullable_to_non_nullable
          : key as OnboardingChecklistStepsInnerKeyEnum,
      done: done == const $CopyWithPlaceholder() || done == null
          ? _value.done
          // ignore: cast_nullable_to_non_nullable
          : done as bool,
    );
  }
}

extension $OnboardingChecklistStepsInnerCopyWith
    on OnboardingChecklistStepsInner {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfOnboardingChecklistStepsInner.copyWith(...)` or `instanceOfOnboardingChecklistStepsInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OnboardingChecklistStepsInnerCWProxy get copyWith =>
      _$OnboardingChecklistStepsInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OnboardingChecklistStepsInner _$OnboardingChecklistStepsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('OnboardingChecklistStepsInner', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['key', 'done']);
  final val = OnboardingChecklistStepsInner(
    key: $checkedConvert(
      'key',
      (v) => $enumDecode(
        _$OnboardingChecklistStepsInnerKeyEnumEnumMap,
        v,
        unknownValue:
            OnboardingChecklistStepsInnerKeyEnum.unknownDefaultOpenApi,
      ),
    ),
    done: $checkedConvert('done', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$OnboardingChecklistStepsInnerToJson(
  OnboardingChecklistStepsInner instance,
) => <String, dynamic>{
  'key': _$OnboardingChecklistStepsInnerKeyEnumEnumMap[instance.key]!,
  'done': instance.done,
};

const _$OnboardingChecklistStepsInnerKeyEnumEnumMap = {
  OnboardingChecklistStepsInnerKeyEnum.businessCreated: 'BusinessCreated',
  OnboardingChecklistStepsInnerKeyEnum.workingHours: 'WorkingHours',
  OnboardingChecklistStepsInnerKeyEnum.services: 'Services',
  OnboardingChecklistStepsInnerKeyEnum.staff: 'Staff',
  OnboardingChecklistStepsInnerKeyEnum.shareBookingLink: 'ShareBookingLink',
  OnboardingChecklistStepsInnerKeyEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
