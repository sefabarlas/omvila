// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_appointment_cancellation.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicAppointmentCancellationCWProxy {
  PublicAppointmentCancellation cancelledUtc(DateTime cancelledUtc);

  PublicAppointmentCancellation cancelledBy(
    PublicAppointmentCancellationCancelledByEnum cancelledBy,
  );

  PublicAppointmentCancellation reason(CancellationReason reason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicAppointmentCancellation(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicAppointmentCancellation(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicAppointmentCancellation call({
    DateTime cancelledUtc,
    PublicAppointmentCancellationCancelledByEnum cancelledBy,
    CancellationReason reason,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicAppointmentCancellation.copyWith(...)` or call `instanceOfPublicAppointmentCancellation.copyWith.fieldName(value)` for a single field.
class _$PublicAppointmentCancellationCWProxyImpl
    implements _$PublicAppointmentCancellationCWProxy {
  const _$PublicAppointmentCancellationCWProxyImpl(this._value);

  final PublicAppointmentCancellation _value;

  @override
  PublicAppointmentCancellation cancelledUtc(DateTime cancelledUtc) =>
      call(cancelledUtc: cancelledUtc);

  @override
  PublicAppointmentCancellation cancelledBy(
    PublicAppointmentCancellationCancelledByEnum cancelledBy,
  ) => call(cancelledBy: cancelledBy);

  @override
  PublicAppointmentCancellation reason(CancellationReason reason) =>
      call(reason: reason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicAppointmentCancellation(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicAppointmentCancellation(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicAppointmentCancellation call({
    Object? cancelledUtc = const $CopyWithPlaceholder(),
    Object? cancelledBy = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
  }) {
    return PublicAppointmentCancellation(
      cancelledUtc:
          cancelledUtc == const $CopyWithPlaceholder() || cancelledUtc == null
          ? _value.cancelledUtc
          // ignore: cast_nullable_to_non_nullable
          : cancelledUtc as DateTime,
      cancelledBy:
          cancelledBy == const $CopyWithPlaceholder() || cancelledBy == null
          ? _value.cancelledBy
          // ignore: cast_nullable_to_non_nullable
          : cancelledBy as PublicAppointmentCancellationCancelledByEnum,
      reason: reason == const $CopyWithPlaceholder() || reason == null
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as CancellationReason,
    );
  }
}

extension $PublicAppointmentCancellationCopyWith
    on PublicAppointmentCancellation {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicAppointmentCancellation.copyWith(...)` or `instanceOfPublicAppointmentCancellation.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicAppointmentCancellationCWProxy get copyWith =>
      _$PublicAppointmentCancellationCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicAppointmentCancellation _$PublicAppointmentCancellationFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PublicAppointmentCancellation', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['cancelledUtc', 'cancelledBy', 'reason'],
  );
  final val = PublicAppointmentCancellation(
    cancelledUtc: $checkedConvert(
      'cancelledUtc',
      (v) => DateTime.parse(v as String),
    ),
    cancelledBy: $checkedConvert(
      'cancelledBy',
      (v) => $enumDecode(
        _$PublicAppointmentCancellationCancelledByEnumEnumMap,
        v,
        unknownValue:
            PublicAppointmentCancellationCancelledByEnum.unknownDefaultOpenApi,
      ),
    ),
    reason: $checkedConvert(
      'reason',
      (v) => $enumDecode(
        _$CancellationReasonEnumMap,
        v,
        unknownValue: CancellationReason.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$PublicAppointmentCancellationToJson(
  PublicAppointmentCancellation instance,
) => <String, dynamic>{
  'cancelledUtc': instance.cancelledUtc.toIso8601String(),
  'cancelledBy':
      _$PublicAppointmentCancellationCancelledByEnumEnumMap[instance
          .cancelledBy]!,
  'reason': _$CancellationReasonEnumMap[instance.reason]!,
};

const _$PublicAppointmentCancellationCancelledByEnumEnumMap = {
  PublicAppointmentCancellationCancelledByEnum.customer: 'Customer',
  PublicAppointmentCancellationCancelledByEnum.salon: 'Salon',
  PublicAppointmentCancellationCancelledByEnum.system: 'System',
  PublicAppointmentCancellationCancelledByEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$CancellationReasonEnumMap = {
  CancellationReason.planChanged: 'PlanChanged',
  CancellationReason.sick: 'Sick',
  CancellationReason.wantsDifferentTime: 'WantsDifferentTime',
  CancellationReason.other: 'Other',
  CancellationReason.customerRequested: 'CustomerRequested',
  CancellationReason.staffUnavailable: 'StaffUnavailable',
  CancellationReason.declinedBySalon: 'DeclinedBySalon',
  CancellationReason.approvalExpired: 'ApprovalExpired',
  CancellationReason.depositNotReceived: 'DepositNotReceived',
  CancellationReason.accountDeleted: 'AccountDeleted',
  CancellationReason.brandReadOnly: 'BrandReadOnly',
  CancellationReason.unknownDefaultOpenApi: 'unknown_default_open_api',
};
