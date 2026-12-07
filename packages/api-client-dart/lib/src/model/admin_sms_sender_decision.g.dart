// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_sms_sender_decision.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminSmsSenderDecisionCWProxy {
  AdminSmsSenderDecision senderId(String senderId);

  AdminSmsSenderDecision brandId(String brandId);

  AdminSmsSenderDecision name(String name);

  AdminSmsSenderDecision status(SmsSenderStatus status);

  AdminSmsSenderDecision decidedUtc(DateTime decidedUtc);

  AdminSmsSenderDecision rejectionReason(String? rejectionReason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminSmsSenderDecision(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminSmsSenderDecision(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminSmsSenderDecision call({
    String senderId,
    String brandId,
    String name,
    SmsSenderStatus status,
    DateTime decidedUtc,
    String? rejectionReason,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminSmsSenderDecision.copyWith(...)` or call `instanceOfAdminSmsSenderDecision.copyWith.fieldName(value)` for a single field.
class _$AdminSmsSenderDecisionCWProxyImpl
    implements _$AdminSmsSenderDecisionCWProxy {
  const _$AdminSmsSenderDecisionCWProxyImpl(this._value);

  final AdminSmsSenderDecision _value;

  @override
  AdminSmsSenderDecision senderId(String senderId) => call(senderId: senderId);

  @override
  AdminSmsSenderDecision brandId(String brandId) => call(brandId: brandId);

  @override
  AdminSmsSenderDecision name(String name) => call(name: name);

  @override
  AdminSmsSenderDecision status(SmsSenderStatus status) => call(status: status);

  @override
  AdminSmsSenderDecision decidedUtc(DateTime decidedUtc) =>
      call(decidedUtc: decidedUtc);

  @override
  AdminSmsSenderDecision rejectionReason(String? rejectionReason) =>
      call(rejectionReason: rejectionReason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminSmsSenderDecision(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminSmsSenderDecision(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminSmsSenderDecision call({
    Object? senderId = const $CopyWithPlaceholder(),
    Object? brandId = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? decidedUtc = const $CopyWithPlaceholder(),
    Object? rejectionReason = const $CopyWithPlaceholder(),
  }) {
    return AdminSmsSenderDecision(
      senderId: senderId == const $CopyWithPlaceholder() || senderId == null
          ? _value.senderId
          // ignore: cast_nullable_to_non_nullable
          : senderId as String,
      brandId: brandId == const $CopyWithPlaceholder() || brandId == null
          ? _value.brandId
          // ignore: cast_nullable_to_non_nullable
          : brandId as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as SmsSenderStatus,
      decidedUtc:
          decidedUtc == const $CopyWithPlaceholder() || decidedUtc == null
          ? _value.decidedUtc
          // ignore: cast_nullable_to_non_nullable
          : decidedUtc as DateTime,
      rejectionReason: rejectionReason == const $CopyWithPlaceholder()
          ? _value.rejectionReason
          // ignore: cast_nullable_to_non_nullable
          : rejectionReason as String?,
    );
  }
}

extension $AdminSmsSenderDecisionCopyWith on AdminSmsSenderDecision {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminSmsSenderDecision.copyWith(...)` or `instanceOfAdminSmsSenderDecision.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminSmsSenderDecisionCWProxy get copyWith =>
      _$AdminSmsSenderDecisionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminSmsSenderDecision _$AdminSmsSenderDecisionFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminSmsSenderDecision', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'senderId',
      'brandId',
      'name',
      'status',
      'decidedUtc',
      'rejectionReason',
    ],
  );
  final val = AdminSmsSenderDecision(
    senderId: $checkedConvert('senderId', (v) => v as String),
    brandId: $checkedConvert('brandId', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$SmsSenderStatusEnumMap,
        v,
        unknownValue: SmsSenderStatus.unknownDefaultOpenApi,
      ),
    ),
    decidedUtc: $checkedConvert(
      'decidedUtc',
      (v) => DateTime.parse(v as String),
    ),
    rejectionReason: $checkedConvert('rejectionReason', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$AdminSmsSenderDecisionToJson(
  AdminSmsSenderDecision instance,
) => <String, dynamic>{
  'senderId': instance.senderId,
  'brandId': instance.brandId,
  'name': instance.name,
  'status': _$SmsSenderStatusEnumMap[instance.status]!,
  'decidedUtc': instance.decidedUtc.toIso8601String(),
  'rejectionReason': instance.rejectionReason,
};

const _$SmsSenderStatusEnumMap = {
  SmsSenderStatus.none: 'None',
  SmsSenderStatus.pending: 'Pending',
  SmsSenderStatus.approved: 'Approved',
  SmsSenderStatus.rejected: 'Rejected',
  SmsSenderStatus.unknownDefaultOpenApi: 'unknown_default_open_api',
};
