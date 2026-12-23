//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/hint_key.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'manage_session_user.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ManageSessionUser {
  /// Returns a new [ManageSessionUser] instance.
  ManageSessionUser({

    required  this.id,

    required  this.fullName,

    required  this.phoneMasked,

     this.seenHints,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'fullName',
    required: true,
    includeIfNull: false,
  )


  final String fullName;



  @JsonKey(
    
    name: r'phoneMasked',
    required: true,
    includeIfNull: false,
  )


  final String phoneMasked;



      /// Kullanıcının kapattığı ilk giriş ipuçları (manageMarkHintSeen). Kullanıcıya bağlıdır, markadan bağımsızdır; listede olan ipucu işletme uygulamasında bir daha gösterilmez. Sunucu her zaman yazar; alan yoksa (eski sunucu) istemci boş kabul eder. 
  @JsonKey(
    
    name: r'seenHints',
    required: false,
    includeIfNull: false,
  unknownEnumValue: HintKey.unknownDefaultOpenApi,
  )


  final List<HintKey>? seenHints;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ManageSessionUser &&
      other.id == id &&
      other.fullName == fullName &&
      other.phoneMasked == phoneMasked &&
      other.seenHints == seenHints;

    @override
    int get hashCode =>
        id.hashCode +
        fullName.hashCode +
        phoneMasked.hashCode +
        seenHints.hashCode;

  factory ManageSessionUser.fromJson(Map<String, dynamic> json) => _$ManageSessionUserFromJson(json);

  Map<String, dynamic> toJson() => _$ManageSessionUserToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

