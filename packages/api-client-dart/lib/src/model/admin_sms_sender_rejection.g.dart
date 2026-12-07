// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_sms_sender_rejection.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminSmsSenderRejectionCWProxy {
  AdminSmsSenderRejection reason(String reason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminSmsSenderRejection(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminSmsSenderRejection(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminSmsSenderRejection call({String reason});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminSmsSenderRejection.copyWith(...)` or call `instanceOfAdminSmsSenderRejection.copyWith.fieldName(value)` for a single field.
class _$AdminSmsSenderRejectionCWProxyImpl
    implements _$AdminSmsSenderRejectionCWProxy {
  const _$AdminSmsSenderRejectionCWProxyImpl(this._value);

  final AdminSmsSenderRejection _value;

  @override
  AdminSmsSenderRejection reason(String reason) => call(reason: reason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminSmsSenderRejection(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminSmsSenderRejection(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminSmsSenderRejection call({
    Object? reason = const $CopyWithPlaceholder(),
  }) {
    return AdminSmsSenderRejection(
      reason: reason == const $CopyWithPlaceholder() || reason == null
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String,
    );
  }
}

extension $AdminSmsSenderRejectionCopyWith on AdminSmsSenderRejection {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminSmsSenderRejection.copyWith(...)` or `instanceOfAdminSmsSenderRejection.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminSmsSenderRejectionCWProxy get copyWith =>
      _$AdminSmsSenderRejectionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminSmsSenderRejection _$AdminSmsSenderRejectionFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminSmsSenderRejection', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['reason']);
  final val = AdminSmsSenderRejection(
    reason: $checkedConvert('reason', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$AdminSmsSenderRejectionToJson(
  AdminSmsSenderRejection instance,
) => <String, dynamic>{'reason': instance.reason};
