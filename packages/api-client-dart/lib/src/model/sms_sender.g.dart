// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sms_sender.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SmsSenderCWProxy {
  SmsSender name(String? name);

  SmsSender status(SmsSenderStatus status);

  SmsSender effectiveName(String effectiveName);

  SmsSender submittedUtc(DateTime? submittedUtc);

  SmsSender decidedUtc(DateTime? decidedUtc);

  SmsSender rejectionReason(String? rejectionReason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SmsSender(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SmsSender(...).copyWith(id: 12, name: "My name")
  /// ```
  SmsSender call({
    String? name,
    SmsSenderStatus status,
    String effectiveName,
    DateTime? submittedUtc,
    DateTime? decidedUtc,
    String? rejectionReason,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfSmsSender.copyWith(...)` or call `instanceOfSmsSender.copyWith.fieldName(value)` for a single field.
class _$SmsSenderCWProxyImpl implements _$SmsSenderCWProxy {
  const _$SmsSenderCWProxyImpl(this._value);

  final SmsSender _value;

  @override
  SmsSender name(String? name) => call(name: name);

  @override
  SmsSender status(SmsSenderStatus status) => call(status: status);

  @override
  SmsSender effectiveName(String effectiveName) =>
      call(effectiveName: effectiveName);

  @override
  SmsSender submittedUtc(DateTime? submittedUtc) =>
      call(submittedUtc: submittedUtc);

  @override
  SmsSender decidedUtc(DateTime? decidedUtc) => call(decidedUtc: decidedUtc);

  @override
  SmsSender rejectionReason(String? rejectionReason) =>
      call(rejectionReason: rejectionReason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SmsSender(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SmsSender(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  SmsSender call({
    Object? name = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? effectiveName = const $CopyWithPlaceholder(),
    Object? submittedUtc = const $CopyWithPlaceholder(),
    Object? decidedUtc = const $CopyWithPlaceholder(),
    Object? rejectionReason = const $CopyWithPlaceholder(),
  }) {
    return SmsSender(
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String?,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as SmsSenderStatus,
      effectiveName:
          effectiveName == const $CopyWithPlaceholder() || effectiveName == null
          ? _value.effectiveName
          // ignore: cast_nullable_to_non_nullable
          : effectiveName as String,
      submittedUtc: submittedUtc == const $CopyWithPlaceholder()
          ? _value.submittedUtc
          // ignore: cast_nullable_to_non_nullable
          : submittedUtc as DateTime?,
      decidedUtc: decidedUtc == const $CopyWithPlaceholder()
          ? _value.decidedUtc
          // ignore: cast_nullable_to_non_nullable
          : decidedUtc as DateTime?,
      rejectionReason: rejectionReason == const $CopyWithPlaceholder()
          ? _value.rejectionReason
          // ignore: cast_nullable_to_non_nullable
          : rejectionReason as String?,
    );
  }
}

extension $SmsSenderCopyWith on SmsSender {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfSmsSender.copyWith(...)` or `instanceOfSmsSender.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SmsSenderCWProxy get copyWith => _$SmsSenderCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SmsSender _$SmsSenderFromJson(Map<String, dynamic> json) => $checkedCreate(
  'SmsSender',
  json,
  ($checkedConvert) {
    $checkKeys(json, requiredKeys: const ['name', 'status', 'effectiveName']);
    final val = SmsSender(
      name: $checkedConvert('name', (v) => v as String?),
      status: $checkedConvert(
        'status',
        (v) => $enumDecode(
          _$SmsSenderStatusEnumMap,
          v,
          unknownValue: SmsSenderStatus.unknownDefaultOpenApi,
        ),
      ),
      effectiveName: $checkedConvert('effectiveName', (v) => v as String),
      submittedUtc: $checkedConvert(
        'submittedUtc',
        (v) => v == null ? null : DateTime.parse(v as String),
      ),
      decidedUtc: $checkedConvert(
        'decidedUtc',
        (v) => v == null ? null : DateTime.parse(v as String),
      ),
      rejectionReason: $checkedConvert('rejectionReason', (v) => v as String?),
    );
    return val;
  },
);

Map<String, dynamic> _$SmsSenderToJson(SmsSender instance) => <String, dynamic>{
  'name': instance.name,
  'status': _$SmsSenderStatusEnumMap[instance.status]!,
  'effectiveName': instance.effectiveName,
  'submittedUtc': ?instance.submittedUtc?.toIso8601String(),
  'decidedUtc': ?instance.decidedUtc?.toIso8601String(),
  'rejectionReason': ?instance.rejectionReason,
};

const _$SmsSenderStatusEnumMap = {
  SmsSenderStatus.none: 'None',
  SmsSenderStatus.pending: 'Pending',
  SmsSenderStatus.approved: 'Approved',
  SmsSenderStatus.rejected: 'Rejected',
  SmsSenderStatus.unknownDefaultOpenApi: 'unknown_default_open_api',
};
