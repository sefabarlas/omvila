// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_sms_options.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerSmsOptionsCWProxy {
  CustomerSmsOptions creditBalance(int creditBalance);

  CustomerSmsOptions templates(List<CustomerSmsTemplateOption> templates);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerSmsOptions(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerSmsOptions(...).copyWith(id: 12, name: "My name")
  /// ```
  CustomerSmsOptions call({
    int creditBalance,
    List<CustomerSmsTemplateOption> templates,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomerSmsOptions.copyWith(...)` or call `instanceOfCustomerSmsOptions.copyWith.fieldName(value)` for a single field.
class _$CustomerSmsOptionsCWProxyImpl implements _$CustomerSmsOptionsCWProxy {
  const _$CustomerSmsOptionsCWProxyImpl(this._value);

  final CustomerSmsOptions _value;

  @override
  CustomerSmsOptions creditBalance(int creditBalance) =>
      call(creditBalance: creditBalance);

  @override
  CustomerSmsOptions templates(List<CustomerSmsTemplateOption> templates) =>
      call(templates: templates);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerSmsOptions(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerSmsOptions(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CustomerSmsOptions call({
    Object? creditBalance = const $CopyWithPlaceholder(),
    Object? templates = const $CopyWithPlaceholder(),
  }) {
    return CustomerSmsOptions(
      creditBalance:
          creditBalance == const $CopyWithPlaceholder() || creditBalance == null
          ? _value.creditBalance
          // ignore: cast_nullable_to_non_nullable
          : creditBalance as int,
      templates: templates == const $CopyWithPlaceholder() || templates == null
          ? _value.templates
          // ignore: cast_nullable_to_non_nullable
          : templates as List<CustomerSmsTemplateOption>,
    );
  }
}

extension $CustomerSmsOptionsCopyWith on CustomerSmsOptions {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomerSmsOptions.copyWith(...)` or `instanceOfCustomerSmsOptions.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerSmsOptionsCWProxy get copyWith =>
      _$CustomerSmsOptionsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerSmsOptions _$CustomerSmsOptionsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerSmsOptions', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['creditBalance', 'templates']);
  final val = CustomerSmsOptions(
    creditBalance: $checkedConvert('creditBalance', (v) => (v as num).toInt()),
    templates: $checkedConvert(
      'templates',
      (v) => (v as List<dynamic>)
          .map(
            (e) =>
                CustomerSmsTemplateOption.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$CustomerSmsOptionsToJson(CustomerSmsOptions instance) =>
    <String, dynamic>{
      'creditBalance': instance.creditBalance,
      'templates': instance.templates.map((e) => e.toJson()).toList(),
    };
