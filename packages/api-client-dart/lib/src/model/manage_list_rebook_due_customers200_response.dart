//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/rebook_due_customer.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'manage_list_rebook_due_customers200_response.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ManageListRebookDueCustomers200Response {
  /// Returns a new [ManageListRebookDueCustomers200Response] instance.
  ManageListRebookDueCustomers200Response({

    required  this.items,

    required  this.nextCursor,

    required  this.total,
  });

  @JsonKey(
    
    name: r'items',
    required: true,
    includeIfNull: false,
  )


  final List<RebookDueCustomer> items;



  @JsonKey(
    
    name: r'nextCursor',
    required: true,
    includeIfNull: true,
  )


  final String? nextCursor;



      /// Listedeki müşteri sayısı (\"6 müşterinin tekrar zamanı geldi\")
          // minimum: 0
  @JsonKey(
    
    name: r'total',
    required: true,
    includeIfNull: false,
  )


  final int total;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ManageListRebookDueCustomers200Response &&
      other.items == items &&
      other.nextCursor == nextCursor &&
      other.total == total;

    @override
    int get hashCode =>
        items.hashCode +
        (nextCursor == null ? 0 : nextCursor.hashCode) +
        total.hashCode;

  factory ManageListRebookDueCustomers200Response.fromJson(Map<String, dynamic> json) => _$ManageListRebookDueCustomers200ResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ManageListRebookDueCustomers200ResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

