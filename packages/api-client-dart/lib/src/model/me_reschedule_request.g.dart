// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_reschedule_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeRescheduleRequestCWProxy {
  MeRescheduleRequest startUtc(DateTime startUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeRescheduleRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeRescheduleRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  MeRescheduleRequest call({DateTime startUtc});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMeRescheduleRequest.copyWith(...)` or call `instanceOfMeRescheduleRequest.copyWith.fieldName(value)` for a single field.
class _$MeRescheduleRequestCWProxyImpl implements _$MeRescheduleRequestCWProxy {
  const _$MeRescheduleRequestCWProxyImpl(this._value);

  final MeRescheduleRequest _value;

  @override
  MeRescheduleRequest startUtc(DateTime startUtc) => call(startUtc: startUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeRescheduleRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeRescheduleRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MeRescheduleRequest call({Object? startUtc = const $CopyWithPlaceholder()}) {
    return MeRescheduleRequest(
      startUtc: startUtc == const $CopyWithPlaceholder() || startUtc == null
          ? _value.startUtc
          // ignore: cast_nullable_to_non_nullable
          : startUtc as DateTime,
    );
  }
}

extension $MeRescheduleRequestCopyWith on MeRescheduleRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMeRescheduleRequest.copyWith(...)` or `instanceOfMeRescheduleRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeRescheduleRequestCWProxy get copyWith =>
      _$MeRescheduleRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeRescheduleRequest _$MeRescheduleRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MeRescheduleRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['startUtc']);
      final val = MeRescheduleRequest(
        startUtc: $checkedConvert(
          'startUtc',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$MeRescheduleRequestToJson(
  MeRescheduleRequest instance,
) => <String, dynamic>{'startUtc': instance.startUtc.toIso8601String()};
