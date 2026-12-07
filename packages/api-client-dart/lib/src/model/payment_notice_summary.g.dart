// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_notice_summary.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PaymentNoticeSummaryCWProxy {
  PaymentNoticeSummary id(String id);

  PaymentNoticeSummary purpose(PaymentNoticePurpose purpose);

  PaymentNoticeSummary transferCode(String transferCode);

  PaymentNoticeSummary expectedAmount(Money? expectedAmount);

  PaymentNoticeSummary credits(int? credits);

  PaymentNoticeSummary senderName(String? senderName);

  PaymentNoticeSummary hasReceipt(bool hasReceipt);

  PaymentNoticeSummary status(PaymentNoticeStatus status);

  PaymentNoticeSummary notifiedUtc(DateTime notifiedUtc);

  PaymentNoticeSummary resolvedUtc(DateTime? resolvedUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PaymentNoticeSummary(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PaymentNoticeSummary(...).copyWith(id: 12, name: "My name")
  /// ```
  PaymentNoticeSummary call({
    String id,
    PaymentNoticePurpose purpose,
    String transferCode,
    Money? expectedAmount,
    int? credits,
    String? senderName,
    bool hasReceipt,
    PaymentNoticeStatus status,
    DateTime notifiedUtc,
    DateTime? resolvedUtc,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPaymentNoticeSummary.copyWith(...)` or call `instanceOfPaymentNoticeSummary.copyWith.fieldName(value)` for a single field.
class _$PaymentNoticeSummaryCWProxyImpl
    implements _$PaymentNoticeSummaryCWProxy {
  const _$PaymentNoticeSummaryCWProxyImpl(this._value);

  final PaymentNoticeSummary _value;

  @override
  PaymentNoticeSummary id(String id) => call(id: id);

  @override
  PaymentNoticeSummary purpose(PaymentNoticePurpose purpose) =>
      call(purpose: purpose);

  @override
  PaymentNoticeSummary transferCode(String transferCode) =>
      call(transferCode: transferCode);

  @override
  PaymentNoticeSummary expectedAmount(Money? expectedAmount) =>
      call(expectedAmount: expectedAmount);

  @override
  PaymentNoticeSummary credits(int? credits) => call(credits: credits);

  @override
  PaymentNoticeSummary senderName(String? senderName) =>
      call(senderName: senderName);

  @override
  PaymentNoticeSummary hasReceipt(bool hasReceipt) =>
      call(hasReceipt: hasReceipt);

  @override
  PaymentNoticeSummary status(PaymentNoticeStatus status) =>
      call(status: status);

  @override
  PaymentNoticeSummary notifiedUtc(DateTime notifiedUtc) =>
      call(notifiedUtc: notifiedUtc);

  @override
  PaymentNoticeSummary resolvedUtc(DateTime? resolvedUtc) =>
      call(resolvedUtc: resolvedUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PaymentNoticeSummary(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PaymentNoticeSummary(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PaymentNoticeSummary call({
    Object? id = const $CopyWithPlaceholder(),
    Object? purpose = const $CopyWithPlaceholder(),
    Object? transferCode = const $CopyWithPlaceholder(),
    Object? expectedAmount = const $CopyWithPlaceholder(),
    Object? credits = const $CopyWithPlaceholder(),
    Object? senderName = const $CopyWithPlaceholder(),
    Object? hasReceipt = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? notifiedUtc = const $CopyWithPlaceholder(),
    Object? resolvedUtc = const $CopyWithPlaceholder(),
  }) {
    return PaymentNoticeSummary(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      purpose: purpose == const $CopyWithPlaceholder() || purpose == null
          ? _value.purpose
          // ignore: cast_nullable_to_non_nullable
          : purpose as PaymentNoticePurpose,
      transferCode:
          transferCode == const $CopyWithPlaceholder() || transferCode == null
          ? _value.transferCode
          // ignore: cast_nullable_to_non_nullable
          : transferCode as String,
      expectedAmount: expectedAmount == const $CopyWithPlaceholder()
          ? _value.expectedAmount
          // ignore: cast_nullable_to_non_nullable
          : expectedAmount as Money?,
      credits: credits == const $CopyWithPlaceholder()
          ? _value.credits
          // ignore: cast_nullable_to_non_nullable
          : credits as int?,
      senderName: senderName == const $CopyWithPlaceholder()
          ? _value.senderName
          // ignore: cast_nullable_to_non_nullable
          : senderName as String?,
      hasReceipt:
          hasReceipt == const $CopyWithPlaceholder() || hasReceipt == null
          ? _value.hasReceipt
          // ignore: cast_nullable_to_non_nullable
          : hasReceipt as bool,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as PaymentNoticeStatus,
      notifiedUtc:
          notifiedUtc == const $CopyWithPlaceholder() || notifiedUtc == null
          ? _value.notifiedUtc
          // ignore: cast_nullable_to_non_nullable
          : notifiedUtc as DateTime,
      resolvedUtc: resolvedUtc == const $CopyWithPlaceholder()
          ? _value.resolvedUtc
          // ignore: cast_nullable_to_non_nullable
          : resolvedUtc as DateTime?,
    );
  }
}

extension $PaymentNoticeSummaryCopyWith on PaymentNoticeSummary {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPaymentNoticeSummary.copyWith(...)` or `instanceOfPaymentNoticeSummary.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PaymentNoticeSummaryCWProxy get copyWith =>
      _$PaymentNoticeSummaryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentNoticeSummary _$PaymentNoticeSummaryFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PaymentNoticeSummary', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'purpose',
      'transferCode',
      'expectedAmount',
      'credits',
      'senderName',
      'hasReceipt',
      'status',
      'notifiedUtc',
    ],
  );
  final val = PaymentNoticeSummary(
    id: $checkedConvert('id', (v) => v as String),
    purpose: $checkedConvert(
      'purpose',
      (v) => $enumDecode(
        _$PaymentNoticePurposeEnumMap,
        v,
        unknownValue: PaymentNoticePurpose.unknownDefaultOpenApi,
      ),
    ),
    transferCode: $checkedConvert('transferCode', (v) => v as String),
    expectedAmount: $checkedConvert(
      'expectedAmount',
      (v) => v == null ? null : Money.fromJson(v as Map<String, dynamic>),
    ),
    credits: $checkedConvert('credits', (v) => (v as num?)?.toInt()),
    senderName: $checkedConvert('senderName', (v) => v as String?),
    hasReceipt: $checkedConvert('hasReceipt', (v) => v as bool),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$PaymentNoticeStatusEnumMap,
        v,
        unknownValue: PaymentNoticeStatus.unknownDefaultOpenApi,
      ),
    ),
    notifiedUtc: $checkedConvert(
      'notifiedUtc',
      (v) => DateTime.parse(v as String),
    ),
    resolvedUtc: $checkedConvert(
      'resolvedUtc',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$PaymentNoticeSummaryToJson(
  PaymentNoticeSummary instance,
) => <String, dynamic>{
  'id': instance.id,
  'purpose': _$PaymentNoticePurposeEnumMap[instance.purpose]!,
  'transferCode': instance.transferCode,
  'expectedAmount': instance.expectedAmount?.toJson(),
  'credits': instance.credits,
  'senderName': instance.senderName,
  'hasReceipt': instance.hasReceipt,
  'status': _$PaymentNoticeStatusEnumMap[instance.status]!,
  'notifiedUtc': instance.notifiedUtc.toIso8601String(),
  'resolvedUtc': ?instance.resolvedUtc?.toIso8601String(),
};

const _$PaymentNoticePurposeEnumMap = {
  PaymentNoticePurpose.subscription: 'Subscription',
  PaymentNoticePurpose.credits: 'Credits',
  PaymentNoticePurpose.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$PaymentNoticeStatusEnumMap = {
  PaymentNoticeStatus.pending: 'Pending',
  PaymentNoticeStatus.matched: 'Matched',
  PaymentNoticeStatus.notFound: 'NotFound',
  PaymentNoticeStatus.rejected: 'Rejected',
  PaymentNoticeStatus.unknownDefaultOpenApi: 'unknown_default_open_api',
};
