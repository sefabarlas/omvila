// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_credit_grant.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminCreditGrantCWProxy {
  AdminCreditGrant credits(int credits);

  AdminCreditGrant reason(String reason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminCreditGrant(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminCreditGrant(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminCreditGrant call({int credits, String reason});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminCreditGrant.copyWith(...)` or call `instanceOfAdminCreditGrant.copyWith.fieldName(value)` for a single field.
class _$AdminCreditGrantCWProxyImpl implements _$AdminCreditGrantCWProxy {
  const _$AdminCreditGrantCWProxyImpl(this._value);

  final AdminCreditGrant _value;

  @override
  AdminCreditGrant credits(int credits) => call(credits: credits);

  @override
  AdminCreditGrant reason(String reason) => call(reason: reason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminCreditGrant(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminCreditGrant(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminCreditGrant call({
    Object? credits = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
  }) {
    return AdminCreditGrant(
      credits: credits == const $CopyWithPlaceholder() || credits == null
          ? _value.credits
          // ignore: cast_nullable_to_non_nullable
          : credits as int,
      reason: reason == const $CopyWithPlaceholder() || reason == null
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String,
    );
  }
}

extension $AdminCreditGrantCopyWith on AdminCreditGrant {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminCreditGrant.copyWith(...)` or `instanceOfAdminCreditGrant.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminCreditGrantCWProxy get copyWith => _$AdminCreditGrantCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminCreditGrant _$AdminCreditGrantFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminCreditGrant', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['credits', 'reason']);
      final val = AdminCreditGrant(
        credits: $checkedConvert('credits', (v) => (v as num).toInt()),
        reason: $checkedConvert('reason', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$AdminCreditGrantToJson(AdminCreditGrant instance) =>
    <String, dynamic>{'credits': instance.credits, 'reason': instance.reason};
