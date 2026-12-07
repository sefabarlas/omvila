// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_approval_queue_item_payment_notice.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminApprovalQueueItemPaymentNoticeCWProxy {
  AdminApprovalQueueItemPaymentNotice purpose(PaymentNoticePurpose purpose);

  AdminApprovalQueueItemPaymentNotice periodStart(DateTime? periodStart);

  AdminApprovalQueueItemPaymentNotice credits(int? credits);

  AdminApprovalQueueItemPaymentNotice expectedAmount(Money? expectedAmount);

  AdminApprovalQueueItemPaymentNotice transferCode(String transferCode);

  AdminApprovalQueueItemPaymentNotice senderName(String? senderName);

  AdminApprovalQueueItemPaymentNotice hasReceipt(bool hasReceipt);

  AdminApprovalQueueItemPaymentNotice version(String version);

  AdminApprovalQueueItemPaymentNotice candidate(
    AdminApprovalQueueItemPaymentNoticeCandidate? candidate,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminApprovalQueueItemPaymentNotice(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminApprovalQueueItemPaymentNotice(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminApprovalQueueItemPaymentNotice call({
    PaymentNoticePurpose purpose,
    DateTime? periodStart,
    int? credits,
    Money? expectedAmount,
    String transferCode,
    String? senderName,
    bool hasReceipt,
    String version,
    AdminApprovalQueueItemPaymentNoticeCandidate? candidate,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminApprovalQueueItemPaymentNotice.copyWith(...)` or call `instanceOfAdminApprovalQueueItemPaymentNotice.copyWith.fieldName(value)` for a single field.
class _$AdminApprovalQueueItemPaymentNoticeCWProxyImpl
    implements _$AdminApprovalQueueItemPaymentNoticeCWProxy {
  const _$AdminApprovalQueueItemPaymentNoticeCWProxyImpl(this._value);

  final AdminApprovalQueueItemPaymentNotice _value;

  @override
  AdminApprovalQueueItemPaymentNotice purpose(PaymentNoticePurpose purpose) =>
      call(purpose: purpose);

  @override
  AdminApprovalQueueItemPaymentNotice periodStart(DateTime? periodStart) =>
      call(periodStart: periodStart);

  @override
  AdminApprovalQueueItemPaymentNotice credits(int? credits) =>
      call(credits: credits);

  @override
  AdminApprovalQueueItemPaymentNotice expectedAmount(Money? expectedAmount) =>
      call(expectedAmount: expectedAmount);

  @override
  AdminApprovalQueueItemPaymentNotice transferCode(String transferCode) =>
      call(transferCode: transferCode);

  @override
  AdminApprovalQueueItemPaymentNotice senderName(String? senderName) =>
      call(senderName: senderName);

  @override
  AdminApprovalQueueItemPaymentNotice hasReceipt(bool hasReceipt) =>
      call(hasReceipt: hasReceipt);

  @override
  AdminApprovalQueueItemPaymentNotice version(String version) =>
      call(version: version);

  @override
  AdminApprovalQueueItemPaymentNotice candidate(
    AdminApprovalQueueItemPaymentNoticeCandidate? candidate,
  ) => call(candidate: candidate);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminApprovalQueueItemPaymentNotice(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminApprovalQueueItemPaymentNotice(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminApprovalQueueItemPaymentNotice call({
    Object? purpose = const $CopyWithPlaceholder(),
    Object? periodStart = const $CopyWithPlaceholder(),
    Object? credits = const $CopyWithPlaceholder(),
    Object? expectedAmount = const $CopyWithPlaceholder(),
    Object? transferCode = const $CopyWithPlaceholder(),
    Object? senderName = const $CopyWithPlaceholder(),
    Object? hasReceipt = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
    Object? candidate = const $CopyWithPlaceholder(),
  }) {
    return AdminApprovalQueueItemPaymentNotice(
      purpose: purpose == const $CopyWithPlaceholder() || purpose == null
          ? _value.purpose
          // ignore: cast_nullable_to_non_nullable
          : purpose as PaymentNoticePurpose,
      periodStart: periodStart == const $CopyWithPlaceholder()
          ? _value.periodStart
          // ignore: cast_nullable_to_non_nullable
          : periodStart as DateTime?,
      credits: credits == const $CopyWithPlaceholder()
          ? _value.credits
          // ignore: cast_nullable_to_non_nullable
          : credits as int?,
      expectedAmount: expectedAmount == const $CopyWithPlaceholder()
          ? _value.expectedAmount
          // ignore: cast_nullable_to_non_nullable
          : expectedAmount as Money?,
      transferCode:
          transferCode == const $CopyWithPlaceholder() || transferCode == null
          ? _value.transferCode
          // ignore: cast_nullable_to_non_nullable
          : transferCode as String,
      senderName: senderName == const $CopyWithPlaceholder()
          ? _value.senderName
          // ignore: cast_nullable_to_non_nullable
          : senderName as String?,
      hasReceipt:
          hasReceipt == const $CopyWithPlaceholder() || hasReceipt == null
          ? _value.hasReceipt
          // ignore: cast_nullable_to_non_nullable
          : hasReceipt as bool,
      version: version == const $CopyWithPlaceholder() || version == null
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
      candidate: candidate == const $CopyWithPlaceholder()
          ? _value.candidate
          // ignore: cast_nullable_to_non_nullable
          : candidate as AdminApprovalQueueItemPaymentNoticeCandidate?,
    );
  }
}

extension $AdminApprovalQueueItemPaymentNoticeCopyWith
    on AdminApprovalQueueItemPaymentNotice {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminApprovalQueueItemPaymentNotice.copyWith(...)` or `instanceOfAdminApprovalQueueItemPaymentNotice.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminApprovalQueueItemPaymentNoticeCWProxy get copyWith =>
      _$AdminApprovalQueueItemPaymentNoticeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminApprovalQueueItemPaymentNotice
_$AdminApprovalQueueItemPaymentNoticeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminApprovalQueueItemPaymentNotice', json, (
      $checkedConvert,
    ) {
      $checkKeys(
        json,
        requiredKeys: const [
          'purpose',
          'periodStart',
          'credits',
          'expectedAmount',
          'transferCode',
          'senderName',
          'hasReceipt',
          'version',
          'candidate',
        ],
      );
      final val = AdminApprovalQueueItemPaymentNotice(
        purpose: $checkedConvert(
          'purpose',
          (v) => $enumDecode(
            _$PaymentNoticePurposeEnumMap,
            v,
            unknownValue: PaymentNoticePurpose.unknownDefaultOpenApi,
          ),
        ),
        periodStart: $checkedConvert(
          'periodStart',
          (v) => _$JsonConverterFromJson<String, DateTime>(
            v,
            const DateOnlyConverter().fromJson,
          ),
        ),
        credits: $checkedConvert('credits', (v) => (v as num?)?.toInt()),
        expectedAmount: $checkedConvert(
          'expectedAmount',
          (v) => v == null ? null : Money.fromJson(v as Map<String, dynamic>),
        ),
        transferCode: $checkedConvert('transferCode', (v) => v as String),
        senderName: $checkedConvert('senderName', (v) => v as String?),
        hasReceipt: $checkedConvert('hasReceipt', (v) => v as bool),
        version: $checkedConvert('version', (v) => v as String),
        candidate: $checkedConvert(
          'candidate',
          (v) => v == null
              ? null
              : AdminApprovalQueueItemPaymentNoticeCandidate.fromJson(
                  v as Map<String, dynamic>,
                ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AdminApprovalQueueItemPaymentNoticeToJson(
  AdminApprovalQueueItemPaymentNotice instance,
) => <String, dynamic>{
  'purpose': _$PaymentNoticePurposeEnumMap[instance.purpose]!,
  'periodStart': _$JsonConverterToJson<String, DateTime>(
    instance.periodStart,
    const DateOnlyConverter().toJson,
  ),
  'credits': instance.credits,
  'expectedAmount': instance.expectedAmount?.toJson(),
  'transferCode': instance.transferCode,
  'senderName': instance.senderName,
  'hasReceipt': instance.hasReceipt,
  'version': instance.version,
  'candidate': instance.candidate?.toJson(),
};

const _$PaymentNoticePurposeEnumMap = {
  PaymentNoticePurpose.subscription: 'Subscription',
  PaymentNoticePurpose.credits: 'Credits',
  PaymentNoticePurpose.unknownDefaultOpenApi: 'unknown_default_open_api',
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
