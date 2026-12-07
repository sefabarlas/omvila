// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_payment_notice_detail_receipt.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminPaymentNoticeDetailReceiptCWProxy {
  AdminPaymentNoticeDetailReceipt fileName(String fileName);

  AdminPaymentNoticeDetailReceipt contentType(
    AdminPaymentNoticeDetailReceiptContentTypeEnum contentType,
  );

  AdminPaymentNoticeDetailReceipt sizeBytes(int sizeBytes);

  AdminPaymentNoticeDetailReceipt uploadedUtc(DateTime uploadedUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminPaymentNoticeDetailReceipt(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminPaymentNoticeDetailReceipt(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminPaymentNoticeDetailReceipt call({
    String fileName,
    AdminPaymentNoticeDetailReceiptContentTypeEnum contentType,
    int sizeBytes,
    DateTime uploadedUtc,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminPaymentNoticeDetailReceipt.copyWith(...)` or call `instanceOfAdminPaymentNoticeDetailReceipt.copyWith.fieldName(value)` for a single field.
class _$AdminPaymentNoticeDetailReceiptCWProxyImpl
    implements _$AdminPaymentNoticeDetailReceiptCWProxy {
  const _$AdminPaymentNoticeDetailReceiptCWProxyImpl(this._value);

  final AdminPaymentNoticeDetailReceipt _value;

  @override
  AdminPaymentNoticeDetailReceipt fileName(String fileName) =>
      call(fileName: fileName);

  @override
  AdminPaymentNoticeDetailReceipt contentType(
    AdminPaymentNoticeDetailReceiptContentTypeEnum contentType,
  ) => call(contentType: contentType);

  @override
  AdminPaymentNoticeDetailReceipt sizeBytes(int sizeBytes) =>
      call(sizeBytes: sizeBytes);

  @override
  AdminPaymentNoticeDetailReceipt uploadedUtc(DateTime uploadedUtc) =>
      call(uploadedUtc: uploadedUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminPaymentNoticeDetailReceipt(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminPaymentNoticeDetailReceipt(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminPaymentNoticeDetailReceipt call({
    Object? fileName = const $CopyWithPlaceholder(),
    Object? contentType = const $CopyWithPlaceholder(),
    Object? sizeBytes = const $CopyWithPlaceholder(),
    Object? uploadedUtc = const $CopyWithPlaceholder(),
  }) {
    return AdminPaymentNoticeDetailReceipt(
      fileName: fileName == const $CopyWithPlaceholder() || fileName == null
          ? _value.fileName
          // ignore: cast_nullable_to_non_nullable
          : fileName as String,
      contentType:
          contentType == const $CopyWithPlaceholder() || contentType == null
          ? _value.contentType
          // ignore: cast_nullable_to_non_nullable
          : contentType as AdminPaymentNoticeDetailReceiptContentTypeEnum,
      sizeBytes: sizeBytes == const $CopyWithPlaceholder() || sizeBytes == null
          ? _value.sizeBytes
          // ignore: cast_nullable_to_non_nullable
          : sizeBytes as int,
      uploadedUtc:
          uploadedUtc == const $CopyWithPlaceholder() || uploadedUtc == null
          ? _value.uploadedUtc
          // ignore: cast_nullable_to_non_nullable
          : uploadedUtc as DateTime,
    );
  }
}

extension $AdminPaymentNoticeDetailReceiptCopyWith
    on AdminPaymentNoticeDetailReceipt {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminPaymentNoticeDetailReceipt.copyWith(...)` or `instanceOfAdminPaymentNoticeDetailReceipt.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminPaymentNoticeDetailReceiptCWProxy get copyWith =>
      _$AdminPaymentNoticeDetailReceiptCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminPaymentNoticeDetailReceipt _$AdminPaymentNoticeDetailReceiptFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminPaymentNoticeDetailReceipt', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['fileName', 'contentType', 'sizeBytes', 'uploadedUtc'],
  );
  final val = AdminPaymentNoticeDetailReceipt(
    fileName: $checkedConvert('fileName', (v) => v as String),
    contentType: $checkedConvert(
      'contentType',
      (v) => $enumDecode(
        _$AdminPaymentNoticeDetailReceiptContentTypeEnumEnumMap,
        v,
        unknownValue: AdminPaymentNoticeDetailReceiptContentTypeEnum
            .unknownDefaultOpenApi,
      ),
    ),
    sizeBytes: $checkedConvert('sizeBytes', (v) => (v as num).toInt()),
    uploadedUtc: $checkedConvert(
      'uploadedUtc',
      (v) => DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$AdminPaymentNoticeDetailReceiptToJson(
  AdminPaymentNoticeDetailReceipt instance,
) => <String, dynamic>{
  'fileName': instance.fileName,
  'contentType':
      _$AdminPaymentNoticeDetailReceiptContentTypeEnumEnumMap[instance
          .contentType]!,
  'sizeBytes': instance.sizeBytes,
  'uploadedUtc': instance.uploadedUtc.toIso8601String(),
};

const _$AdminPaymentNoticeDetailReceiptContentTypeEnumEnumMap = {
  AdminPaymentNoticeDetailReceiptContentTypeEnum.applicationSlashPdf:
      'application/pdf',
  AdminPaymentNoticeDetailReceiptContentTypeEnum.imageSlashJpeg: 'image/jpeg',
  AdminPaymentNoticeDetailReceiptContentTypeEnum.imageSlashPng: 'image/png',
  AdminPaymentNoticeDetailReceiptContentTypeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
