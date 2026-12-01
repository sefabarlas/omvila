// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_sms_options.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerSmsOptionsCWProxy {
  CustomerSmsOptions creditBalance(int creditBalance);

  CustomerSmsOptions templates(List<CustomerSmsTemplateOption> templates);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustomerSmsOptions(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustomerSmsOptions(...).copyWith(id: 12, name: "My name")
  /// ````
  CustomerSmsOptions call({
    int creditBalance,
    List<CustomerSmsTemplateOption> templates,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCustomerSmsOptions.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCustomerSmsOptions.copyWith.fieldName(...)`
class _$CustomerSmsOptionsCWProxyImpl implements _$CustomerSmsOptionsCWProxy {
  const _$CustomerSmsOptionsCWProxyImpl(this._value);

  final CustomerSmsOptions _value;

  @override
  CustomerSmsOptions creditBalance(int creditBalance) =>
      this(creditBalance: creditBalance);

  @override
  CustomerSmsOptions templates(List<CustomerSmsTemplateOption> templates) =>
      this(templates: templates);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustomerSmsOptions(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustomerSmsOptions(...).copyWith(id: 12, name: "My name")
  /// ````
  CustomerSmsOptions call({
    Object? creditBalance = const $CopyWithPlaceholder(),
    Object? templates = const $CopyWithPlaceholder(),
  }) {
    return CustomerSmsOptions(
      creditBalance: creditBalance == const $CopyWithPlaceholder()
          ? _value.creditBalance
          // ignore: cast_nullable_to_non_nullable
          : creditBalance as int,
      templates: templates == const $CopyWithPlaceholder()
          ? _value.templates
          // ignore: cast_nullable_to_non_nullable
          : templates as List<CustomerSmsTemplateOption>,
    );
  }
}

extension $CustomerSmsOptionsCopyWith on CustomerSmsOptions {
  /// Returns a callable class that can be used as follows: `instanceOfCustomerSmsOptions.copyWith(...)` or like so:`instanceOfCustomerSmsOptions.copyWith.fieldName(...)`.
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
