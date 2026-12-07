// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sms_sender_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SmsSenderRequestCWProxy {
  SmsSenderRequest name(String name);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SmsSenderRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SmsSenderRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  SmsSenderRequest call({String name});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfSmsSenderRequest.copyWith(...)` or call `instanceOfSmsSenderRequest.copyWith.fieldName(value)` for a single field.
class _$SmsSenderRequestCWProxyImpl implements _$SmsSenderRequestCWProxy {
  const _$SmsSenderRequestCWProxyImpl(this._value);

  final SmsSenderRequest _value;

  @override
  SmsSenderRequest name(String name) => call(name: name);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SmsSenderRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SmsSenderRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  SmsSenderRequest call({Object? name = const $CopyWithPlaceholder()}) {
    return SmsSenderRequest(
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
    );
  }
}

extension $SmsSenderRequestCopyWith on SmsSenderRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfSmsSenderRequest.copyWith(...)` or `instanceOfSmsSenderRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SmsSenderRequestCWProxy get copyWith => _$SmsSenderRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SmsSenderRequest _$SmsSenderRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SmsSenderRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name']);
      final val = SmsSenderRequest(
        name: $checkedConvert('name', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$SmsSenderRequestToJson(SmsSenderRequest instance) =>
    <String, dynamic>{'name': instance.name};
