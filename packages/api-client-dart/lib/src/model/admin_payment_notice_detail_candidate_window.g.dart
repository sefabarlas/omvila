// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_payment_notice_detail_candidate_window.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminPaymentNoticeDetailCandidateWindowCWProxy {
  AdminPaymentNoticeDetailCandidateWindow from(DateTime from);

  AdminPaymentNoticeDetailCandidateWindow to(DateTime to);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminPaymentNoticeDetailCandidateWindow(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminPaymentNoticeDetailCandidateWindow(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminPaymentNoticeDetailCandidateWindow call({DateTime from, DateTime to});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminPaymentNoticeDetailCandidateWindow.copyWith(...)` or call `instanceOfAdminPaymentNoticeDetailCandidateWindow.copyWith.fieldName(value)` for a single field.
class _$AdminPaymentNoticeDetailCandidateWindowCWProxyImpl
    implements _$AdminPaymentNoticeDetailCandidateWindowCWProxy {
  const _$AdminPaymentNoticeDetailCandidateWindowCWProxyImpl(this._value);

  final AdminPaymentNoticeDetailCandidateWindow _value;

  @override
  AdminPaymentNoticeDetailCandidateWindow from(DateTime from) =>
      call(from: from);

  @override
  AdminPaymentNoticeDetailCandidateWindow to(DateTime to) => call(to: to);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminPaymentNoticeDetailCandidateWindow(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminPaymentNoticeDetailCandidateWindow(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminPaymentNoticeDetailCandidateWindow call({
    Object? from = const $CopyWithPlaceholder(),
    Object? to = const $CopyWithPlaceholder(),
  }) {
    return AdminPaymentNoticeDetailCandidateWindow(
      from: from == const $CopyWithPlaceholder() || from == null
          ? _value.from
          // ignore: cast_nullable_to_non_nullable
          : from as DateTime,
      to: to == const $CopyWithPlaceholder() || to == null
          ? _value.to
          // ignore: cast_nullable_to_non_nullable
          : to as DateTime,
    );
  }
}

extension $AdminPaymentNoticeDetailCandidateWindowCopyWith
    on AdminPaymentNoticeDetailCandidateWindow {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminPaymentNoticeDetailCandidateWindow.copyWith(...)` or `instanceOfAdminPaymentNoticeDetailCandidateWindow.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminPaymentNoticeDetailCandidateWindowCWProxy get copyWith =>
      _$AdminPaymentNoticeDetailCandidateWindowCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminPaymentNoticeDetailCandidateWindow
_$AdminPaymentNoticeDetailCandidateWindowFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminPaymentNoticeDetailCandidateWindow', json, (
      $checkedConvert,
    ) {
      $checkKeys(json, requiredKeys: const ['from', 'to']);
      final val = AdminPaymentNoticeDetailCandidateWindow(
        from: $checkedConvert(
          'from',
          (v) => const DateOnlyConverter().fromJson(v as String),
        ),
        to: $checkedConvert(
          'to',
          (v) => const DateOnlyConverter().fromJson(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AdminPaymentNoticeDetailCandidateWindowToJson(
  AdminPaymentNoticeDetailCandidateWindow instance,
) => <String, dynamic>{
  'from': const DateOnlyConverter().toJson(instance.from),
  'to': const DateOnlyConverter().toJson(instance.to),
};
