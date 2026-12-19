//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/message_channel.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'me_message_channel_update.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MeMessageChannelUpdate {
  /// Returns a new [MeMessageChannelUpdate] instance.
  MeMessageChannelUpdate({

    required  this.brandId,

    required  this.channel,
  });

  @JsonKey(
    
    name: r'brandId',
    required: true,
    includeIfNull: false,
  )


  final String brandId;



  @JsonKey(
    
    name: r'channel',
    required: true,
    includeIfNull: false,
  unknownEnumValue: MessageChannel.unknownDefaultOpenApi,
  )


  final MessageChannel channel;





    @override
    bool operator ==(Object other) => identical(this, other) || other is MeMessageChannelUpdate &&
      other.brandId == brandId &&
      other.channel == channel;

    @override
    int get hashCode =>
        brandId.hashCode +
        channel.hashCode;

  factory MeMessageChannelUpdate.fromJson(Map<String, dynamic> json) => _$MeMessageChannelUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$MeMessageChannelUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

