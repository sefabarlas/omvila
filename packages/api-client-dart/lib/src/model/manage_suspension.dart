//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'manage_suspension.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ManageSuspension {
  /// Returns a new [ManageSuspension] instance.
  ManageSuspension({

    required  this.suspendedUtc,

     this.messageToBrand,
  });

      /// Askıya alındığı an
  @JsonKey(
    
    name: r'suspendedUtc',
    required: true,
    includeIfNull: false,
  )


  final DateTime suspendedUtc;



      /// \"OMVILA'nın notu\". Yalnız Owner rolüne döner; diğer rollerde alan yoktur.
  @JsonKey(
    
    name: r'messageToBrand',
    required: false,
    includeIfNull: false,
  )


  final String? messageToBrand;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ManageSuspension &&
      other.suspendedUtc == suspendedUtc &&
      other.messageToBrand == messageToBrand;

    @override
    int get hashCode =>
        suspendedUtc.hashCode +
        messageToBrand.hashCode;

  factory ManageSuspension.fromJson(Map<String, dynamic> json) => _$ManageSuspensionFromJson(json);

  Map<String, dynamic> toJson() => _$ManageSuspensionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

