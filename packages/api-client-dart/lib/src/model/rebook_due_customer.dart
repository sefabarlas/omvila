//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'rebook_due_customer.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RebookDueCustomer {
  /// Returns a new [RebookDueCustomer] instance.
  RebookDueCustomer({

    required  this.id,

    required  this.fullName,

    required  this.phone,

    required  this.visitCount,

    required  this.lastVisitOn,

    required  this.usualIntervalDays,

    required  this.overdueDays,

    required  this.lastServiceNames,

    required  this.lastStaffNames,
  });

      /// BrandCustomer kimliği
  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'fullName',
    required: true,
    includeIfNull: false,
  )


  final String fullName;



      /// E.164 telefon
  @JsonKey(
    
    name: r'phone',
    required: true,
    includeIfNull: false,
  )


  final String phone;



          // minimum: 0
  @JsonKey(
    
    name: r'visitCount',
    required: true,
    includeIfNull: false,
  )


  final int visitCount;



      /// Son tamamlanan ziyaretin günü (markanın saat diliminde)
  @JsonKey(
    
    name: r'lastVisitOn',
    required: true,
    includeIfNull: false,
  )
  @DateOnlyConverter()


  final DateTime lastVisitOn;



      /// Olağan aralık (gün); istemci haftaya yuvarlayıp \"6 haftada bir\" gösterir
          // minimum: 1
  @JsonKey(
    
    name: r'usualIntervalDays',
    required: true,
    includeIfNull: false,
  )


  final int usualIntervalDays;



      /// Geçen gün − olağan aralık (\"6 hafta gecikti\")
          // minimum: 1
  @JsonKey(
    
    name: r'overdueDays',
    required: true,
    includeIfNull: false,
  )


  final int overdueDays;



      /// Son ziyaretteki hizmetler, kalem sırasıyla
  @JsonKey(
    
    name: r'lastServiceNames',
    required: true,
    includeIfNull: false,
  )


  final List<String> lastServiceNames;



      /// Son ziyaretteki personel, kalem sırasıyla, tekrarsız
  @JsonKey(
    
    name: r'lastStaffNames',
    required: true,
    includeIfNull: false,
  )


  final List<String> lastStaffNames;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RebookDueCustomer &&
      other.id == id &&
      other.fullName == fullName &&
      other.phone == phone &&
      other.visitCount == visitCount &&
      other.lastVisitOn == lastVisitOn &&
      other.usualIntervalDays == usualIntervalDays &&
      other.overdueDays == overdueDays &&
      other.lastServiceNames == lastServiceNames &&
      other.lastStaffNames == lastStaffNames;

    @override
    int get hashCode =>
        id.hashCode +
        fullName.hashCode +
        phone.hashCode +
        visitCount.hashCode +
        lastVisitOn.hashCode +
        usualIntervalDays.hashCode +
        overdueDays.hashCode +
        lastServiceNames.hashCode +
        lastStaffNames.hashCode;

  factory RebookDueCustomer.fromJson(Map<String, dynamic> json) => _$RebookDueCustomerFromJson(json);

  Map<String, dynamic> toJson() => _$RebookDueCustomerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

