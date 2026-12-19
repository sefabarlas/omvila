//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/admin_app_version_policy.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'admin_app_version_policy_list.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminAppVersionPolicyList {
  /// Returns a new [AdminAppVersionPolicyList] instance.
  AdminAppVersionPolicyList({

    required  this.items,

    required  this.deviceWindowDays,
  });

      /// Uygulama, sonra platform sırasıyla
  @JsonKey(
    
    name: r'items',
    required: true,
    includeIfNull: false,
  )


  final List<AdminAppVersionPolicy> items;



      /// Cihaz sayımının penceresi (gün; yapılandırmadan)
          // minimum: 1
  @JsonKey(
    
    name: r'deviceWindowDays',
    required: true,
    includeIfNull: false,
  )


  final int deviceWindowDays;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminAppVersionPolicyList &&
      other.items == items &&
      other.deviceWindowDays == deviceWindowDays;

    @override
    int get hashCode =>
        items.hashCode +
        deviceWindowDays.hashCode;

  factory AdminAppVersionPolicyList.fromJson(Map<String, dynamic> json) => _$AdminAppVersionPolicyListFromJson(json);

  Map<String, dynamic> toJson() => _$AdminAppVersionPolicyListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

