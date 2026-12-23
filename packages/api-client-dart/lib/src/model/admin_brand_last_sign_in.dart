//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'admin_brand_last_sign_in.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminBrandLastSignIn {
  /// Returns a new [AdminBrandLastSignIn] instance.
  AdminBrandLastSignIn({

    required  this.signedInUtc,

    required  this.fullName,
  });

      /// Giriş anı
  @JsonKey(
    
    name: r'signedInUtc',
    required: true,
    includeIfNull: false,
  )


  final DateTime signedInUtc;



      /// Giren kullanıcı
  @JsonKey(
    
    name: r'fullName',
    required: true,
    includeIfNull: false,
  )


  final String fullName;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminBrandLastSignIn &&
      other.signedInUtc == signedInUtc &&
      other.fullName == fullName;

    @override
    int get hashCode =>
        signedInUtc.hashCode +
        fullName.hashCode;

  factory AdminBrandLastSignIn.fromJson(Map<String, dynamic> json) => _$AdminBrandLastSignInFromJson(json);

  Map<String, dynamic> toJson() => _$AdminBrandLastSignInToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

