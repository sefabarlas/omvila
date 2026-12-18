// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brand_closure_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BrandClosureRequestCWProxy {
  BrandClosureRequest id(String id);

  BrandClosureRequest status(BrandClosureRequestStatus status);

  BrandClosureRequest requestedUtc(DateTime requestedUtc);

  BrandClosureRequest notifyEmail(String? notifyEmail);

  BrandClosureRequest archiveAfterDays(int archiveAfterDays);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BrandClosureRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BrandClosureRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  BrandClosureRequest call({
    String id,
    BrandClosureRequestStatus status,
    DateTime requestedUtc,
    String? notifyEmail,
    int archiveAfterDays,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfBrandClosureRequest.copyWith(...)` or call `instanceOfBrandClosureRequest.copyWith.fieldName(value)` for a single field.
class _$BrandClosureRequestCWProxyImpl implements _$BrandClosureRequestCWProxy {
  const _$BrandClosureRequestCWProxyImpl(this._value);

  final BrandClosureRequest _value;

  @override
  BrandClosureRequest id(String id) => call(id: id);

  @override
  BrandClosureRequest status(BrandClosureRequestStatus status) =>
      call(status: status);

  @override
  BrandClosureRequest requestedUtc(DateTime requestedUtc) =>
      call(requestedUtc: requestedUtc);

  @override
  BrandClosureRequest notifyEmail(String? notifyEmail) =>
      call(notifyEmail: notifyEmail);

  @override
  BrandClosureRequest archiveAfterDays(int archiveAfterDays) =>
      call(archiveAfterDays: archiveAfterDays);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BrandClosureRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BrandClosureRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  BrandClosureRequest call({
    Object? id = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? requestedUtc = const $CopyWithPlaceholder(),
    Object? notifyEmail = const $CopyWithPlaceholder(),
    Object? archiveAfterDays = const $CopyWithPlaceholder(),
  }) {
    return BrandClosureRequest(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as BrandClosureRequestStatus,
      requestedUtc:
          requestedUtc == const $CopyWithPlaceholder() || requestedUtc == null
          ? _value.requestedUtc
          // ignore: cast_nullable_to_non_nullable
          : requestedUtc as DateTime,
      notifyEmail: notifyEmail == const $CopyWithPlaceholder()
          ? _value.notifyEmail
          // ignore: cast_nullable_to_non_nullable
          : notifyEmail as String?,
      archiveAfterDays:
          archiveAfterDays == const $CopyWithPlaceholder() ||
              archiveAfterDays == null
          ? _value.archiveAfterDays
          // ignore: cast_nullable_to_non_nullable
          : archiveAfterDays as int,
    );
  }
}

extension $BrandClosureRequestCopyWith on BrandClosureRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfBrandClosureRequest.copyWith(...)` or `instanceOfBrandClosureRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BrandClosureRequestCWProxy get copyWith =>
      _$BrandClosureRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BrandClosureRequest _$BrandClosureRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BrandClosureRequest', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'status',
          'requestedUtc',
          'notifyEmail',
          'archiveAfterDays',
        ],
      );
      final val = BrandClosureRequest(
        id: $checkedConvert('id', (v) => v as String),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(
            _$BrandClosureRequestStatusEnumMap,
            v,
            unknownValue: BrandClosureRequestStatus.unknownDefaultOpenApi,
          ),
        ),
        requestedUtc: $checkedConvert(
          'requestedUtc',
          (v) => DateTime.parse(v as String),
        ),
        notifyEmail: $checkedConvert('notifyEmail', (v) => v as String?),
        archiveAfterDays: $checkedConvert(
          'archiveAfterDays',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$BrandClosureRequestToJson(
  BrandClosureRequest instance,
) => <String, dynamic>{
  'id': instance.id,
  'status': _$BrandClosureRequestStatusEnumMap[instance.status]!,
  'requestedUtc': instance.requestedUtc.toIso8601String(),
  'notifyEmail': instance.notifyEmail,
  'archiveAfterDays': instance.archiveAfterDays,
};

const _$BrandClosureRequestStatusEnumMap = {
  BrandClosureRequestStatus.pending: 'Pending',
  BrandClosureRequestStatus.completed: 'Completed',
  BrandClosureRequestStatus.rejected: 'Rejected',
  BrandClosureRequestStatus.unknownDefaultOpenApi: 'unknown_default_open_api',
};
