// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_approval_queue_item.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminApprovalQueueItemCWProxy {
  AdminApprovalQueueItem type(AdminApprovalQueueItemTypeEnum type);

  AdminApprovalQueueItem id(String id);

  AdminApprovalQueueItem brandId(String brandId);

  AdminApprovalQueueItem brandName(String brandName);

  AdminApprovalQueueItem submittedUtc(DateTime submittedUtc);

  AdminApprovalQueueItem paymentNotice(
    AdminApprovalQueueItemPaymentNotice? paymentNotice,
  );

  AdminApprovalQueueItem smsSender(AdminApprovalQueueItemSmsSender? smsSender);

  AdminApprovalQueueItem brandClosure(AdminBrandClosureSummary? brandClosure);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminApprovalQueueItem(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminApprovalQueueItem(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminApprovalQueueItem call({
    AdminApprovalQueueItemTypeEnum type,
    String id,
    String brandId,
    String brandName,
    DateTime submittedUtc,
    AdminApprovalQueueItemPaymentNotice? paymentNotice,
    AdminApprovalQueueItemSmsSender? smsSender,
    AdminBrandClosureSummary? brandClosure,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminApprovalQueueItem.copyWith(...)` or call `instanceOfAdminApprovalQueueItem.copyWith.fieldName(value)` for a single field.
class _$AdminApprovalQueueItemCWProxyImpl
    implements _$AdminApprovalQueueItemCWProxy {
  const _$AdminApprovalQueueItemCWProxyImpl(this._value);

  final AdminApprovalQueueItem _value;

  @override
  AdminApprovalQueueItem type(AdminApprovalQueueItemTypeEnum type) =>
      call(type: type);

  @override
  AdminApprovalQueueItem id(String id) => call(id: id);

  @override
  AdminApprovalQueueItem brandId(String brandId) => call(brandId: brandId);

  @override
  AdminApprovalQueueItem brandName(String brandName) =>
      call(brandName: brandName);

  @override
  AdminApprovalQueueItem submittedUtc(DateTime submittedUtc) =>
      call(submittedUtc: submittedUtc);

  @override
  AdminApprovalQueueItem paymentNotice(
    AdminApprovalQueueItemPaymentNotice? paymentNotice,
  ) => call(paymentNotice: paymentNotice);

  @override
  AdminApprovalQueueItem smsSender(
    AdminApprovalQueueItemSmsSender? smsSender,
  ) => call(smsSender: smsSender);

  @override
  AdminApprovalQueueItem brandClosure(AdminBrandClosureSummary? brandClosure) =>
      call(brandClosure: brandClosure);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminApprovalQueueItem(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminApprovalQueueItem(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminApprovalQueueItem call({
    Object? type = const $CopyWithPlaceholder(),
    Object? id = const $CopyWithPlaceholder(),
    Object? brandId = const $CopyWithPlaceholder(),
    Object? brandName = const $CopyWithPlaceholder(),
    Object? submittedUtc = const $CopyWithPlaceholder(),
    Object? paymentNotice = const $CopyWithPlaceholder(),
    Object? smsSender = const $CopyWithPlaceholder(),
    Object? brandClosure = const $CopyWithPlaceholder(),
  }) {
    return AdminApprovalQueueItem(
      type: type == const $CopyWithPlaceholder() || type == null
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as AdminApprovalQueueItemTypeEnum,
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      brandId: brandId == const $CopyWithPlaceholder() || brandId == null
          ? _value.brandId
          // ignore: cast_nullable_to_non_nullable
          : brandId as String,
      brandName: brandName == const $CopyWithPlaceholder() || brandName == null
          ? _value.brandName
          // ignore: cast_nullable_to_non_nullable
          : brandName as String,
      submittedUtc:
          submittedUtc == const $CopyWithPlaceholder() || submittedUtc == null
          ? _value.submittedUtc
          // ignore: cast_nullable_to_non_nullable
          : submittedUtc as DateTime,
      paymentNotice: paymentNotice == const $CopyWithPlaceholder()
          ? _value.paymentNotice
          // ignore: cast_nullable_to_non_nullable
          : paymentNotice as AdminApprovalQueueItemPaymentNotice?,
      smsSender: smsSender == const $CopyWithPlaceholder()
          ? _value.smsSender
          // ignore: cast_nullable_to_non_nullable
          : smsSender as AdminApprovalQueueItemSmsSender?,
      brandClosure: brandClosure == const $CopyWithPlaceholder()
          ? _value.brandClosure
          // ignore: cast_nullable_to_non_nullable
          : brandClosure as AdminBrandClosureSummary?,
    );
  }
}

extension $AdminApprovalQueueItemCopyWith on AdminApprovalQueueItem {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminApprovalQueueItem.copyWith(...)` or `instanceOfAdminApprovalQueueItem.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminApprovalQueueItemCWProxy get copyWith =>
      _$AdminApprovalQueueItemCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminApprovalQueueItem _$AdminApprovalQueueItemFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminApprovalQueueItem', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'type',
      'id',
      'brandId',
      'brandName',
      'submittedUtc',
      'paymentNotice',
      'smsSender',
      'brandClosure',
    ],
  );
  final val = AdminApprovalQueueItem(
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(
        _$AdminApprovalQueueItemTypeEnumEnumMap,
        v,
        unknownValue: AdminApprovalQueueItemTypeEnum.unknownDefaultOpenApi,
      ),
    ),
    id: $checkedConvert('id', (v) => v as String),
    brandId: $checkedConvert('brandId', (v) => v as String),
    brandName: $checkedConvert('brandName', (v) => v as String),
    submittedUtc: $checkedConvert(
      'submittedUtc',
      (v) => DateTime.parse(v as String),
    ),
    paymentNotice: $checkedConvert(
      'paymentNotice',
      (v) => v == null
          ? null
          : AdminApprovalQueueItemPaymentNotice.fromJson(
              v as Map<String, dynamic>,
            ),
    ),
    smsSender: $checkedConvert(
      'smsSender',
      (v) => v == null
          ? null
          : AdminApprovalQueueItemSmsSender.fromJson(v as Map<String, dynamic>),
    ),
    brandClosure: $checkedConvert(
      'brandClosure',
      (v) => v == null
          ? null
          : AdminBrandClosureSummary.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$AdminApprovalQueueItemToJson(
  AdminApprovalQueueItem instance,
) => <String, dynamic>{
  'type': _$AdminApprovalQueueItemTypeEnumEnumMap[instance.type]!,
  'id': instance.id,
  'brandId': instance.brandId,
  'brandName': instance.brandName,
  'submittedUtc': instance.submittedUtc.toIso8601String(),
  'paymentNotice': instance.paymentNotice?.toJson(),
  'smsSender': instance.smsSender?.toJson(),
  'brandClosure': instance.brandClosure?.toJson(),
};

const _$AdminApprovalQueueItemTypeEnumEnumMap = {
  AdminApprovalQueueItemTypeEnum.paymentNotice: 'PaymentNotice',
  AdminApprovalQueueItemTypeEnum.smsSender: 'SmsSender',
  AdminApprovalQueueItemTypeEnum.brandClosure: 'BrandClosure',
  AdminApprovalQueueItemTypeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
