// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_cancel_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerCancelRequestCWProxy {
  CustomerCancelRequest reason(CustomerCancelRequestReasonEnum reason);

  CustomerCancelRequest note(String? note);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerCancelRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerCancelRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  CustomerCancelRequest call({
    CustomerCancelRequestReasonEnum reason,
    String? note,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomerCancelRequest.copyWith(...)` or call `instanceOfCustomerCancelRequest.copyWith.fieldName(value)` for a single field.
class _$CustomerCancelRequestCWProxyImpl
    implements _$CustomerCancelRequestCWProxy {
  const _$CustomerCancelRequestCWProxyImpl(this._value);

  final CustomerCancelRequest _value;

  @override
  CustomerCancelRequest reason(CustomerCancelRequestReasonEnum reason) =>
      call(reason: reason);

  @override
  CustomerCancelRequest note(String? note) => call(note: note);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerCancelRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerCancelRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CustomerCancelRequest call({
    Object? reason = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
  }) {
    return CustomerCancelRequest(
      reason: reason == const $CopyWithPlaceholder() || reason == null
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as CustomerCancelRequestReasonEnum,
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
    );
  }
}

extension $CustomerCancelRequestCopyWith on CustomerCancelRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomerCancelRequest.copyWith(...)` or `instanceOfCustomerCancelRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerCancelRequestCWProxy get copyWith =>
      _$CustomerCancelRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerCancelRequest _$CustomerCancelRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerCancelRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['reason']);
  final val = CustomerCancelRequest(
    reason: $checkedConvert(
      'reason',
      (v) => $enumDecode(
        _$CustomerCancelRequestReasonEnumEnumMap,
        v,
        unknownValue: CustomerCancelRequestReasonEnum.unknownDefaultOpenApi,
      ),
    ),
    note: $checkedConvert('note', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$CustomerCancelRequestToJson(
  CustomerCancelRequest instance,
) => <String, dynamic>{
  'reason': _$CustomerCancelRequestReasonEnumEnumMap[instance.reason]!,
  'note': instance.note,
};

const _$CustomerCancelRequestReasonEnumEnumMap = {
  CustomerCancelRequestReasonEnum.planChanged: 'PlanChanged',
  CustomerCancelRequestReasonEnum.sick: 'Sick',
  CustomerCancelRequestReasonEnum.wantsDifferentTime: 'WantsDifferentTime',
  CustomerCancelRequestReasonEnum.other: 'Other',
  CustomerCancelRequestReasonEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
