//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/membership_role.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'admin_brand_session.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminBrandSession {
  /// Returns a new [AdminBrandSession] instance.
  AdminBrandSession({

    required  this.id,

    required  this.fullName,

    required  this.role,

    required  this.client,

    required  this.signedInUtc,

    required  this.lastActiveUtc,

    required  this.closedUtc,
  });

      /// Oturum
  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



      /// Kullanıcı
  @JsonKey(
    
    name: r'fullName',
    required: true,
    includeIfNull: false,
  )


  final String fullName;



  @JsonKey(
    
    name: r'role',
    required: true,
    includeIfNull: false,
  unknownEnumValue: MembershipRole.unknownDefaultOpenApi,
  )


  final MembershipRole role;



      /// Salon paneli (web) veya OMVILA İşletme
  @JsonKey(
    
    name: r'client',
    required: true,
    includeIfNull: false,
  unknownEnumValue: AdminBrandSessionClientEnum.unknownDefaultOpenApi,
  )


  final AdminBrandSessionClientEnum client;



      /// Giriş
  @JsonKey(
    
    name: r'signedInUtc',
    required: true,
    includeIfNull: false,
  )


  final DateTime signedInUtc;



      /// Son etkinlik (son jeton yenileme)
  @JsonKey(
    
    name: r'lastActiveUtc',
    required: true,
    includeIfNull: false,
  )


  final DateTime lastActiveUtc;



      /// Kapanış; oturum açıksa null
  @JsonKey(
    
    name: r'closedUtc',
    required: true,
    includeIfNull: true,
  )


  final DateTime? closedUtc;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminBrandSession &&
      other.id == id &&
      other.fullName == fullName &&
      other.role == role &&
      other.client == client &&
      other.signedInUtc == signedInUtc &&
      other.lastActiveUtc == lastActiveUtc &&
      other.closedUtc == closedUtc;

    @override
    int get hashCode =>
        id.hashCode +
        fullName.hashCode +
        role.hashCode +
        client.hashCode +
        signedInUtc.hashCode +
        lastActiveUtc.hashCode +
        (closedUtc == null ? 0 : closedUtc.hashCode);

  factory AdminBrandSession.fromJson(Map<String, dynamic> json) => _$AdminBrandSessionFromJson(json);

  Map<String, dynamic> toJson() => _$AdminBrandSessionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// Salon paneli (web) veya OMVILA İşletme
enum AdminBrandSessionClientEnum {
@JsonValue(r'Web')
web(r'Web'),
@JsonValue(r'BusinessApp')
businessApp(r'BusinessApp'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const AdminBrandSessionClientEnum(this.value);

final String value;

@override
String toString() => value;
}


