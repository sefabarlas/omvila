// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_sms_send_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerSmsSendRequestCWProxy {
  CustomerSmsSendRequest template(CustomerSmsTemplate template);

  CustomerSmsSendRequest appointmentId(String? appointmentId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerSmsSendRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerSmsSendRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  CustomerSmsSendRequest call({
    CustomerSmsTemplate template,
    String? appointmentId,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomerSmsSendRequest.copyWith(...)` or call `instanceOfCustomerSmsSendRequest.copyWith.fieldName(value)` for a single field.
class _$CustomerSmsSendRequestCWProxyImpl
    implements _$CustomerSmsSendRequestCWProxy {
  const _$CustomerSmsSendRequestCWProxyImpl(this._value);

  final CustomerSmsSendRequest _value;

  @override
  CustomerSmsSendRequest template(CustomerSmsTemplate template) =>
      call(template: template);

  @override
  CustomerSmsSendRequest appointmentId(String? appointmentId) =>
      call(appointmentId: appointmentId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerSmsSendRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerSmsSendRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CustomerSmsSendRequest call({
    Object? template = const $CopyWithPlaceholder(),
    Object? appointmentId = const $CopyWithPlaceholder(),
  }) {
    return CustomerSmsSendRequest(
      template: template == const $CopyWithPlaceholder() || template == null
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
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomerSmsSendRequest.copyWith(...)` or `instanceOfCustomerSmsSendRequest.copyWith.fieldName(...)`.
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
