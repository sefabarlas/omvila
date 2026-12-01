// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_sms_send_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerSmsSendResultCWProxy {
  CustomerSmsSendResult template(CustomerSmsTemplate template);

  CustomerSmsSendResult appointmentId(String appointmentId);

  CustomerSmsSendResult deferredUntilUtc(DateTime? deferredUntilUtc);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustomerSmsSendResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustomerSmsSendResult(...).copyWith(id: 12, name: "My name")
  /// ````
  CustomerSmsSendResult call({
    CustomerSmsTemplate template,
    String appointmentId,
    DateTime? deferredUntilUtc,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCustomerSmsSendResult.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCustomerSmsSendResult.copyWith.fieldName(...)`
class _$CustomerSmsSendResultCWProxyImpl
    implements _$CustomerSmsSendResultCWProxy {
  const _$CustomerSmsSendResultCWProxyImpl(this._value);

  final CustomerSmsSendResult _value;

  @override
  CustomerSmsSendResult template(CustomerSmsTemplate template) =>
      this(template: template);

  @override
  CustomerSmsSendResult appointmentId(String appointmentId) =>
      this(appointmentId: appointmentId);

  @override
  CustomerSmsSendResult deferredUntilUtc(DateTime? deferredUntilUtc) =>
      this(deferredUntilUtc: deferredUntilUtc);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustomerSmsSendResult(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustomerSmsSendResult(...).copyWith(id: 12, name: "My name")
  /// ````
  CustomerSmsSendResult call({
    Object? template = const $CopyWithPlaceholder(),
    Object? appointmentId = const $CopyWithPlaceholder(),
    Object? deferredUntilUtc = const $CopyWithPlaceholder(),
  }) {
    return CustomerSmsSendResult(
      template: template == const $CopyWithPlaceholder()
          ? _value.template
          // ignore: cast_nullable_to_non_nullable
          : template as CustomerSmsTemplate,
      appointmentId: appointmentId == const $CopyWithPlaceholder()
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
  /// Returns a callable class that can be used as follows: `instanceOfCustomerSmsSendResult.copyWith(...)` or like so:`instanceOfCustomerSmsSendResult.copyWith.fieldName(...)`.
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
