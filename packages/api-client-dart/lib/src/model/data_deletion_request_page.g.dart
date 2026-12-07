// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_deletion_request_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DataDeletionRequestPageCWProxy {
  DataDeletionRequestPage items(List<DataDeletionRequestView> items);

  DataDeletionRequestPage nextCursor(String? nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DataDeletionRequestPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DataDeletionRequestPage(...).copyWith(id: 12, name: "My name")
  /// ```
  DataDeletionRequestPage call({
    List<DataDeletionRequestView> items,
    String? nextCursor,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfDataDeletionRequestPage.copyWith(...)` or call `instanceOfDataDeletionRequestPage.copyWith.fieldName(value)` for a single field.
class _$DataDeletionRequestPageCWProxyImpl
    implements _$DataDeletionRequestPageCWProxy {
  const _$DataDeletionRequestPageCWProxyImpl(this._value);

  final DataDeletionRequestPage _value;

  @override
  DataDeletionRequestPage items(List<DataDeletionRequestView> items) =>
      call(items: items);

  @override
  DataDeletionRequestPage nextCursor(String? nextCursor) =>
      call(nextCursor: nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DataDeletionRequestPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DataDeletionRequestPage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  DataDeletionRequestPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return DataDeletionRequestPage(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<DataDeletionRequestView>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $DataDeletionRequestPageCopyWith on DataDeletionRequestPage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfDataDeletionRequestPage.copyWith(...)` or `instanceOfDataDeletionRequestPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DataDeletionRequestPageCWProxy get copyWith =>
      _$DataDeletionRequestPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DataDeletionRequestPage _$DataDeletionRequestPageFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DataDeletionRequestPage', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
  final val = DataDeletionRequestPage(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map(
            (e) => DataDeletionRequestView.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$DataDeletionRequestPageToJson(
  DataDeletionRequestPage instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': instance.nextCursor,
};
