//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'my_profile_update.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MyProfileUpdate {
  /// Returns a new [MyProfileUpdate] instance.
  MyProfileUpdate({

     this.fullName,

     this.title,
  });

      /// Kurallar ownerFullName ile aynı (T-130); sunucu kırpar ve boşlukları teke indirir. Hata errors.fullName.
  @JsonKey(
    
    name: r'fullName',
    required: false,
    includeIfNull: false,
  )


  final String? fullName;



  @JsonKey(
    
    name: r'title',
    required: false,
    includeIfNull: true,
  )


  final String? title;





    @override
    bool operator ==(Object other) => identical(this, other) || other is MyProfileUpdate &&
      other.fullName == fullName &&
      other.title == title;

    @override
    int get hashCode =>
        fullName.hashCode +
        (title == null ? 0 : title.hashCode);

  factory MyProfileUpdate.fromJson(Map<String, dynamic> json) => _$MyProfileUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$MyProfileUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

