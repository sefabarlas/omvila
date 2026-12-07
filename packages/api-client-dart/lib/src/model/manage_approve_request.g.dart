// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_approve_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageApproveRequestCWProxy {
  ManageApproveRequest waiveDeposit(bool? waiveDeposit);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageApproveRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageApproveRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageApproveRequest call({bool? waiveDeposit});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageApproveRequest.copyWith(...)` or call `instanceOfManageApproveRequest.copyWith.fieldName(value)` for a single field.
class _$ManageApproveRequestCWProxyImpl
    implements _$ManageApproveRequestCWProxy {
  const _$ManageApproveRequestCWProxyImpl(this._value);

  final ManageApproveRequest _value;

  @override
  ManageApproveRequest waiveDeposit(bool? waiveDeposit) =>
      call(waiveDeposit: waiveDeposit);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageApproveRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageApproveRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageApproveRequest call({
    Object? waiveDeposit = const $CopyWithPlaceholder(),
  }) {
    return ManageApproveRequest(
      waiveDeposit: waiveDeposit == const $CopyWithPlaceholder()
          ? _value.waiveDeposit
          // ignore: cast_nullable_to_non_nullable
          : waiveDeposit as bool?,
    );
  }
}

extension $ManageApproveRequestCopyWith on ManageApproveRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageApproveRequest.copyWith(...)` or `instanceOfManageApproveRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageApproveRequestCWProxy get copyWith =>
      _$ManageApproveRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageApproveRequest _$ManageApproveRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ManageApproveRequest', json, ($checkedConvert) {
  final val = ManageApproveRequest(
    waiveDeposit: $checkedConvert('waiveDeposit', (v) => v as bool? ?? false),
  );
  return val;
});

Map<String, dynamic> _$ManageApproveRequestToJson(
  ManageApproveRequest instance,
) => <String, dynamic>{'waiveDeposit': ?instance.waiveDeposit};
