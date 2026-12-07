// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_appointment_create_deposit.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageAppointmentCreateDepositCWProxy {
  ManageAppointmentCreateDeposit amount(Money? amount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageAppointmentCreateDeposit(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageAppointmentCreateDeposit(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageAppointmentCreateDeposit call({Money? amount});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageAppointmentCreateDeposit.copyWith(...)` or call `instanceOfManageAppointmentCreateDeposit.copyWith.fieldName(value)` for a single field.
class _$ManageAppointmentCreateDepositCWProxyImpl
    implements _$ManageAppointmentCreateDepositCWProxy {
  const _$ManageAppointmentCreateDepositCWProxyImpl(this._value);

  final ManageAppointmentCreateDeposit _value;

  @override
  ManageAppointmentCreateDeposit amount(Money? amount) => call(amount: amount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageAppointmentCreateDeposit(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageAppointmentCreateDeposit(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageAppointmentCreateDeposit call({
    Object? amount = const $CopyWithPlaceholder(),
  }) {
    return ManageAppointmentCreateDeposit(
      amount: amount == const $CopyWithPlaceholder()
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as Money?,
    );
  }
}

extension $ManageAppointmentCreateDepositCopyWith
    on ManageAppointmentCreateDeposit {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageAppointmentCreateDeposit.copyWith(...)` or `instanceOfManageAppointmentCreateDeposit.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageAppointmentCreateDepositCWProxy get copyWith =>
      _$ManageAppointmentCreateDepositCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageAppointmentCreateDeposit _$ManageAppointmentCreateDepositFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ManageAppointmentCreateDeposit', json, ($checkedConvert) {
  final val = ManageAppointmentCreateDeposit(
    amount: $checkedConvert(
      'amount',
      (v) => v == null ? null : Money.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$ManageAppointmentCreateDepositToJson(
  ManageAppointmentCreateDeposit instance,
) => <String, dynamic>{'amount': ?instance.amount?.toJson()};
