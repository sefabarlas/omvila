//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/admin_brand_usage_undelivered_messages.dart';
import 'package:omvila_api/src/model/admin_brand_usage_week.dart';
import 'package:omvila_api/src/model/admin_brand_feature_usage.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'admin_brand_usage.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminBrandUsage {
  /// Returns a new [AdminBrandUsage] instance.
  AdminBrandUsage({

    required  this.weeks,

    required  this.features,

    required  this.undeliveredMessages,
  });

      /// Son 8 hafta, eskiden yeniye; son satır içinde bulunulan hafta. Randevusuz hafta 0 döner
  @JsonKey(
    
    name: r'weeks',
    required: true,
    includeIfNull: false,
  )


  final List<AdminBrandUsageWeek> weeks;



      /// Yedi özellik, sabit sırada
  @JsonKey(
    
    name: r'features',
    required: true,
    includeIfNull: false,
  )


  final List<AdminBrandFeatureUsage> features;



  @JsonKey(
    
    name: r'undeliveredMessages',
    required: true,
    includeIfNull: false,
  )


  final AdminBrandUsageUndeliveredMessages undeliveredMessages;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminBrandUsage &&
      other.weeks == weeks &&
      other.features == features &&
      other.undeliveredMessages == undeliveredMessages;

    @override
    int get hashCode =>
        weeks.hashCode +
        features.hashCode +
        undeliveredMessages.hashCode;

  factory AdminBrandUsage.fromJson(Map<String, dynamic> json) => _$AdminBrandUsageFromJson(json);

  Map<String, dynamic> toJson() => _$AdminBrandUsageToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

