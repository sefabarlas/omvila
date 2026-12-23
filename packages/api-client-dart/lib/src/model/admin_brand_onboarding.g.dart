// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_brand_onboarding.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminBrandOnboardingCWProxy {
  AdminBrandOnboarding checklist(OnboardingChecklist checklist);

  AdminBrandOnboarding canTakeBookings(bool canTakeBookings);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandOnboarding(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandOnboarding(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminBrandOnboarding call({
    OnboardingChecklist checklist,
    bool canTakeBookings,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminBrandOnboarding.copyWith(...)` or call `instanceOfAdminBrandOnboarding.copyWith.fieldName(value)` for a single field.
class _$AdminBrandOnboardingCWProxyImpl
    implements _$AdminBrandOnboardingCWProxy {
  const _$AdminBrandOnboardingCWProxyImpl(this._value);

  final AdminBrandOnboarding _value;

  @override
  AdminBrandOnboarding checklist(OnboardingChecklist checklist) =>
      call(checklist: checklist);

  @override
  AdminBrandOnboarding canTakeBookings(bool canTakeBookings) =>
      call(canTakeBookings: canTakeBookings);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandOnboarding(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandOnboarding(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminBrandOnboarding call({
    Object? checklist = const $CopyWithPlaceholder(),
    Object? canTakeBookings = const $CopyWithPlaceholder(),
  }) {
    return AdminBrandOnboarding(
      checklist: checklist == const $CopyWithPlaceholder() || checklist == null
          ? _value.checklist
          // ignore: cast_nullable_to_non_nullable
          : checklist as OnboardingChecklist,
      canTakeBookings:
          canTakeBookings == const $CopyWithPlaceholder() ||
              canTakeBookings == null
          ? _value.canTakeBookings
          // ignore: cast_nullable_to_non_nullable
          : canTakeBookings as bool,
    );
  }
}

extension $AdminBrandOnboardingCopyWith on AdminBrandOnboarding {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminBrandOnboarding.copyWith(...)` or `instanceOfAdminBrandOnboarding.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminBrandOnboardingCWProxy get copyWith =>
      _$AdminBrandOnboardingCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminBrandOnboarding _$AdminBrandOnboardingFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminBrandOnboarding', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['checklist', 'canTakeBookings']);
  final val = AdminBrandOnboarding(
    checklist: $checkedConvert(
      'checklist',
      (v) => OnboardingChecklist.fromJson(v as Map<String, dynamic>),
    ),
    canTakeBookings: $checkedConvert('canTakeBookings', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$AdminBrandOnboardingToJson(
  AdminBrandOnboarding instance,
) => <String, dynamic>{
  'checklist': instance.checklist.toJson(),
  'canTakeBookings': instance.canTakeBookings,
};
