// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_list_rebook_due_customers200_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageListRebookDueCustomers200ResponseCWProxy {
  ManageListRebookDueCustomers200Response items(List<RebookDueCustomer> items);

  ManageListRebookDueCustomers200Response nextCursor(String? nextCursor);

  ManageListRebookDueCustomers200Response total(int total);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageListRebookDueCustomers200Response(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageListRebookDueCustomers200Response(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageListRebookDueCustomers200Response call({
    List<RebookDueCustomer> items,
    String? nextCursor,
    int total,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageListRebookDueCustomers200Response.copyWith(...)` or call `instanceOfManageListRebookDueCustomers200Response.copyWith.fieldName(value)` for a single field.
class _$ManageListRebookDueCustomers200ResponseCWProxyImpl
    implements _$ManageListRebookDueCustomers200ResponseCWProxy {
  const _$ManageListRebookDueCustomers200ResponseCWProxyImpl(this._value);

  final ManageListRebookDueCustomers200Response _value;

  @override
  ManageListRebookDueCustomers200Response items(
    List<RebookDueCustomer> items,
  ) => call(items: items);

  @override
  ManageListRebookDueCustomers200Response nextCursor(String? nextCursor) =>
      call(nextCursor: nextCursor);

  @override
  ManageListRebookDueCustomers200Response total(int total) =>
      call(total: total);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageListRebookDueCustomers200Response(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageListRebookDueCustomers200Response(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageListRebookDueCustomers200Response call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
    Object? total = const $CopyWithPlaceholder(),
  }) {
    return ManageListRebookDueCustomers200Response(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<RebookDueCustomer>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
      total: total == const $CopyWithPlaceholder() || total == null
          ? _value.total
          // ignore: cast_nullable_to_non_nullable
          : total as int,
    );
  }
}

extension $ManageListRebookDueCustomers200ResponseCopyWith
    on ManageListRebookDueCustomers200Response {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageListRebookDueCustomers200Response.copyWith(...)` or `instanceOfManageListRebookDueCustomers200Response.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageListRebookDueCustomers200ResponseCWProxy get copyWith =>
      _$ManageListRebookDueCustomers200ResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageListRebookDueCustomers200Response
_$ManageListRebookDueCustomers200ResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ManageListRebookDueCustomers200Response', json, (
      $checkedConvert,
    ) {
      $checkKeys(json, requiredKeys: const ['items', 'nextCursor', 'total']);
      final val = ManageListRebookDueCustomers200Response(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => RebookDueCustomer.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
        total: $checkedConvert('total', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$ManageListRebookDueCustomers200ResponseToJson(
  ManageListRebookDueCustomers200Response instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': instance.nextCursor,
  'total': instance.total,
};
