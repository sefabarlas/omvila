// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_export_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DataExportRequestCWProxy {
  DataExportRequest email(String? email);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DataExportRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DataExportRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  DataExportRequest call({String? email});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfDataExportRequest.copyWith(...)` or call `instanceOfDataExportRequest.copyWith.fieldName(value)` for a single field.
class _$DataExportRequestCWProxyImpl implements _$DataExportRequestCWProxy {
  const _$DataExportRequestCWProxyImpl(this._value);

  final DataExportRequest _value;

  @override
  DataExportRequest email(String? email) => call(email: email);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DataExportRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DataExportRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  DataExportRequest call({Object? email = const $CopyWithPlaceholder()}) {
    return DataExportRequest(
      email: email == const $CopyWithPlaceholder()
          ? _value.email
          // ignore: cast_nullable_to_non_nullable
          : email as String?,
    );
  }
}

extension $DataExportRequestCopyWith on DataExportRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfDataExportRequest.copyWith(...)` or `instanceOfDataExportRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DataExportRequestCWProxy get copyWith =>
      _$DataExportRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DataExportRequest _$DataExportRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DataExportRequest', json, ($checkedConvert) {
      final val = DataExportRequest(
        email: $checkedConvert('email', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$DataExportRequestToJson(DataExportRequest instance) =>
    <String, dynamic>{'email': ?instance.email};
