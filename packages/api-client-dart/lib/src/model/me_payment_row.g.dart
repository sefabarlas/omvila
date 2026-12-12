// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_payment_row.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MePaymentRowCWProxy {
  MePaymentRow id(String id);

  MePaymentRow kind(MePaymentKind kind);

  MePaymentRow status(MePaymentStatus status);

  MePaymentRow brand(MeBrandRef brand);

  MePaymentRow amount(Money amount);

  MePaymentRow method(PaymentMethod method);

  MePaymentRow occurredUtc(DateTime occurredUtc);

  MePaymentRow timeZone(String timeZone);

  MePaymentRow refundedAmount(Money? refundedAmount);

  MePaymentRow appointmentId(String? appointmentId);

  MePaymentRow appointmentStartUtc(DateTime? appointmentStartUtc);

  MePaymentRow serviceNames(List<String>? serviceNames);

  MePaymentRow packageName(String? packageName);

  MePaymentRow packageSessionCount(int? packageSessionCount);

  MePaymentRow productSummary(String? productSummary);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MePaymentRow(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MePaymentRow(...).copyWith(id: 12, name: "My name")
  /// ```
  MePaymentRow call({
    String id,
    MePaymentKind kind,
    MePaymentStatus status,
    MeBrandRef brand,
    Money amount,
    PaymentMethod method,
    DateTime occurredUtc,
    String timeZone,
    Money? refundedAmount,
    String? appointmentId,
    DateTime? appointmentStartUtc,
    List<String>? serviceNames,
    String? packageName,
    int? packageSessionCount,
    String? productSummary,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMePaymentRow.copyWith(...)` or call `instanceOfMePaymentRow.copyWith.fieldName(value)` for a single field.
class _$MePaymentRowCWProxyImpl implements _$MePaymentRowCWProxy {
  const _$MePaymentRowCWProxyImpl(this._value);

  final MePaymentRow _value;

  @override
  MePaymentRow id(String id) => call(id: id);

  @override
  MePaymentRow kind(MePaymentKind kind) => call(kind: kind);

  @override
  MePaymentRow status(MePaymentStatus status) => call(status: status);

  @override
  MePaymentRow brand(MeBrandRef brand) => call(brand: brand);

  @override
  MePaymentRow amount(Money amount) => call(amount: amount);

  @override
  MePaymentRow method(PaymentMethod method) => call(method: method);

  @override
  MePaymentRow occurredUtc(DateTime occurredUtc) =>
      call(occurredUtc: occurredUtc);

  @override
  MePaymentRow timeZone(String timeZone) => call(timeZone: timeZone);

  @override
  MePaymentRow refundedAmount(Money? refundedAmount) =>
      call(refundedAmount: refundedAmount);

  @override
  MePaymentRow appointmentId(String? appointmentId) =>
      call(appointmentId: appointmentId);

  @override
  MePaymentRow appointmentStartUtc(DateTime? appointmentStartUtc) =>
      call(appointmentStartUtc: appointmentStartUtc);

  @override
  MePaymentRow serviceNames(List<String>? serviceNames) =>
      call(serviceNames: serviceNames);

  @override
  MePaymentRow packageName(String? packageName) =>
      call(packageName: packageName);

  @override
  MePaymentRow packageSessionCount(int? packageSessionCount) =>
      call(packageSessionCount: packageSessionCount);

  @override
  MePaymentRow productSummary(String? productSummary) =>
      call(productSummary: productSummary);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MePaymentRow(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MePaymentRow(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MePaymentRow call({
    Object? id = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? brand = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
    Object? method = const $CopyWithPlaceholder(),
    Object? occurredUtc = const $CopyWithPlaceholder(),
    Object? timeZone = const $CopyWithPlaceholder(),
    Object? refundedAmount = const $CopyWithPlaceholder(),
    Object? appointmentId = const $CopyWithPlaceholder(),
    Object? appointmentStartUtc = const $CopyWithPlaceholder(),
    Object? serviceNames = const $CopyWithPlaceholder(),
    Object? packageName = const $CopyWithPlaceholder(),
    Object? packageSessionCount = const $CopyWithPlaceholder(),
    Object? productSummary = const $CopyWithPlaceholder(),
  }) {
    return MePaymentRow(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      kind: kind == const $CopyWithPlaceholder() || kind == null
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as MePaymentKind,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as MePaymentStatus,
      brand: brand == const $CopyWithPlaceholder() || brand == null
          ? _value.brand
          // ignore: cast_nullable_to_non_nullable
          : brand as MeBrandRef,
      amount: amount == const $CopyWithPlaceholder() || amount == null
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as Money,
      method: method == const $CopyWithPlaceholder() || method == null
          ? _value.method
          // ignore: cast_nullable_to_non_nullable
          : method as PaymentMethod,
      occurredUtc:
          occurredUtc == const $CopyWithPlaceholder() || occurredUtc == null
          ? _value.occurredUtc
          // ignore: cast_nullable_to_non_nullable
          : occurredUtc as DateTime,
      timeZone: timeZone == const $CopyWithPlaceholder() || timeZone == null
          ? _value.timeZone
          // ignore: cast_nullable_to_non_nullable
          : timeZone as String,
      refundedAmount: refundedAmount == const $CopyWithPlaceholder()
          ? _value.refundedAmount
          // ignore: cast_nullable_to_non_nullable
          : refundedAmount as Money?,
      appointmentId: appointmentId == const $CopyWithPlaceholder()
          ? _value.appointmentId
          // ignore: cast_nullable_to_non_nullable
          : appointmentId as String?,
      appointmentStartUtc: appointmentStartUtc == const $CopyWithPlaceholder()
          ? _value.appointmentStartUtc
          // ignore: cast_nullable_to_non_nullable
          : appointmentStartUtc as DateTime?,
      serviceNames: serviceNames == const $CopyWithPlaceholder()
          ? _value.serviceNames
          // ignore: cast_nullable_to_non_nullable
          : serviceNames as List<String>?,
      packageName: packageName == const $CopyWithPlaceholder()
          ? _value.packageName
          // ignore: cast_nullable_to_non_nullable
          : packageName as String?,
      packageSessionCount: packageSessionCount == const $CopyWithPlaceholder()
          ? _value.packageSessionCount
          // ignore: cast_nullable_to_non_nullable
          : packageSessionCount as int?,
      productSummary: productSummary == const $CopyWithPlaceholder()
          ? _value.productSummary
          // ignore: cast_nullable_to_non_nullable
          : productSummary as String?,
    );
  }
}

extension $MePaymentRowCopyWith on MePaymentRow {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMePaymentRow.copyWith(...)` or `instanceOfMePaymentRow.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MePaymentRowCWProxy get copyWith => _$MePaymentRowCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MePaymentRow _$MePaymentRowFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MePaymentRow', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'kind',
          'status',
          'brand',
          'amount',
          'method',
          'occurredUtc',
          'timeZone',
        ],
      );
      final val = MePaymentRow(
        id: $checkedConvert('id', (v) => v as String),
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecode(
            _$MePaymentKindEnumMap,
            v,
            unknownValue: MePaymentKind.unknownDefaultOpenApi,
          ),
        ),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(
            _$MePaymentStatusEnumMap,
            v,
            unknownValue: MePaymentStatus.unknownDefaultOpenApi,
          ),
        ),
        brand: $checkedConvert(
          'brand',
          (v) => MeBrandRef.fromJson(v as Map<String, dynamic>),
        ),
        amount: $checkedConvert(
          'amount',
          (v) => Money.fromJson(v as Map<String, dynamic>),
        ),
        method: $checkedConvert(
          'method',
          (v) => $enumDecode(
            _$PaymentMethodEnumMap,
            v,
            unknownValue: PaymentMethod.unknownDefaultOpenApi,
          ),
        ),
        occurredUtc: $checkedConvert(
          'occurredUtc',
          (v) => DateTime.parse(v as String),
        ),
        timeZone: $checkedConvert('timeZone', (v) => v as String),
        refundedAmount: $checkedConvert(
          'refundedAmount',
          (v) => v == null ? null : Money.fromJson(v as Map<String, dynamic>),
        ),
        appointmentId: $checkedConvert('appointmentId', (v) => v as String?),
        appointmentStartUtc: $checkedConvert(
          'appointmentStartUtc',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        serviceNames: $checkedConvert(
          'serviceNames',
          (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
        ),
        packageName: $checkedConvert('packageName', (v) => v as String?),
        packageSessionCount: $checkedConvert(
          'packageSessionCount',
          (v) => (v as num?)?.toInt(),
        ),
        productSummary: $checkedConvert('productSummary', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$MePaymentRowToJson(MePaymentRow instance) =>
    <String, dynamic>{
      'id': instance.id,
      'kind': _$MePaymentKindEnumMap[instance.kind]!,
      'status': _$MePaymentStatusEnumMap[instance.status]!,
      'brand': instance.brand.toJson(),
      'amount': instance.amount.toJson(),
      'method': _$PaymentMethodEnumMap[instance.method]!,
      'occurredUtc': instance.occurredUtc.toIso8601String(),
      'timeZone': instance.timeZone,
      'refundedAmount': ?instance.refundedAmount?.toJson(),
      'appointmentId': ?instance.appointmentId,
      'appointmentStartUtc': ?instance.appointmentStartUtc?.toIso8601String(),
      'serviceNames': ?instance.serviceNames,
      'packageName': ?instance.packageName,
      'packageSessionCount': ?instance.packageSessionCount,
      'productSummary': ?instance.productSummary,
    };

const _$MePaymentKindEnumMap = {
  MePaymentKind.deposit: 'Deposit',
  MePaymentKind.appointmentPayment: 'AppointmentPayment',
  MePaymentKind.packagePurchase: 'PackagePurchase',
  MePaymentKind.productPurchase: 'ProductPurchase',
  MePaymentKind.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$MePaymentStatusEnumMap = {
  MePaymentStatus.awaitingConfirmation: 'AwaitingConfirmation',
  MePaymentStatus.recorded: 'Recorded',
  MePaymentStatus.partiallyRefunded: 'PartiallyRefunded',
  MePaymentStatus.refunded: 'Refunded',
  MePaymentStatus.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$PaymentMethodEnumMap = {
  PaymentMethod.cash: 'Cash',
  PaymentMethod.card: 'Card',
  PaymentMethod.transfer: 'Transfer',
  PaymentMethod.packageRedemption: 'PackageRedemption',
  PaymentMethod.loyaltyReward: 'LoyaltyReward',
  PaymentMethod.giftVoucher: 'GiftVoucher',
  PaymentMethod.unknownDefaultOpenApi: 'unknown_default_open_api',
};
