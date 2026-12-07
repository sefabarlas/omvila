// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_approval_queue_item_payment_notice_candidate.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminApprovalQueueItemPaymentNoticeCandidateCWProxy {
  AdminApprovalQueueItemPaymentNoticeCandidate bankTransactionId(
    String bankTransactionId,
  );

  AdminApprovalQueueItemPaymentNoticeCandidate verdict(MatchVerdict verdict);

  AdminApprovalQueueItemPaymentNoticeCandidate codeFound(bool codeFound);

  AdminApprovalQueueItemPaymentNoticeCandidate amountMatches(
    bool amountMatches,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminApprovalQueueItemPaymentNoticeCandidate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminApprovalQueueItemPaymentNoticeCandidate(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminApprovalQueueItemPaymentNoticeCandidate call({
    String bankTransactionId,
    MatchVerdict verdict,
    bool codeFound,
    bool amountMatches,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminApprovalQueueItemPaymentNoticeCandidate.copyWith(...)` or call `instanceOfAdminApprovalQueueItemPaymentNoticeCandidate.copyWith.fieldName(value)` for a single field.
class _$AdminApprovalQueueItemPaymentNoticeCandidateCWProxyImpl
    implements _$AdminApprovalQueueItemPaymentNoticeCandidateCWProxy {
  const _$AdminApprovalQueueItemPaymentNoticeCandidateCWProxyImpl(this._value);

  final AdminApprovalQueueItemPaymentNoticeCandidate _value;

  @override
  AdminApprovalQueueItemPaymentNoticeCandidate bankTransactionId(
    String bankTransactionId,
  ) => call(bankTransactionId: bankTransactionId);

  @override
  AdminApprovalQueueItemPaymentNoticeCandidate verdict(MatchVerdict verdict) =>
      call(verdict: verdict);

  @override
  AdminApprovalQueueItemPaymentNoticeCandidate codeFound(bool codeFound) =>
      call(codeFound: codeFound);

  @override
  AdminApprovalQueueItemPaymentNoticeCandidate amountMatches(
    bool amountMatches,
  ) => call(amountMatches: amountMatches);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminApprovalQueueItemPaymentNoticeCandidate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminApprovalQueueItemPaymentNoticeCandidate(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminApprovalQueueItemPaymentNoticeCandidate call({
    Object? bankTransactionId = const $CopyWithPlaceholder(),
    Object? verdict = const $CopyWithPlaceholder(),
    Object? codeFound = const $CopyWithPlaceholder(),
    Object? amountMatches = const $CopyWithPlaceholder(),
  }) {
    return AdminApprovalQueueItemPaymentNoticeCandidate(
      bankTransactionId:
          bankTransactionId == const $CopyWithPlaceholder() ||
              bankTransactionId == null
          ? _value.bankTransactionId
          // ignore: cast_nullable_to_non_nullable
          : bankTransactionId as String,
      verdict: verdict == const $CopyWithPlaceholder() || verdict == null
          ? _value.verdict
          // ignore: cast_nullable_to_non_nullable
          : verdict as MatchVerdict,
      codeFound: codeFound == const $CopyWithPlaceholder() || codeFound == null
          ? _value.codeFound
          // ignore: cast_nullable_to_non_nullable
          : codeFound as bool,
      amountMatches:
          amountMatches == const $CopyWithPlaceholder() || amountMatches == null
          ? _value.amountMatches
          // ignore: cast_nullable_to_non_nullable
          : amountMatches as bool,
    );
  }
}

extension $AdminApprovalQueueItemPaymentNoticeCandidateCopyWith
    on AdminApprovalQueueItemPaymentNoticeCandidate {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminApprovalQueueItemPaymentNoticeCandidate.copyWith(...)` or `instanceOfAdminApprovalQueueItemPaymentNoticeCandidate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminApprovalQueueItemPaymentNoticeCandidateCWProxy get copyWith =>
      _$AdminApprovalQueueItemPaymentNoticeCandidateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminApprovalQueueItemPaymentNoticeCandidate
_$AdminApprovalQueueItemPaymentNoticeCandidateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminApprovalQueueItemPaymentNoticeCandidate', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'bankTransactionId',
      'verdict',
      'codeFound',
      'amountMatches',
    ],
  );
  final val = AdminApprovalQueueItemPaymentNoticeCandidate(
    bankTransactionId: $checkedConvert('bankTransactionId', (v) => v as String),
    verdict: $checkedConvert(
      'verdict',
      (v) => $enumDecode(
        _$MatchVerdictEnumMap,
        v,
        unknownValue: MatchVerdict.unknownDefaultOpenApi,
      ),
    ),
    codeFound: $checkedConvert('codeFound', (v) => v as bool),
    amountMatches: $checkedConvert('amountMatches', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$AdminApprovalQueueItemPaymentNoticeCandidateToJson(
  AdminApprovalQueueItemPaymentNoticeCandidate instance,
) => <String, dynamic>{
  'bankTransactionId': instance.bankTransactionId,
  'verdict': _$MatchVerdictEnumMap[instance.verdict]!,
  'codeFound': instance.codeFound,
  'amountMatches': instance.amountMatches,
};

const _$MatchVerdictEnumMap = {
  MatchVerdict.codeMatches: 'CodeMatches',
  MatchVerdict.checkRequired: 'CheckRequired',
  MatchVerdict.unknownDefaultOpenApi: 'unknown_default_open_api',
};
