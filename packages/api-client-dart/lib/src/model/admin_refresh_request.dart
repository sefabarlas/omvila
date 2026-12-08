//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'admin_refresh_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminRefreshRequest {
  /// Returns a new [AdminRefreshRequest] instance.
  AdminRefreshRequest({

     this.refreshToken,
  });

      /// Kullanılmıyor; yok sayılır
  @Deprecated('refreshToken has been deprecated')
  @JsonKey(
    
    name: r'refreshToken',
    required: false,
    includeIfNull: false,
  )


  final String? refreshToken;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminRefreshRequest &&
      other.refreshToken == refreshToken;

    @override
    int get hashCode =>
        refreshToken.hashCode;

  factory AdminRefreshRequest.fromJson(Map<String, dynamic> json) => _$AdminRefreshRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AdminRefreshRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

