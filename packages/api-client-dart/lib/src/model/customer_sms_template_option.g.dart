// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_sms_template_option.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerSmsTemplateOptionCWProxy {
  CustomerSmsTemplateOption template(CustomerSmsTemplate template);

  CustomerSmsTemplateOption available(bool available);

  CustomerSmsTemplateOption unavailableReason(
    CustomerSmsUnavailableReason? unavailableReason,
  );

  CustomerSmsTemplateOption appointmentId(String? appointmentId);

  CustomerSmsTemplateOption appointmentStartUtc(DateTime? appointmentStartUtc);

  CustomerSmsTemplateOption timeZone(String? timeZone);

  CustomerSmsTemplateOption previewText(String? previewText);

  CustomerSmsTemplateOption credits(int? credits);

  CustomerSmsTemplateOption deferredUntilUtc(DateTime? deferredUntilUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerSmsTemplateOption(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerSmsTemplateOption(...).copyWith(id: 12, name: "My name")
  /// ```
  CustomerSmsTemplateOption call({
    CustomerSmsTemplate template,
    bool available,
    CustomerSmsUnavailableReason? unavailableReason,
    String? appointmentId,
    DateTime? appointmentStartUtc,
    String? timeZone,
    String? previewText,
    int? credits,
    DateTime? deferredUntilUtc,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomerSmsTemplateOption.copyWith(...)` or call `instanceOfCustomerSmsTemplateOption.copyWith.fieldName(value)` for a single field.
class _$CustomerSmsTemplateOptionCWProxyImpl
    implements _$CustomerSmsTemplateOptionCWProxy {
  const _$CustomerSmsTemplateOptionCWProxyImpl(this._value);

  final CustomerSmsTemplateOption _value;

  @override
  CustomerSmsTemplateOption template(CustomerSmsTemplate template) =>
      call(template: template);

  @override
  CustomerSmsTemplateOption available(bool available) =>
      call(available: available);

  @override
  CustomerSmsTemplateOption unavailableReason(
    CustomerSmsUnavailableReason? unavailableReason,
  ) => call(unavailableReason: unavailableReason);

  @override
  CustomerSmsTemplateOption appointmentId(String? appointmentId) =>
      call(appointmentId: appointmentId);

  @override
  CustomerSmsTemplateOption appointmentStartUtc(
    DateTime? appointmentStartUtc,
  ) => call(appointmentStartUtc: appointmentStartUtc);

  @override
  CustomerSmsTemplateOption timeZone(String? timeZone) =>
      call(timeZone: timeZone);

  @override
  CustomerSmsTemplateOption previewText(String? previewText) =>
      call(previewText: previewText);

  @override
  CustomerSmsTemplateOption credits(int? credits) => call(credits: credits);

  @override
  CustomerSmsTemplateOption deferredUntilUtc(DateTime? deferredUntilUtc) =>
      call(deferredUntilUtc: deferredUntilUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerSmsTemplateOption(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerSmsTemplateOption(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CustomerSmsTemplateOption call({
    Object? template = const $CopyWithPlaceholder(),
    Object? available = const $CopyWithPlaceholder(),
    Object? unavailableReason = const $CopyWithPlaceholder(),
    Object? appointmentId = const $CopyWithPlaceholder(),
    Object? appointmentStartUtc = const $CopyWithPlaceholder(),
    Object? timeZone = const $CopyWithPlaceholder(),
    Object? previewText = const $CopyWithPlaceholder(),
    Object? credits = const $CopyWithPlaceholder(),
    Object? deferredUntilUtc = const $CopyWithPlaceholder(),
  }) {
    return CustomerSmsTemplateOption(
      template: template == const $CopyWithPlaceholder() || template == null
          ? _value.template
          // ignore: cast_nullable_to_non_nullable
          : template as CustomerSmsTemplate,
      available: available == const $CopyWithPlaceholder() || available == null
          ? _value.available
          // ignore: cast_nullable_to_non_nullable
          : available as bool,
      unavailableReason: unavailableReason == const $CopyWithPlaceholder()
          ? _value.unavailableReason
          // ignore: cast_nullable_to_non_nullable
          : unavailableReason as CustomerSmsUnavailableReason?,
      appointmentId: appointmentId == const $CopyWithPlaceholder()
          ? _value.appointmentId
          // ignore: cast_nullable_to_non_nullable
          : appointmentId as String?,
      appointmentStartUtc: appointmentStartUtc == const $CopyWithPlaceholder()
          ? _value.appointmentStartUtc
          // ignore: cast_nullable_to_non_nullable
          : appointmentStartUtc as DateTime?,
      timeZone: timeZone == const $CopyWithPlaceholder()
          ? _value.timeZone
          // ignore: cast_nullable_to_non_nullable
          : timeZone as String?,
      previewText: previewText == const $CopyWithPlaceholder()
          ? _value.previewText
          // ignore: cast_nullable_to_non_nullable
          : previewText as String?,
      credits: credits == const $CopyWithPlaceholder()
          ? _value.credits
          // ignore: cast_nullable_to_non_nullable
          : credits as int?,
      deferredUntilUtc: deferredUntilUtc == const $CopyWithPlaceholder()
          ? _value.deferredUntilUtc
          // ignore: cast_nullable_to_non_nullable
          : deferredUntilUtc as DateTime?,
    );
  }
}

extension $CustomerSmsTemplateOptionCopyWith on CustomerSmsTemplateOption {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomerSmsTemplateOption.copyWith(...)` or `instanceOfCustomerSmsTemplateOption.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerSmsTemplateOptionCWProxy get copyWith =>
      _$CustomerSmsTemplateOptionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerSmsTemplateOption _$CustomerSmsTemplateOptionFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerSmsTemplateOption', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['template', 'available']);
  final val = CustomerSmsTemplateOption(
    template: $checkedConvert(
      'template',
      (v) => $enumDecode(
        _$CustomerSmsTemplateEnumMap,
        v,
        unknownValue: CustomerSmsTemplate.unknownDefaultOpenApi,
      ),
    ),
    available: $checkedConvert('available', (v) => v as bool),
    unavailableReason: $checkedConvert(
      'unavailableReason',
      (v) => $enumDecodeNullable(
        _$CustomerSmsUnavailableReasonEnumMap,
        v,
        unknownValue: CustomerSmsUnavailableReason.unknownDefaultOpenApi,
      ),
    ),
    appointmentId: $checkedConvert('appointmentId', (v) => v as String?),
    appointmentStartUtc: $checkedConvert(
      'appointmentStartUtc',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    timeZone: $checkedConvert('timeZone', (v) => v as String?),
    previewText: $checkedConvert('previewText', (v) => v as String?),
    credits: $checkedConvert('credits', (v) => (v as num?)?.toInt()),
    deferredUntilUtc: $checkedConvert(
      'deferredUntilUtc',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$CustomerSmsTemplateOptionToJson(
  CustomerSmsTemplateOption instance,
) => <String, dynamic>{
  'template': _$CustomerSmsTemplateEnumMap[instance.template]!,
  'available': instance.available,
  'unavailableReason':
      ?_$CustomerSmsUnavailableReasonEnumMap[instance.unavailableReason],
  'appointmentId': ?instance.appointmentId,
  'appointmentStartUtc': ?instance.appointmentStartUtc?.toIso8601String(),
  'timeZone': ?instance.timeZone,
  'previewText': ?instance.previewText,
  'credits': ?instance.credits,
  'deferredUntilUtc': ?instance.deferredUntilUtc?.toIso8601String(),
};

const _$CustomerSmsTemplateEnumMap = {
  CustomerSmsTemplate.appointmentReminder: 'AppointmentReminder',
  CustomerSmsTemplate.appointmentLink: 'AppointmentLink',
  CustomerSmsTemplate.depositReminder: 'DepositReminder',
  CustomerSmsTemplate.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$CustomerSmsUnavailableReasonEnumMap = {
  CustomerSmsUnavailableReason.noEligibleAppointment: 'NoEligibleAppointment',
  CustomerSmsUnavailableReason.depositReminderAlreadySent:
      'DepositReminderAlreadySent',
  CustomerSmsUnavailableReason.customerSmsUnavailable: 'CustomerSmsUnavailable',
  CustomerSmsUnavailableReason.notPermitted: 'NotPermitted',
  CustomerSmsUnavailableReason.subscriptionReadOnly: 'SubscriptionReadOnly',
  CustomerSmsUnavailableReason.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
