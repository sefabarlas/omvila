// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_payment_notice_resolution.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminPaymentNoticeResolutionCWProxy {
  AdminPaymentNoticeResolution message(String? message);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminPaymentNoticeResolution(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminPaymentNoticeResolution(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminPaymentNoticeResolution call({String? message});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminPaymentNoticeResolution.copyWith(...)` or call `instanceOfAdminPaymentNoticeResolution.copyWith.fieldName(value)` for a single field.
class _$AdminPaymentNoticeResolutionCWProxyImpl
    implements _$AdminPaymentNoticeResolutionCWProxy {
  const _$AdminPaymentNoticeResolutionCWProxyImpl(this._value);

  final AdminPaymentNoticeResolution _value;

  @override
  AdminPaymentNoticeResolution message(String? message) =>
      call(message: message);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminPaymentNoticeResolution(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminPaymentNoticeResolution(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminPaymentNoticeResolution call({
    Object? message = const $CopyWithPlaceholder(),
  }) {
    return AdminPaymentNoticeResolution(
      message: message == const $CopyWithPlaceholder()
          ? _value.message
          // ignore: cast_nullable_to_non_nullable
          : message as String?,
    );
  }
}

extension $AdminPaymentNoticeResolutionCopyWith
    on AdminPaymentNoticeResolution {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminPaymentNoticeResolution.copyWith(...)` or `instanceOfAdminPaymentNoticeResolution.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminPaymentNoticeResolutionCWProxy get copyWith =>
      _$AdminPaymentNoticeResolutionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminPaymentNoticeResolution _$AdminPaymentNoticeResolutionFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminPaymentNoticeResolution', json, ($checkedConvert) {
  final val = AdminPaymentNoticeResolution(
    message: $checkedConvert('message', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$AdminPaymentNoticeResolutionToJson(
  AdminPaymentNoticeResolution instance,
) => <String, dynamic>{'message': ?instance.message};
