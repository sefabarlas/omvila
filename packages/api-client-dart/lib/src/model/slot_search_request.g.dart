// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'slot_search_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SlotSearchRequestCWProxy {
  SlotSearchRequest items(List<AppointmentItemRequest> items);

  SlotSearchRequest sameStaffForAll(bool? sameStaffForAll);

  SlotSearchRequest date(DateTime date);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SlotSearchRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SlotSearchRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  SlotSearchRequest call({
    List<AppointmentItemRequest> items,
    bool? sameStaffForAll,
    DateTime date,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfSlotSearchRequest.copyWith(...)` or call `instanceOfSlotSearchRequest.copyWith.fieldName(value)` for a single field.
class _$SlotSearchRequestCWProxyImpl implements _$SlotSearchRequestCWProxy {
  const _$SlotSearchRequestCWProxyImpl(this._value);

  final SlotSearchRequest _value;

  @override
  SlotSearchRequest items(List<AppointmentItemRequest> items) =>
      call(items: items);

  @override
  SlotSearchRequest sameStaffForAll(bool? sameStaffForAll) =>
      call(sameStaffForAll: sameStaffForAll);

  @override
  SlotSearchRequest date(DateTime date) => call(date: date);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SlotSearchRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SlotSearchRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  SlotSearchRequest call({
    Object? items = const $CopyWithPlaceholder(),
    Object? sameStaffForAll = const $CopyWithPlaceholder(),
    Object? date = const $CopyWithPlaceholder(),
  }) {
    return SlotSearchRequest(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<AppointmentItemRequest>,
      sameStaffForAll: sameStaffForAll == const $CopyWithPlaceholder()
          ? _value.sameStaffForAll
          // ignore: cast_nullable_to_non_nullable
          : sameStaffForAll as bool?,
      date: date == const $CopyWithPlaceholder() || date == null
          ? _value.date
          // ignore: cast_nullable_to_non_nullable
          : date as DateTime,
    );
  }
}

extension $SlotSearchRequestCopyWith on SlotSearchRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfSlotSearchRequest.copyWith(...)` or `instanceOfSlotSearchRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SlotSearchRequestCWProxy get copyWith =>
      _$SlotSearchRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SlotSearchRequest _$SlotSearchRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SlotSearchRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'date']);
      final val = SlotSearchRequest(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map(
                (e) =>
                    AppointmentItemRequest.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
        sameStaffForAll: $checkedConvert(
          'sameStaffForAll',
          (v) => v as bool? ?? true,
        ),
        date: $checkedConvert(
          'date',
          (v) => const DateOnlyConverter().fromJson(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SlotSearchRequestToJson(SlotSearchRequest instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'sameStaffForAll': ?instance.sameStaffForAll,
      'date': const DateOnlyConverter().toJson(instance.date),
    };
