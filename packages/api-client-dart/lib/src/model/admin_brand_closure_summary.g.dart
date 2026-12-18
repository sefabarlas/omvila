// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_brand_closure_summary.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminBrandClosureSummaryCWProxy {
  AdminBrandClosureSummary status(BrandClosureRequestStatus status);

  AdminBrandClosureSummary ownerName(String? ownerName);

  AdminBrandClosureSummary notifyEmail(String? notifyEmail);

  AdminBrandClosureSummary subscriptionStatus(
    SubscriptionStatus subscriptionStatus,
  );

  AdminBrandClosureSummary archiveAfterDays(int archiveAfterDays);

  AdminBrandClosureSummary resolvedUtc(DateTime? resolvedUtc);

  AdminBrandClosureSummary resolvedByName(String? resolvedByName);

  AdminBrandClosureSummary message(String? message);

  AdminBrandClosureSummary version(String version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandClosureSummary(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandClosureSummary(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminBrandClosureSummary call({
    BrandClosureRequestStatus status,
    String? ownerName,
    String? notifyEmail,
    SubscriptionStatus subscriptionStatus,
    int archiveAfterDays,
    DateTime? resolvedUtc,
    String? resolvedByName,
    String? message,
    String version,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminBrandClosureSummary.copyWith(...)` or call `instanceOfAdminBrandClosureSummary.copyWith.fieldName(value)` for a single field.
class _$AdminBrandClosureSummaryCWProxyImpl
    implements _$AdminBrandClosureSummaryCWProxy {
  const _$AdminBrandClosureSummaryCWProxyImpl(this._value);

  final AdminBrandClosureSummary _value;

  @override
  AdminBrandClosureSummary status(BrandClosureRequestStatus status) =>
      call(status: status);

  @override
  AdminBrandClosureSummary ownerName(String? ownerName) =>
      call(ownerName: ownerName);

  @override
  AdminBrandClosureSummary notifyEmail(String? notifyEmail) =>
      call(notifyEmail: notifyEmail);

  @override
  AdminBrandClosureSummary subscriptionStatus(
    SubscriptionStatus subscriptionStatus,
  ) => call(subscriptionStatus: subscriptionStatus);

  @override
  AdminBrandClosureSummary archiveAfterDays(int archiveAfterDays) =>
      call(archiveAfterDays: archiveAfterDays);

  @override
  AdminBrandClosureSummary resolvedUtc(DateTime? resolvedUtc) =>
      call(resolvedUtc: resolvedUtc);

  @override
  AdminBrandClosureSummary resolvedByName(String? resolvedByName) =>
      call(resolvedByName: resolvedByName);

  @override
  AdminBrandClosureSummary message(String? message) => call(message: message);

  @override
  AdminBrandClosureSummary version(String version) => call(version: version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandClosureSummary(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandClosureSummary(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminBrandClosureSummary call({
    Object? status = const $CopyWithPlaceholder(),
    Object? ownerName = const $CopyWithPlaceholder(),
    Object? notifyEmail = const $CopyWithPlaceholder(),
    Object? subscriptionStatus = const $CopyWithPlaceholder(),
    Object? archiveAfterDays = const $CopyWithPlaceholder(),
    Object? resolvedUtc = const $CopyWithPlaceholder(),
    Object? resolvedByName = const $CopyWithPlaceholder(),
    Object? message = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return AdminBrandClosureSummary(
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as BrandClosureRequestStatus,
      ownerName: ownerName == const $CopyWithPlaceholder()
          ? _value.ownerName
          // ignore: cast_nullable_to_non_nullable
          : ownerName as String?,
      notifyEmail: notifyEmail == const $CopyWithPlaceholder()
          ? _value.notifyEmail
          // ignore: cast_nullable_to_non_nullable
          : notifyEmail as String?,
      subscriptionStatus:
          subscriptionStatus == const $CopyWithPlaceholder() ||
              subscriptionStatus == null
          ? _value.subscriptionStatus
          // ignore: cast_nullable_to_non_nullable
          : subscriptionStatus as SubscriptionStatus,
      archiveAfterDays:
          archiveAfterDays == const $CopyWithPlaceholder() ||
              archiveAfterDays == null
          ? _value.archiveAfterDays
          // ignore: cast_nullable_to_non_nullable
          : archiveAfterDays as int,
      resolvedUtc: resolvedUtc == const $CopyWithPlaceholder()
          ? _value.resolvedUtc
          // ignore: cast_nullable_to_non_nullable
          : resolvedUtc as DateTime?,
      resolvedByName: resolvedByName == const $CopyWithPlaceholder()
          ? _value.resolvedByName
          // ignore: cast_nullable_to_non_nullable
          : resolvedByName as String?,
      message: message == const $CopyWithPlaceholder()
          ? _value.message
          // ignore: cast_nullable_to_non_nullable
          : message as String?,
      version: version == const $CopyWithPlaceholder() || version == null
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
    );
  }
}

extension $AdminBrandClosureSummaryCopyWith on AdminBrandClosureSummary {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminBrandClosureSummary.copyWith(...)` or `instanceOfAdminBrandClosureSummary.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminBrandClosureSummaryCWProxy get copyWith =>
      _$AdminBrandClosureSummaryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminBrandClosureSummary _$AdminBrandClosureSummaryFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminBrandClosureSummary', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'status',
      'ownerName',
      'notifyEmail',
      'subscriptionStatus',
      'archiveAfterDays',
      'resolvedUtc',
      'resolvedByName',
      'message',
      'version',
    ],
  );
  final val = AdminBrandClosureSummary(
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$BrandClosureRequestStatusEnumMap,
        v,
        unknownValue: BrandClosureRequestStatus.unknownDefaultOpenApi,
      ),
    ),
    ownerName: $checkedConvert('ownerName', (v) => v as String?),
    notifyEmail: $checkedConvert('notifyEmail', (v) => v as String?),
    subscriptionStatus: $checkedConvert(
      'subscriptionStatus',
      (v) => $enumDecode(
        _$SubscriptionStatusEnumMap,
        v,
        unknownValue: SubscriptionStatus.unknownDefaultOpenApi,
      ),
    ),
    archiveAfterDays: $checkedConvert(
      'archiveAfterDays',
      (v) => (v as num).toInt(),
    ),
    resolvedUtc: $checkedConvert(
      'resolvedUtc',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    resolvedByName: $checkedConvert('resolvedByName', (v) => v as String?),
    message: $checkedConvert('message', (v) => v as String?),
    version: $checkedConvert('version', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$AdminBrandClosureSummaryToJson(
  AdminBrandClosureSummary instance,
) => <String, dynamic>{
  'status': _$BrandClosureRequestStatusEnumMap[instance.status]!,
  'ownerName': instance.ownerName,
  'notifyEmail': instance.notifyEmail,
  'subscriptionStatus':
      _$SubscriptionStatusEnumMap[instance.subscriptionStatus]!,
  'archiveAfterDays': instance.archiveAfterDays,
  'resolvedUtc': instance.resolvedUtc?.toIso8601String(),
  'resolvedByName': instance.resolvedByName,
  'message': instance.message,
  'version': instance.version,
};

const _$BrandClosureRequestStatusEnumMap = {
  BrandClosureRequestStatus.pending: 'Pending',
  BrandClosureRequestStatus.completed: 'Completed',
  BrandClosureRequestStatus.rejected: 'Rejected',
  BrandClosureRequestStatus.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$SubscriptionStatusEnumMap = {
  SubscriptionStatus.trialing: 'Trialing',
  SubscriptionStatus.active: 'Active',
  SubscriptionStatus.pastDue: 'PastDue',
  SubscriptionStatus.readOnly: 'ReadOnly',
  SubscriptionStatus.cancelled: 'Cancelled',
  SubscriptionStatus.unknownDefaultOpenApi: 'unknown_default_open_api',
};
