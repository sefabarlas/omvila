// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_waitlist_create.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageWaitlistCreateCWProxy {
  ManageWaitlistCreate branchId(String branchId);

  ManageWaitlistCreate brandCustomerId(String? brandCustomerId);

  ManageWaitlistCreate newCustomer(
    ManageAppointmentCreateNewCustomer? newCustomer,
  );

  ManageWaitlistCreate preferences(WaitlistPreferences preferences);

  ManageWaitlistCreate note(String? note);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageWaitlistCreate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageWaitlistCreate(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageWaitlistCreate call({
    String branchId,
    String? brandCustomerId,
    ManageAppointmentCreateNewCustomer? newCustomer,
    WaitlistPreferences preferences,
    String? note,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageWaitlistCreate.copyWith(...)` or call `instanceOfManageWaitlistCreate.copyWith.fieldName(value)` for a single field.
class _$ManageWaitlistCreateCWProxyImpl
    implements _$ManageWaitlistCreateCWProxy {
  const _$ManageWaitlistCreateCWProxyImpl(this._value);

  final ManageWaitlistCreate _value;

  @override
  ManageWaitlistCreate branchId(String branchId) => call(branchId: branchId);

  @override
  ManageWaitlistCreate brandCustomerId(String? brandCustomerId) =>
      call(brandCustomerId: brandCustomerId);

  @override
  ManageWaitlistCreate newCustomer(
    ManageAppointmentCreateNewCustomer? newCustomer,
  ) => call(newCustomer: newCustomer);

  @override
  ManageWaitlistCreate preferences(WaitlistPreferences preferences) =>
      call(preferences: preferences);

  @override
  ManageWaitlistCreate note(String? note) => call(note: note);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageWaitlistCreate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageWaitlistCreate(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageWaitlistCreate call({
    Object? branchId = const $CopyWithPlaceholder(),
    Object? brandCustomerId = const $CopyWithPlaceholder(),
    Object? newCustomer = const $CopyWithPlaceholder(),
    Object? preferences = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
  }) {
    return ManageWaitlistCreate(
      branchId: branchId == const $CopyWithPlaceholder() || branchId == null
          ? _value.branchId
          // ignore: cast_nullable_to_non_nullable
          : branchId as String,
      brandCustomerId: brandCustomerId == const $CopyWithPlaceholder()
          ? _value.brandCustomerId
          // ignore: cast_nullable_to_non_nullable
          : brandCustomerId as String?,
      newCustomer: newCustomer == const $CopyWithPlaceholder()
          ? _value.newCustomer
          // ignore: cast_nullable_to_non_nullable
          : newCustomer as ManageAppointmentCreateNewCustomer?,
      preferences:
          preferences == const $CopyWithPlaceholder() || preferences == null
          ? _value.preferences
          // ignore: cast_nullable_to_non_nullable
          : preferences as WaitlistPreferences,
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
    );
  }
}

extension $ManageWaitlistCreateCopyWith on ManageWaitlistCreate {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageWaitlistCreate.copyWith(...)` or `instanceOfManageWaitlistCreate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageWaitlistCreateCWProxy get copyWith =>
      _$ManageWaitlistCreateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageWaitlistCreate _$ManageWaitlistCreateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ManageWaitlistCreate', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['branchId', 'preferences']);
  final val = ManageWaitlistCreate(
    branchId: $checkedConvert('branchId', (v) => v as String),
    brandCustomerId: $checkedConvert('brandCustomerId', (v) => v as String?),
    newCustomer: $checkedConvert(
      'newCustomer',
      (v) => v == null
          ? null
          : ManageAppointmentCreateNewCustomer.fromJson(
              v as Map<String, dynamic>,
            ),
    ),
    preferences: $checkedConvert(
      'preferences',
      (v) => WaitlistPreferences.fromJson(v as Map<String, dynamic>),
    ),
    note: $checkedConvert('note', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$ManageWaitlistCreateToJson(
  ManageWaitlistCreate instance,
) => <String, dynamic>{
  'branchId': instance.branchId,
  'brandCustomerId': ?instance.brandCustomerId,
  'newCustomer': ?instance.newCustomer?.toJson(),
  'preferences': instance.preferences.toJson(),
  'note': instance.note,
};
