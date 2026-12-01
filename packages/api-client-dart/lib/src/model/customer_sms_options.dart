//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/customer_sms_template_option.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'customer_sms_options.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerSmsOptions {
  /// Returns a new [CustomerSmsOptions] instance.
  CustomerSmsOptions({

    required  this.creditBalance,

    required  this.templates,
  });

      /// Kalan SMS kontörü
  @JsonKey(
    
    name: r'creditBalance',
    required: true,
    includeIfNull: false,
  )


  final int creditBalance;



      /// Şablonlar sabit sırada (hatırlatma, bağlantı, kapora)
  @JsonKey(
    
    name: r'templates',
    required: true,
    includeIfNull: false,
  )


  final List<CustomerSmsTemplateOption> templates;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CustomerSmsOptions &&
      other.creditBalance == creditBalance &&
      other.templates == templates;

    @override
    int get hashCode =>
        creditBalance.hashCode +
        templates.hashCode;

  factory CustomerSmsOptions.fromJson(Map<String, dynamic> json) => _$CustomerSmsOptionsFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerSmsOptionsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

