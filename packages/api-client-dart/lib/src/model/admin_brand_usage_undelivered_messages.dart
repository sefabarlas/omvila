//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/admin_undelivered_message_group.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'admin_brand_usage_undelivered_messages.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminBrandUsageUndeliveredMessages {
  /// Returns a new [AdminBrandUsageUndeliveredMessages] instance.
  AdminBrandUsageUndeliveredMessages({

    required  this.attemptedCount,

    required  this.undeliveredCount,

    required  this.reasons,
  });

      /// Denenen mesaj (iletilemeyenler dahil)
          // minimum: 0
  @JsonKey(
    
    name: r'attemptedCount',
    required: true,
    includeIfNull: false,
  )


  final int attemptedCount;



      /// İletilemeyen mesaj
          // minimum: 0
  @JsonKey(
    
    name: r'undeliveredCount',
    required: true,
    includeIfNull: false,
  )


  final int undeliveredCount;



      /// Neden ve kanala göre, sayısı çoktan aza
  @JsonKey(
    
    name: r'reasons',
    required: true,
    includeIfNull: false,
  )


  final List<AdminUndeliveredMessageGroup> reasons;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminBrandUsageUndeliveredMessages &&
      other.attemptedCount == attemptedCount &&
      other.undeliveredCount == undeliveredCount &&
      other.reasons == reasons;

    @override
    int get hashCode =>
        attemptedCount.hashCode +
        undeliveredCount.hashCode +
        reasons.hashCode;

  factory AdminBrandUsageUndeliveredMessages.fromJson(Map<String, dynamic> json) => _$AdminBrandUsageUndeliveredMessagesFromJson(json);

  Map<String, dynamic> toJson() => _$AdminBrandUsageUndeliveredMessagesToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

