// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_export_request_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DataExportRequestResultCWProxy {
  DataExportRequestResult exportId(String exportId);

  DataExportRequestResult status(DataExportRequestResultStatusEnum status);

  DataExportRequestResult requestedUtc(DateTime requestedUtc);

  DataExportRequestResult emailMasked(String emailMasked);

  DataExportRequestResult linkExpiresUtc(DateTime? linkExpiresUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DataExportRequestResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DataExportRequestResult(...).copyWith(id: 12, name: "My name")
  /// ```
  DataExportRequestResult call({
    String exportId,
    DataExportRequestResultStatusEnum status,
    DateTime requestedUtc,
    String emailMasked,
    DateTime? linkExpiresUtc,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfDataExportRequestResult.copyWith(...)` or call `instanceOfDataExportRequestResult.copyWith.fieldName(value)` for a single field.
class _$DataExportRequestResultCWProxyImpl
    implements _$DataExportRequestResultCWProxy {
  const _$DataExportRequestResultCWProxyImpl(this._value);

  final DataExportRequestResult _value;

  @override
  DataExportRequestResult exportId(String exportId) => call(exportId: exportId);

  @override
  DataExportRequestResult status(DataExportRequestResultStatusEnum status) =>
      call(status: status);

  @override
  DataExportRequestResult requestedUtc(DateTime requestedUtc) =>
      call(requestedUtc: requestedUtc);

  @override
  DataExportRequestResult emailMasked(String emailMasked) =>
      call(emailMasked: emailMasked);

  @override
  DataExportRequestResult linkExpiresUtc(DateTime? linkExpiresUtc) =>
      call(linkExpiresUtc: linkExpiresUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DataExportRequestResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DataExportRequestResult(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  DataExportRequestResult call({
    Object? exportId = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? requestedUtc = const $CopyWithPlaceholder(),
    Object? emailMasked = const $CopyWithPlaceholder(),
    Object? linkExpiresUtc = const $CopyWithPlaceholder(),
  }) {
    return DataExportRequestResult(
      exportId: exportId == const $CopyWithPlaceholder() || exportId == null
          ? _value.exportId
          // ignore: cast_nullable_to_non_nullable
          : exportId as String,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as DataExportRequestResultStatusEnum,
      requestedUtc:
          requestedUtc == const $CopyWithPlaceholder() || requestedUtc == null
          ? _value.requestedUtc
          // ignore: cast_nullable_to_non_nullable
          : requestedUtc as DateTime,
      emailMasked:
          emailMasked == const $CopyWithPlaceholder() || emailMasked == null
          ? _value.emailMasked
          // ignore: cast_nullable_to_non_nullable
          : emailMasked as String,
      linkExpiresUtc: linkExpiresUtc == const $CopyWithPlaceholder()
          ? _value.linkExpiresUtc
          // ignore: cast_nullable_to_non_nullable
          : linkExpiresUtc as DateTime?,
    );
  }
}

extension $DataExportRequestResultCopyWith on DataExportRequestResult {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfDataExportRequestResult.copyWith(...)` or `instanceOfDataExportRequestResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DataExportRequestResultCWProxy get copyWith =>
      _$DataExportRequestResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DataExportRequestResult _$DataExportRequestResultFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DataExportRequestResult', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['exportId', 'status', 'requestedUtc', 'emailMasked'],
  );
  final val = DataExportRequestResult(
    exportId: $checkedConvert('exportId', (v) => v as String),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$DataExportRequestResultStatusEnumEnumMap,
        v,
        unknownValue: DataExportRequestResultStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    requestedUtc: $checkedConvert(
      'requestedUtc',
      (v) => DateTime.parse(v as String),
    ),
    emailMasked: $checkedConvert('emailMasked', (v) => v as String),
    linkExpiresUtc: $checkedConvert(
      'linkExpiresUtc',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$DataExportRequestResultToJson(
  DataExportRequestResult instance,
) => <String, dynamic>{
  'exportId': instance.exportId,
  'status': _$DataExportRequestResultStatusEnumEnumMap[instance.status]!,
  'requestedUtc': instance.requestedUtc.toIso8601String(),
  'emailMasked': instance.emailMasked,
  'linkExpiresUtc': ?instance.linkExpiresUtc?.toIso8601String(),
};

const _$DataExportRequestResultStatusEnumEnumMap = {
  DataExportRequestResultStatusEnum.queued: 'Queued',
  DataExportRequestResultStatusEnum.processing: 'Processing',
  DataExportRequestResultStatusEnum.sent: 'Sent',
  DataExportRequestResultStatusEnum.failed: 'Failed',
  DataExportRequestResultStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
