// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_appointment_create_deposit.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageAppointmentCreateDepositCWProxy {
  ManageAppointmentCreateDeposit amount(Money? amount);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ManageAppointmentCreateDeposit(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ManageAppointmentCreateDeposit(...).copyWith(id: 12, name: "My name")
  /// ````
  ManageAppointmentCreateDeposit call({Money? amount});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfManageAppointmentCreateDeposit.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfManageAppointmentCreateDeposit.copyWith.fieldName(...)`
class _$ManageAppointmentCreateDepositCWProxyImpl
    implements _$ManageAppointmentCreateDepositCWProxy {
  const _$ManageAppointmentCreateDepositCWProxyImpl(this._value);

  final ManageAppointmentCreateDeposit _value;

  @override
  ManageAppointmentCreateDeposit amount(Money? amount) => this(amount: amount);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ManageAppointmentCreateDeposit(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ManageAppointmentCreateDeposit(...).copyWith(id: 12, name: "My name")
  /// ````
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
  /// Returns a callable class that can be used as follows: `instanceOfManageAppointmentCreateDeposit.copyWith(...)` or like so:`instanceOfManageAppointmentCreateDeposit.copyWith.fieldName(...)`.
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
