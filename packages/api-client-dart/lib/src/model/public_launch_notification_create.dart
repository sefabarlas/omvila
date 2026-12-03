//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'public_launch_notification_create.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PublicLaunchNotificationCreate {
  /// Returns a new [PublicLaunchNotificationCreate] instance.
  PublicLaunchNotificationCreate({

    required  this.email,

    required  this.consent,
  });

      /// \"E-posta adresiniz\"
  @JsonKey(
    
    name: r'email',
    required: true,
    includeIfNull: false,
  )


  final String email;



      /// \"Açılış duyurusu için e-posta almayı kabul ediyorum.\" onay kutusu; true olmalıdır
  @JsonKey(
    
    name: r'consent',
    required: true,
    includeIfNull: false,
  )


  final bool consent;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PublicLaunchNotificationCreate &&
      other.email == email &&
      other.consent == consent;

    @override
    int get hashCode =>
        email.hashCode +
        consent.hashCode;

  factory PublicLaunchNotificationCreate.fromJson(Map<String, dynamic> json) => _$PublicLaunchNotificationCreateFromJson(json);

  Map<String, dynamic> toJson() => _$PublicLaunchNotificationCreateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

