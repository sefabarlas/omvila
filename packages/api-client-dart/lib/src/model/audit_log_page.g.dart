// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_log_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AuditLogPageCWProxy {
  AuditLogPage items(List<AuditLogEntry> items);

  AuditLogPage nextCursor(String? nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AuditLogPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AuditLogPage(...).copyWith(id: 12, name: "My name")
  /// ```
  AuditLogPage call({List<AuditLogEntry> items, String? nextCursor});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAuditLogPage.copyWith(...)` or call `instanceOfAuditLogPage.copyWith.fieldName(value)` for a single field.
class _$AuditLogPageCWProxyImpl implements _$AuditLogPageCWProxy {
  const _$AuditLogPageCWProxyImpl(this._value);

  final AuditLogPage _value;

  @override
  AuditLogPage items(List<AuditLogEntry> items) => call(items: items);

  @override
  AuditLogPage nextCursor(String? nextCursor) => call(nextCursor: nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AuditLogPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AuditLogPage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AuditLogPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return AuditLogPage(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<AuditLogEntry>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $AuditLogPageCopyWith on AuditLogPage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAuditLogPage.copyWith(...)` or `instanceOfAuditLogPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AuditLogPageCWProxy get copyWith => _$AuditLogPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuditLogPage _$AuditLogPageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AuditLogPage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
      final val = AuditLogPage(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => AuditLogEntry.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$AuditLogPageToJson(AuditLogPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextCursor': instance.nextCursor,
    };
