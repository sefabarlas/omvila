// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'problem.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ProblemCWProxy {
  Problem type(String type);

  Problem title(String title);

  Problem status(int status);

  Problem code(ErrorCode code);

  Problem detail(String? detail);

  Problem traceId(String? traceId);

  Problem errors(Map<String, List<String>>? errors);

  Problem meta(Map<String, Object>? meta);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Problem(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Problem(...).copyWith(id: 12, name: "My name")
  /// ```
  Problem call({
    String type,
    String title,
    int status,
    ErrorCode code,
    String? detail,
    String? traceId,
    Map<String, List<String>>? errors,
    Map<String, Object>? meta,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfProblem.copyWith(...)` or call `instanceOfProblem.copyWith.fieldName(value)` for a single field.
class _$ProblemCWProxyImpl implements _$ProblemCWProxy {
  const _$ProblemCWProxyImpl(this._value);

  final Problem _value;

  @override
  Problem type(String type) => call(type: type);

  @override
  Problem title(String title) => call(title: title);

  @override
  Problem status(int status) => call(status: status);

  @override
  Problem code(ErrorCode code) => call(code: code);

  @override
  Problem detail(String? detail) => call(detail: detail);

  @override
  Problem traceId(String? traceId) => call(traceId: traceId);

  @override
  Problem errors(Map<String, List<String>>? errors) => call(errors: errors);

  @override
  Problem meta(Map<String, Object>? meta) => call(meta: meta);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Problem(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Problem(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Problem call({
    Object? type = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? detail = const $CopyWithPlaceholder(),
    Object? traceId = const $CopyWithPlaceholder(),
    Object? errors = const $CopyWithPlaceholder(),
    Object? meta = const $CopyWithPlaceholder(),
  }) {
    return Problem(
      type: type == const $CopyWithPlaceholder() || type == null
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as String,
      title: title == const $CopyWithPlaceholder() || title == null
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as int,
      code: code == const $CopyWithPlaceholder() || code == null
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as ErrorCode,
      detail: detail == const $CopyWithPlaceholder()
          ? _value.detail
          // ignore: cast_nullable_to_non_nullable
          : detail as String?,
      traceId: traceId == const $CopyWithPlaceholder()
          ? _value.traceId
          // ignore: cast_nullable_to_non_nullable
          : traceId as String?,
      errors: errors == const $CopyWithPlaceholder()
          ? _value.errors
          // ignore: cast_nullable_to_non_nullable
          : errors as Map<String, List<String>>?,
      meta: meta == const $CopyWithPlaceholder()
          ? _value.meta
          // ignore: cast_nullable_to_non_nullable
          : meta as Map<String, Object>?,
    );
  }
}

extension $ProblemCopyWith on Problem {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfProblem.copyWith(...)` or `instanceOfProblem.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ProblemCWProxy get copyWith => _$ProblemCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Problem _$ProblemFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('Problem', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['type', 'title', 'status', 'code']);
  final val = Problem(
    type: $checkedConvert('type', (v) => v as String),
    title: $checkedConvert('title', (v) => v as String),
    status: $checkedConvert('status', (v) => (v as num).toInt()),
    code: $checkedConvert(
      'code',
      (v) => $enumDecode(
        _$ErrorCodeEnumMap,
        v,
        unknownValue: ErrorCode.unknownDefaultOpenApi,
      ),
    ),
    detail: $checkedConvert('detail', (v) => v as String?),
    traceId: $checkedConvert('traceId', (v) => v as String?),
    errors: $checkedConvert(
      'errors',
      (v) => (v as Map<String, dynamic>?)?.map(
        (k, e) =>
            MapEntry(k, (e as List<dynamic>).map((e) => e as String).toList()),
      ),
    ),
    meta: $checkedConvert(
      'meta',
      (v) =>
          (v as Map<String, dynamic>?)?.map((k, e) => MapEntry(k, e as Object)),
    ),
  );
  return val;
});

Map<String, dynamic> _$ProblemToJson(Problem instance) => <String, dynamic>{
  'type': instance.type,
  'title': instance.title,
  'status': instance.status,
  'code': _$ErrorCodeEnumMap[instance.code]!,
  'detail': ?instance.detail,
  'traceId': ?instance.traceId,
  'errors': ?instance.errors,
  'meta': ?instance.meta,
};

const _$ErrorCodeEnumMap = {
  ErrorCode.validationFailed: 'validation_failed',
  ErrorCode.unauthorized: 'unauthorized',
  ErrorCode.tokenExpired: 'token_expired',
  ErrorCode.forbidden: 'forbidden',
  ErrorCode.bookingDisabled: 'booking_disabled',
  ErrorCode.subscriptionReadOnly: 'subscription_read_only',
  ErrorCode.brandSuspended: 'brand_suspended',
  ErrorCode.customerBlocked: 'customer_blocked',
  ErrorCode.notFound: 'not_found',
  ErrorCode.accessCodeInvalid: 'access_code_invalid',
  ErrorCode.slotTaken: 'slot_taken',
  ErrorCode.invalidStateTransition: 'invalid_state_transition',
  ErrorCode.cutoffPassed: 'cutoff_passed',
  ErrorCode.holdExpired: 'hold_expired',
  ErrorCode.alreadyReviewed: 'already_reviewed',
  ErrorCode.phoneAlreadyExists: 'phone_already_exists',
  ErrorCode.slugUnavailable: 'slug_unavailable',
  ErrorCode.depositUnavailableNoIban: 'deposit_unavailable_no_iban',
  ErrorCode.depositUnavailableNoPhone: 'deposit_unavailable_no_phone',
  ErrorCode.depositRequired: 'deposit_required',
  ErrorCode.depositReminderAlreadySent: 'deposit_reminder_already_sent',
  ErrorCode.paymentTotalMismatch: 'payment_total_mismatch',
  ErrorCode.packageSessionUnavailable: 'package_session_unavailable',
  ErrorCode.loyaltyRewardUnavailable: 'loyalty_reward_unavailable',
  ErrorCode.serviceInUse: 'service_in_use',
  ErrorCode.giftVoucherUnavailable: 'gift_voucher_unavailable',
  ErrorCode.productUnavailable: 'product_unavailable',
  ErrorCode.cashDayAlreadyClosed: 'cash_day_already_closed',
  ErrorCode.outsideWorkingHours: 'outside_working_hours',
  ErrorCode.staffOnTimeOff: 'staff_on_time_off',
  ErrorCode.insufficientCredits: 'insufficient_credits',
  ErrorCode.concurrencyConflict: 'concurrency_conflict',
  ErrorCode.idempotencyKeyReused: 'idempotency_key_reused',
  ErrorCode.otpInvalid: 'otp_invalid',
  ErrorCode.otpExpired: 'otp_expired',
  ErrorCode.preconditionRequired: 'precondition_required',
  ErrorCode.otpAttemptsExceeded: 'otp_attempts_exceeded',
  ErrorCode.otpResendTooSoon: 'otp_resend_too_soon',
  ErrorCode.rateLimited: 'rate_limited',
  ErrorCode.tryAgain: 'try_again',
  ErrorCode.paymentNoticeAlreadyPending: 'payment_notice_already_pending',
  ErrorCode.bankTransactionAlreadyMatched: 'bank_transaction_already_matched',
  ErrorCode.bankTransactionDuplicate: 'bank_transaction_duplicate',
  ErrorCode.trialCampaignOverlap: 'trial_campaign_overlap',
  ErrorCode.lastOwnerRequired: 'last_owner_required',
  ErrorCode.planLimitExceeded: 'plan_limit_exceeded',
  ErrorCode.noEligibleAppointment: 'no_eligible_appointment',
  ErrorCode.customerSmsUnavailable: 'customer_sms_unavailable',
  ErrorCode.appUpdateRequired: 'app_update_required',
  ErrorCode.unknownDefaultOpenApi: 'unknown_default_open_api',
};
