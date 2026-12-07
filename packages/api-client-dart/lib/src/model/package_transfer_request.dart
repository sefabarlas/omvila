//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'package_transfer_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PackageTransferRequest {
  /// Returns a new [PackageTransferRequest] instance.
  PackageTransferRequest({

    required  this.toBrandCustomerId,
  });

      /// \"Devralacak müşteri\"; aynı işletmenin başka bir müşterisi
  @JsonKey(
    
    name: r'toBrandCustomerId',
    required: true,
    includeIfNull: false,
  )


  final String toBrandCustomerId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PackageTransferRequest &&
      other.toBrandCustomerId == toBrandCustomerId;

    @override
    int get hashCode =>
        toBrandCustomerId.hashCode;

  factory PackageTransferRequest.fromJson(Map<String, dynamic> json) => _$PackageTransferRequestFromJson(json);

  Map<String, dynamic> toJson() => _$PackageTransferRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

