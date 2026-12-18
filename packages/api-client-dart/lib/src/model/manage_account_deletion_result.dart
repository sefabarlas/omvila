//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'manage_account_deletion_result.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ManageAccountDeletionResult {
  /// Returns a new [ManageAccountDeletionResult] instance.
  ManageAccountDeletionResult({

    required  this.deletedUtc,
  });

  @JsonKey(
    
    name: r'deletedUtc',
    required: true,
    includeIfNull: false,
  )


  final DateTime deletedUtc;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ManageAccountDeletionResult &&
      other.deletedUtc == deletedUtc;

    @override
    int get hashCode =>
        deletedUtc.hashCode;

  factory ManageAccountDeletionResult.fromJson(Map<String, dynamic> json) => _$ManageAccountDeletionResultFromJson(json);

  Map<String, dynamic> toJson() => _$ManageAccountDeletionResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

