// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_sms_send_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerSmsSendRequestCWProxy {
  CustomerSmsSendRequest template(CustomerSmsTemplate template);

  CustomerSmsSendRequest appointmentId(String? appointmentId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustomerSmsSendRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustomerSmsSendRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CustomerSmsSendRequest call({
    CustomerSmsTemplate template,
    String? appointmentId,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCustomerSmsSendRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCustomerSmsSendRequest.copyWith.fieldName(...)`
class _$CustomerSmsSendRequestCWProxyImpl
    implements _$CustomerSmsSendRequestCWProxy {
  const _$CustomerSmsSendRequestCWProxyImpl(this._value);

  final CustomerSmsSendRequest _value;

  @override
  CustomerSmsSendRequest template(CustomerSmsTemplate template) =>
      this(template: template);

  @override
  CustomerSmsSendRequest appointmentId(String? appointmentId) =>
      this(appointmentId: appointmentId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustomerSmsSendRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustomerSmsSendRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CustomerSmsSendRequest call({
    Object? template = const $CopyWithPlaceholder(),
    Object? appointmentId = const $CopyWithPlaceholder(),
  }) {
    return CustomerSmsSendRequest(
      template: template == const $CopyWithPlaceholder()
          ? _value.template
          // ignore: cast_nullable_to_non_nullable
          : template as CustomerSmsTemplate,
      appointmentId: appointmentId == const $CopyWithPlaceholder()
          ? _value.appointmentId
          // ignore: cast_nullable_to_non_nullable
          : appointmentId as String?,
    );
  }
}

extension $CustomerSmsSendRequestCopyWith on CustomerSmsSendRequest {
  /// Returns a callable class that can be used as follows: `instanceOfCustomerSmsSendRequest.copyWith(...)` or like so:`instanceOfCustomerSmsSendRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerSmsSendRequestCWProxy get copyWith =>
      _$CustomerSmsSendRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerSmsSendRequest _$CustomerSmsSendRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerSmsSendRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['template']);
  final val = CustomerSmsSendRequest(
    template: $checkedConvert(
      'template',
      (v) => $enumDecode(
        _$CustomerSmsTemplateEnumMap,
        v,
        unknownValue: CustomerSmsTemplate.unknownDefaultOpenApi,
      ),
    ),
    appointmentId: $checkedConvert('appointmentId', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$CustomerSmsSendRequestToJson(
  CustomerSmsSendRequest instance,
) => <String, dynamic>{
  'template': _$CustomerSmsTemplateEnumMap[instance.template]!,
  'appointmentId': ?instance.appointmentId,
};

const _$CustomerSmsTemplateEnumMap = {
  CustomerSmsTemplate.appointmentReminder: 'AppointmentReminder',
  CustomerSmsTemplate.appointmentLink: 'AppointmentLink',
  CustomerSmsTemplate.depositReminder: 'DepositReminder',
  CustomerSmsTemplate.unknownDefaultOpenApi: 'unknown_default_open_api',
};
