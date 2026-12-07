// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_sms_send_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerSmsSendResultCWProxy {
  CustomerSmsSendResult template(CustomerSmsTemplate template);

  CustomerSmsSendResult appointmentId(String appointmentId);

  CustomerSmsSendResult deferredUntilUtc(DateTime? deferredUntilUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerSmsSendResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerSmsSendResult(...).copyWith(id: 12, name: "My name")
  /// ```
  CustomerSmsSendResult call({
    CustomerSmsTemplate template,
    String appointmentId,
    DateTime? deferredUntilUtc,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomerSmsSendResult.copyWith(...)` or call `instanceOfCustomerSmsSendResult.copyWith.fieldName(value)` for a single field.
class _$CustomerSmsSendResultCWProxyImpl
    implements _$CustomerSmsSendResultCWProxy {
  const _$CustomerSmsSendResultCWProxyImpl(this._value);

  final CustomerSmsSendResult _value;

  @override
  CustomerSmsSendResult template(CustomerSmsTemplate template) =>
      call(template: template);

  @override
  CustomerSmsSendResult appointmentId(String appointmentId) =>
      call(appointmentId: appointmentId);

  @override
  CustomerSmsSendResult deferredUntilUtc(DateTime? deferredUntilUtc) =>
      call(deferredUntilUtc: deferredUntilUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerSmsSendResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerSmsSendResult(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CustomerSmsSendResult call({
    Object? template = const $CopyWithPlaceholder(),
    Object? appointmentId = const $CopyWithPlaceholder(),
    Object? deferredUntilUtc = const $CopyWithPlaceholder(),
  }) {
    return CustomerSmsSendResult(
      template: template == const $CopyWithPlaceholder() || template == null
          ? _value.template
          // ignore: cast_nullable_to_non_nullable
          : template as CustomerSmsTemplate,
      appointmentId:
          appointmentId == const $CopyWithPlaceholder() || appointmentId == null
          ? _value.appointmentId
          // ignore: cast_nullable_to_non_nullable
          : appointmentId as String,
      deferredUntilUtc: deferredUntilUtc == const $CopyWithPlaceholder()
          ? _value.deferredUntilUtc
          // ignore: cast_nullable_to_non_nullable
          : deferredUntilUtc as DateTime?,
    );
  }
}

extension $CustomerSmsSendResultCopyWith on CustomerSmsSendResult {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomerSmsSendResult.copyWith(...)` or `instanceOfCustomerSmsSendResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerSmsSendResultCWProxy get copyWith =>
      _$CustomerSmsSendResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerSmsSendResult _$CustomerSmsSendResultFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerSmsSendResult', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['template', 'appointmentId']);
  final val = CustomerSmsSendResult(
    template: $checkedConvert(
      'template',
      (v) => $enumDecode(
        _$CustomerSmsTemplateEnumMap,
        v,
        unknownValue: CustomerSmsTemplate.unknownDefaultOpenApi,
      ),
    ),
    appointmentId: $checkedConvert('appointmentId', (v) => v as String),
    deferredUntilUtc: $checkedConvert(
      'deferredUntilUtc',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$CustomerSmsSendResultToJson(
  CustomerSmsSendResult instance,
) => <String, dynamic>{
  'template': _$CustomerSmsTemplateEnumMap[instance.template]!,
  'appointmentId': instance.appointmentId,
  'deferredUntilUtc': ?instance.deferredUntilUtc?.toIso8601String(),
};

const _$CustomerSmsTemplateEnumMap = {
  CustomerSmsTemplate.appointmentReminder: 'AppointmentReminder',
  CustomerSmsTemplate.appointmentLink: 'AppointmentLink',
  CustomerSmsTemplate.depositReminder: 'DepositReminder',
  CustomerSmsTemplate.unknownDefaultOpenApi: 'unknown_default_open_api',
};
