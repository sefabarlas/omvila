// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_payment_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MePaymentPageCWProxy {
  MePaymentPage items(List<MePaymentRow> items);

  MePaymentPage nextCursor(String? nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MePaymentPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MePaymentPage(...).copyWith(id: 12, name: "My name")
  /// ```
  MePaymentPage call({List<MePaymentRow> items, String? nextCursor});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMePaymentPage.copyWith(...)` or call `instanceOfMePaymentPage.copyWith.fieldName(value)` for a single field.
class _$MePaymentPageCWProxyImpl implements _$MePaymentPageCWProxy {
  const _$MePaymentPageCWProxyImpl(this._value);

  final MePaymentPage _value;

  @override
  MePaymentPage items(List<MePaymentRow> items) => call(items: items);

  @override
  MePaymentPage nextCursor(String? nextCursor) => call(nextCursor: nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MePaymentPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MePaymentPage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MePaymentPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return MePaymentPage(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<MePaymentRow>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $MePaymentPageCopyWith on MePaymentPage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMePaymentPage.copyWith(...)` or `instanceOfMePaymentPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MePaymentPageCWProxy get copyWith => _$MePaymentPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MePaymentPage _$MePaymentPageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MePaymentPage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
      final val = MePaymentPage(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => MePaymentRow.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$MePaymentPageToJson(MePaymentPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextCursor': instance.nextCursor,
    };
