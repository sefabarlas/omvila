//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/gift_voucher_summary.dart';
import 'package:omvila_api/src/model/gift_voucher_list_summary.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'gift_voucher_page.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GiftVoucherPage {
  /// Returns a new [GiftVoucherPage] instance.
  GiftVoucherPage({

    required  this.items,

    required  this.nextCursor,

    required  this.summary,
  });

  @JsonKey(
    
    name: r'items',
    required: true,
    includeIfNull: false,
  )


  final List<GiftVoucherSummary> items;



  @JsonKey(
    
    name: r'nextCursor',
    required: true,
    includeIfNull: true,
  )


  final String? nextCursor;



  @JsonKey(
    
    name: r'summary',
    required: true,
    includeIfNull: false,
  )


  final GiftVoucherListSummary summary;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GiftVoucherPage &&
      other.items == items &&
      other.nextCursor == nextCursor &&
      other.summary == summary;

    @override
    int get hashCode =>
        items.hashCode +
        (nextCursor == null ? 0 : nextCursor.hashCode) +
        summary.hashCode;

  factory GiftVoucherPage.fromJson(Map<String, dynamic> json) => _$GiftVoucherPageFromJson(json);

  Map<String, dynamic> toJson() => _$GiftVoucherPageToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

