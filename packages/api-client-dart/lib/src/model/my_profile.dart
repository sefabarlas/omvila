//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'my_profile.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MyProfile {
  /// Returns a new [MyProfile] instance.
  MyProfile({

    required  this.staffId,

    required  this.fullName,

     this.title,

     this.photoUrl,

    required  this.phone,

    required  this.canEditTitle,

    required  this.version,
  });

  @JsonKey(
    
    name: r'staffId',
    required: true,
    includeIfNull: false,
  )


  final String staffId;



  @JsonKey(
    
    name: r'fullName',
    required: true,
    includeIfNull: false,
  )


  final String fullName;



  @JsonKey(
    
    name: r'title',
    required: false,
    includeIfNull: false,
  )


  final String? title;



      /// publicGetStaffPhoto adresi; yoksa baş harfler gösterilir.
  @JsonKey(
    
    name: r'photoUrl',
    required: false,
    includeIfNull: false,
  )


  final String? photoUrl;



      /// E.164 telefon
  @JsonKey(
    
    name: r'phone',
    required: true,
    includeIfNull: false,
  )


  final String phone;



      /// Kullanıcıda staff.manage var mı; yoksa Unvan salt okunur.
  @JsonKey(
    
    name: r'canEditTitle',
    required: true,
    includeIfNull: false,
  )


  final bool canEditTitle;



      /// Kaynak sürümü (ETag ile aynı değer)
  @JsonKey(
    
    name: r'version',
    required: true,
    includeIfNull: false,
  )


  final String version;





    @override
    bool operator ==(Object other) => identical(this, other) || other is MyProfile &&
      other.staffId == staffId &&
      other.fullName == fullName &&
      other.title == title &&
      other.photoUrl == photoUrl &&
      other.phone == phone &&
      other.canEditTitle == canEditTitle &&
      other.version == version;

    @override
    int get hashCode =>
        staffId.hashCode +
        fullName.hashCode +
        (title == null ? 0 : title.hashCode) +
        (photoUrl == null ? 0 : photoUrl.hashCode) +
        phone.hashCode +
        canEditTitle.hashCode +
        version.hashCode;

  factory MyProfile.fromJson(Map<String, dynamic> json) => _$MyProfileFromJson(json);

  Map<String, dynamic> toJson() => _$MyProfileToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

