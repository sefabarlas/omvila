//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'message_channels.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MessageChannels {
  /// Returns a new [MessageChannels] instance.
  MessageChannels({

    required  this.whatsAppEnabled,

    required  this.smsEnabled,
  });

      /// Randevu ve kapora mesajları WhatsApp'tan gider
  @JsonKey(
    
    name: r'whatsAppEnabled',
    required: true,
    includeIfNull: false,
  )


  final bool whatsAppEnabled;



      /// SMS gönderimi açık
  @JsonKey(
    
    name: r'smsEnabled',
    required: true,
    includeIfNull: false,
  )


  final bool smsEnabled;





    @override
    bool operator ==(Object other) => identical(this, other) || other is MessageChannels &&
      other.whatsAppEnabled == whatsAppEnabled &&
      other.smsEnabled == smsEnabled;

    @override
    int get hashCode =>
        whatsAppEnabled.hashCode +
        smsEnabled.hashCode;

  factory MessageChannels.fromJson(Map<String, dynamic> json) => _$MessageChannelsFromJson(json);

  Map<String, dynamic> toJson() => _$MessageChannelsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

