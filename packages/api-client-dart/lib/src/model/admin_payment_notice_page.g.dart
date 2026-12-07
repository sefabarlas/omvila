// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_payment_notice_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminPaymentNoticePageCWProxy {
  AdminPaymentNoticePage items(List<PaymentNoticeSummary> items);

  AdminPaymentNoticePage nextCursor(String? nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminPaymentNoticePage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminPaymentNoticePage(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminPaymentNoticePage call({
    List<PaymentNoticeSummary> items,
    String? nextCursor,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminPaymentNoticePage.copyWith(...)` or call `instanceOfAdminPaymentNoticePage.copyWith.fieldName(value)` for a single field.
class _$AdminPaymentNoticePageCWProxyImpl
    implements _$AdminPaymentNoticePageCWProxy {
  const _$AdminPaymentNoticePageCWProxyImpl(this._value);

  final AdminPaymentNoticePage _value;

  @override
  AdminPaymentNoticePage items(List<PaymentNoticeSummary> items) =>
      call(items: items);

  @override
  AdminPaymentNoticePage nextCursor(String? nextCursor) =>
      call(nextCursor: nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminPaymentNoticePage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminPaymentNoticePage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminPaymentNoticePage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return AdminPaymentNoticePage(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<PaymentNoticeSummary>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $AdminPaymentNoticePageCopyWith on AdminPaymentNoticePage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminPaymentNoticePage.copyWith(...)` or `instanceOfAdminPaymentNoticePage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminPaymentNoticePageCWProxy get copyWith =>
      _$AdminPaymentNoticePageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminPaymentNoticePage _$AdminPaymentNoticePageFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminPaymentNoticePage', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
  final val = AdminPaymentNoticePage(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map((e) => PaymentNoticeSummary.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$AdminPaymentNoticePageToJson(
  AdminPaymentNoticePage instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': instance.nextCursor,
};
