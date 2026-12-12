// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_sale_detail.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ProductSaleDetailCWProxy {
  ProductSaleDetail id(String id);

  ProductSaleDetail branchId(String branchId);

  ProductSaleDetail customer(CustomerRef? customer);

  ProductSaleDetail appointmentId(String? appointmentId);

  ProductSaleDetail sellerStaffId(String? sellerStaffId);

  ProductSaleDetail sellerName(String? sellerName);

  ProductSaleDetail soldUtc(DateTime soldUtc);

  ProductSaleDetail soldByName(String? soldByName);

  ProductSaleDetail total(Money total);

  ProductSaleDetail returnedAmount(Money? returnedAmount);

  ProductSaleDetail status(ProductSaleStatus status);

  ProductSaleDetail lines(List<ProductSaleLineView> lines);

  ProductSaleDetail payments(List<PaymentView> payments);

  ProductSaleDetail returns(List<ProductReturnView> returns);

  ProductSaleDetail version(String version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductSaleDetail(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductSaleDetail(...).copyWith(id: 12, name: "My name")
  /// ```
  ProductSaleDetail call({
    String id,
    String branchId,
    CustomerRef? customer,
    String? appointmentId,
    String? sellerStaffId,
    String? sellerName,
    DateTime soldUtc,
    String? soldByName,
    Money total,
    Money? returnedAmount,
    ProductSaleStatus status,
    List<ProductSaleLineView> lines,
    List<PaymentView> payments,
    List<ProductReturnView> returns,
    String version,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfProductSaleDetail.copyWith(...)` or call `instanceOfProductSaleDetail.copyWith.fieldName(value)` for a single field.
class _$ProductSaleDetailCWProxyImpl implements _$ProductSaleDetailCWProxy {
  const _$ProductSaleDetailCWProxyImpl(this._value);

  final ProductSaleDetail _value;

  @override
  ProductSaleDetail id(String id) => call(id: id);

  @override
  ProductSaleDetail branchId(String branchId) => call(branchId: branchId);

  @override
  ProductSaleDetail customer(CustomerRef? customer) => call(customer: customer);

  @override
  ProductSaleDetail appointmentId(String? appointmentId) =>
      call(appointmentId: appointmentId);

  @override
  ProductSaleDetail sellerStaffId(String? sellerStaffId) =>
      call(sellerStaffId: sellerStaffId);

  @override
  ProductSaleDetail sellerName(String? sellerName) =>
      call(sellerName: sellerName);

  @override
  ProductSaleDetail soldUtc(DateTime soldUtc) => call(soldUtc: soldUtc);

  @override
  ProductSaleDetail soldByName(String? soldByName) =>
      call(soldByName: soldByName);

  @override
  ProductSaleDetail total(Money total) => call(total: total);

  @override
  ProductSaleDetail returnedAmount(Money? returnedAmount) =>
      call(returnedAmount: returnedAmount);

  @override
  ProductSaleDetail status(ProductSaleStatus status) => call(status: status);

  @override
  ProductSaleDetail lines(List<ProductSaleLineView> lines) =>
      call(lines: lines);

  @override
  ProductSaleDetail payments(List<PaymentView> payments) =>
      call(payments: payments);

  @override
  ProductSaleDetail returns(List<ProductReturnView> returns) =>
      call(returns: returns);

  @override
  ProductSaleDetail version(String version) => call(version: version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductSaleDetail(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductSaleDetail(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ProductSaleDetail call({
    Object? id = const $CopyWithPlaceholder(),
    Object? branchId = const $CopyWithPlaceholder(),
    Object? customer = const $CopyWithPlaceholder(),
    Object? appointmentId = const $CopyWithPlaceholder(),
    Object? sellerStaffId = const $CopyWithPlaceholder(),
    Object? sellerName = const $CopyWithPlaceholder(),
    Object? soldUtc = const $CopyWithPlaceholder(),
    Object? soldByName = const $CopyWithPlaceholder(),
    Object? total = const $CopyWithPlaceholder(),
    Object? returnedAmount = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? lines = const $CopyWithPlaceholder(),
    Object? payments = const $CopyWithPlaceholder(),
    Object? returns = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return ProductSaleDetail(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      branchId: branchId == const $CopyWithPlaceholder() || branchId == null
          ? _value.branchId
          // ignore: cast_nullable_to_non_nullable
          : branchId as String,
      customer: customer == const $CopyWithPlaceholder()
          ? _value.customer
          // ignore: cast_nullable_to_non_nullable
          : customer as CustomerRef?,
      appointmentId: appointmentId == const $CopyWithPlaceholder()
          ? _value.appointmentId
          // ignore: cast_nullable_to_non_nullable
          : appointmentId as String?,
      sellerStaffId: sellerStaffId == const $CopyWithPlaceholder()
          ? _value.sellerStaffId
          // ignore: cast_nullable_to_non_nullable
          : sellerStaffId as String?,
      sellerName: sellerName == const $CopyWithPlaceholder()
          ? _value.sellerName
          // ignore: cast_nullable_to_non_nullable
          : sellerName as String?,
      soldUtc: soldUtc == const $CopyWithPlaceholder() || soldUtc == null
          ? _value.soldUtc
          // ignore: cast_nullable_to_non_nullable
          : soldUtc as DateTime,
      soldByName: soldByName == const $CopyWithPlaceholder()
          ? _value.soldByName
          // ignore: cast_nullable_to_non_nullable
          : soldByName as String?,
      total: total == const $CopyWithPlaceholder() || total == null
          ? _value.total
          // ignore: cast_nullable_to_non_nullable
          : total as Money,
      returnedAmount: returnedAmount == const $CopyWithPlaceholder()
          ? _value.returnedAmount
          // ignore: cast_nullable_to_non_nullable
          : returnedAmount as Money?,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as ProductSaleStatus,
      lines: lines == const $CopyWithPlaceholder() || lines == null
          ? _value.lines
          // ignore: cast_nullable_to_non_nullable
          : lines as List<ProductSaleLineView>,
      payments: payments == const $CopyWithPlaceholder() || payments == null
          ? _value.payments
          // ignore: cast_nullable_to_non_nullable
          : payments as List<PaymentView>,
      returns: returns == const $CopyWithPlaceholder() || returns == null
          ? _value.returns
          // ignore: cast_nullable_to_non_nullable
          : returns as List<ProductReturnView>,
      version: version == const $CopyWithPlaceholder() || version == null
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
    );
  }
}

extension $ProductSaleDetailCopyWith on ProductSaleDetail {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfProductSaleDetail.copyWith(...)` or `instanceOfProductSaleDetail.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ProductSaleDetailCWProxy get copyWith =>
      _$ProductSaleDetailCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductSaleDetail _$ProductSaleDetailFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ProductSaleDetail', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'branchId',
      'soldUtc',
      'total',
      'status',
      'lines',
      'payments',
      'returns',
      'version',
    ],
  );
  final val = ProductSaleDetail(
    id: $checkedConvert('id', (v) => v as String),
    branchId: $checkedConvert('branchId', (v) => v as String),
    customer: $checkedConvert(
      'customer',
      (v) => v == null ? null : CustomerRef.fromJson(v as Map<String, dynamic>),
    ),
    appointmentId: $checkedConvert('appointmentId', (v) => v as String?),
    sellerStaffId: $checkedConvert('sellerStaffId', (v) => v as String?),
    sellerName: $checkedConvert('sellerName', (v) => v as String?),
    soldUtc: $checkedConvert('soldUtc', (v) => DateTime.parse(v as String)),
    soldByName: $checkedConvert('soldByName', (v) => v as String?),
    total: $checkedConvert(
      'total',
      (v) => Money.fromJson(v as Map<String, dynamic>),
    ),
    returnedAmount: $checkedConvert(
      'returnedAmount',
      (v) => v == null ? null : Money.fromJson(v as Map<String, dynamic>),
    ),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$ProductSaleStatusEnumMap,
        v,
        unknownValue: ProductSaleStatus.unknownDefaultOpenApi,
      ),
    ),
    lines: $checkedConvert(
      'lines',
      (v) => (v as List<dynamic>)
          .map((e) => ProductSaleLineView.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    payments: $checkedConvert(
      'payments',
      (v) => (v as List<dynamic>)
          .map((e) => PaymentView.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    returns: $checkedConvert(
      'returns',
      (v) => (v as List<dynamic>)
          .map((e) => ProductReturnView.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    version: $checkedConvert('version', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$ProductSaleDetailToJson(ProductSaleDetail instance) =>
    <String, dynamic>{
      'id': instance.id,
      'branchId': instance.branchId,
      'customer': ?instance.customer?.toJson(),
      'appointmentId': ?instance.appointmentId,
      'sellerStaffId': ?instance.sellerStaffId,
      'sellerName': ?instance.sellerName,
      'soldUtc': instance.soldUtc.toIso8601String(),
      'soldByName': ?instance.soldByName,
      'total': instance.total.toJson(),
      'returnedAmount': ?instance.returnedAmount?.toJson(),
      'status': _$ProductSaleStatusEnumMap[instance.status]!,
      'lines': instance.lines.map((e) => e.toJson()).toList(),
      'payments': instance.payments.map((e) => e.toJson()).toList(),
      'returns': instance.returns.map((e) => e.toJson()).toList(),
      'version': instance.version,
    };

const _$ProductSaleStatusEnumMap = {
  ProductSaleStatus.recorded: 'Recorded',
  ProductSaleStatus.partiallyReturned: 'PartiallyReturned',
  ProductSaleStatus.returned: 'Returned',
  ProductSaleStatus.unknownDefaultOpenApi: 'unknown_default_open_api',
};
