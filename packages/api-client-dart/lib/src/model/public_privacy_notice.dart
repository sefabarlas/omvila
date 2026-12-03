//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'public_privacy_notice.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PublicPrivacyNotice {
  /// Returns a new [PublicPrivacyNotice] instance.
  PublicPrivacyNotice({

    required  this.brandName,

    required  this.version,

    required  this.updatedOn,

    required  this.text,
  });

  @JsonKey(
    
    name: r'brandName',
    required: true,
    includeIfNull: false,
  )


  final String brandName;



      /// Standart metinde metnin sürümü, salonun metninde \"salon-\" + son güncelleme günü
  @JsonKey(
    
    name: r'version',
    required: true,
    includeIfNull: false,
  )


  final String version;



      /// \"Son güncelleme\"
  @JsonKey(
    
    name: r'updatedOn',
    required: true,
    includeIfNull: false,
  )
  @DateOnlyConverter()


  final DateTime updatedOn;



      /// Düz metin; paragraflar boş satırla ayrılır
  @JsonKey(
    
    name: r'text',
    required: true,
    includeIfNull: false,
  )


  final String text;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PublicPrivacyNotice &&
      other.brandName == brandName &&
      other.version == version &&
      other.updatedOn == updatedOn &&
      other.text == text;

    @override
    int get hashCode =>
        brandName.hashCode +
        version.hashCode +
        updatedOn.hashCode +
        text.hashCode;

  factory PublicPrivacyNotice.fromJson(Map<String, dynamic> json) => _$PublicPrivacyNoticeFromJson(json);

  Map<String, dynamic> toJson() => _$PublicPrivacyNoticeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

