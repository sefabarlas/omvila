//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'brand_closure_terms.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BrandClosureTerms {
  /// Returns a new [BrandClosureTerms] instance.
  BrandClosureTerms({

    required  this.archiveAfterDays,
  });

      /// Kapatılınca verilerin salt okunur kaldığı gün sayısı (CancelledArchiveDays; \"Veriler 30 gün salt okunur kalır\")
          // minimum: 1
  @JsonKey(
    
    name: r'archiveAfterDays',
    required: true,
    includeIfNull: false,
  )


  final int archiveAfterDays;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BrandClosureTerms &&
      other.archiveAfterDays == archiveAfterDays;

    @override
    int get hashCode =>
        archiveAfterDays.hashCode;

  factory BrandClosureTerms.fromJson(Map<String, dynamic> json) => _$BrandClosureTermsFromJson(json);

  Map<String, dynamic> toJson() => _$BrandClosureTermsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

