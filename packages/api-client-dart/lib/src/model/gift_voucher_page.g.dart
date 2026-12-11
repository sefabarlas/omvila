// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift_voucher_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GiftVoucherPageCWProxy {
  GiftVoucherPage items(List<GiftVoucherSummary> items);

  GiftVoucherPage nextCursor(String? nextCursor);

  GiftVoucherPage summary(GiftVoucherListSummary summary);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `GiftVoucherPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// GiftVoucherPage(...).copyWith(id: 12, name: "My name")
  /// ```
  GiftVoucherPage call({
    List<GiftVoucherSummary> items,
    String? nextCursor,
    GiftVoucherListSummary summary,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfGiftVoucherPage.copyWith(...)` or call `instanceOfGiftVoucherPage.copyWith.fieldName(value)` for a single field.
class _$GiftVoucherPageCWProxyImpl implements _$GiftVoucherPageCWProxy {
  const _$GiftVoucherPageCWProxyImpl(this._value);

  final GiftVoucherPage _value;

  @override
  GiftVoucherPage items(List<GiftVoucherSummary> items) => call(items: items);

  @override
  GiftVoucherPage nextCursor(String? nextCursor) =>
      call(nextCursor: nextCursor);

  @override
  GiftVoucherPage summary(GiftVoucherListSummary summary) =>
      call(summary: summary);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `GiftVoucherPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// GiftVoucherPage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  GiftVoucherPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
    Object? summary = const $CopyWithPlaceholder(),
  }) {
    return GiftVoucherPage(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<GiftVoucherSummary>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
      summary: summary == const $CopyWithPlaceholder() || summary == null
          ? _value.summary
          // ignore: cast_nullable_to_non_nullable
          : summary as GiftVoucherListSummary,
    );
  }
}

extension $GiftVoucherPageCopyWith on GiftVoucherPage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfGiftVoucherPage.copyWith(...)` or `instanceOfGiftVoucherPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GiftVoucherPageCWProxy get copyWith => _$GiftVoucherPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GiftVoucherPage _$GiftVoucherPageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('GiftVoucherPage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'nextCursor', 'summary']);
      final val = GiftVoucherPage(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map(
                (e) => GiftVoucherSummary.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
        summary: $checkedConvert(
          'summary',
          (v) => GiftVoucherListSummary.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$GiftVoucherPageToJson(GiftVoucherPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextCursor': instance.nextCursor,
      'summary': instance.summary.toJson(),
    };
