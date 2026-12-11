// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_sale_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ProductSaleRequestCWProxy {
  ProductSaleRequest branchId(String branchId);

  ProductSaleRequest customerId(String? customerId);

  ProductSaleRequest sellerStaffId(String? sellerStaffId);

  ProductSaleRequest lines(List<ProductLineRequest> lines);

  ProductSaleRequest payments(List<CompletionPayment> payments);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductSaleRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductSaleRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  ProductSaleRequest call({
    String branchId,
    String? customerId,
    String? sellerStaffId,
    List<ProductLineRequest> lines,
    List<CompletionPayment> payments,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfProductSaleRequest.copyWith(...)` or call `instanceOfProductSaleRequest.copyWith.fieldName(value)` for a single field.
class _$ProductSaleRequestCWProxyImpl implements _$ProductSaleRequestCWProxy {
  const _$ProductSaleRequestCWProxyImpl(this._value);

  final ProductSaleRequest _value;

  @override
  ProductSaleRequest branchId(String branchId) => call(branchId: branchId);

  @override
  ProductSaleRequest customerId(String? customerId) =>
      call(customerId: customerId);

  @override
  ProductSaleRequest sellerStaffId(String? sellerStaffId) =>
      call(sellerStaffId: sellerStaffId);

  @override
  ProductSaleRequest lines(List<ProductLineRequest> lines) =>
      call(lines: lines);

  @override
  ProductSaleRequest payments(List<CompletionPayment> payments) =>
      call(payments: payments);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductSaleRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductSaleRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ProductSaleRequest call({
    Object? branchId = const $CopyWithPlaceholder(),
    Object? customerId = const $CopyWithPlaceholder(),
    Object? sellerStaffId = const $CopyWithPlaceholder(),
    Object? lines = const $CopyWithPlaceholder(),
    Object? payments = const $CopyWithPlaceholder(),
  }) {
    return ProductSaleRequest(
      branchId: branchId == const $CopyWithPlaceholder() || branchId == null
          ? _value.branchId
          // ignore: cast_nullable_to_non_nullable
          : branchId as String,
      customerId: customerId == const $CopyWithPlaceholder()
          ? _value.customerId
          // ignore: cast_nullable_to_non_nullable
          : customerId as String?,
      sellerStaffId: sellerStaffId == const $CopyWithPlaceholder()
          ? _value.sellerStaffId
          // ignore: cast_nullable_to_non_nullable
          : sellerStaffId as String?,
      lines: lines == const $CopyWithPlaceholder() || lines == null
          ? _value.lines
          // ignore: cast_nullable_to_non_nullable
          : lines as List<ProductLineRequest>,
      payments: payments == const $CopyWithPlaceholder() || payments == null
          ? _value.payments
          // ignore: cast_nullable_to_non_nullable
          : payments as List<CompletionPayment>,
    );
  }
}

extension $ProductSaleRequestCopyWith on ProductSaleRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfProductSaleRequest.copyWith(...)` or `instanceOfProductSaleRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ProductSaleRequestCWProxy get copyWith =>
      _$ProductSaleRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductSaleRequest _$ProductSaleRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ProductSaleRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['branchId', 'lines', 'payments']);
      final val = ProductSaleRequest(
        branchId: $checkedConvert('branchId', (v) => v as String),
        customerId: $checkedConvert('customerId', (v) => v as String?),
        sellerStaffId: $checkedConvert('sellerStaffId', (v) => v as String?),
        lines: $checkedConvert(
          'lines',
          (v) => (v as List<dynamic>)
              .map(
                (e) => ProductLineRequest.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
        payments: $checkedConvert(
          'payments',
          (v) => (v as List<dynamic>)
              .map((e) => CompletionPayment.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ProductSaleRequestToJson(ProductSaleRequest instance) =>
    <String, dynamic>{
      'branchId': instance.branchId,
      'customerId': instance.customerId,
      'sellerStaffId': instance.sellerStaffId,
      'lines': instance.lines.map((e) => e.toJson()).toList(),
      'payments': instance.payments.map((e) => e.toJson()).toList(),
    };
