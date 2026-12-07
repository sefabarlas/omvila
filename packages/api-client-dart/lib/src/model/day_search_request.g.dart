// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'day_search_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DaySearchRequestCWProxy {
  DaySearchRequest items(List<AppointmentItemRequest> items);

  DaySearchRequest sameStaffForAll(bool? sameStaffForAll);

  DaySearchRequest from(DateTime from);

  DaySearchRequest to(DateTime to);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DaySearchRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DaySearchRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  DaySearchRequest call({
    List<AppointmentItemRequest> items,
    bool? sameStaffForAll,
    DateTime from,
    DateTime to,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfDaySearchRequest.copyWith(...)` or call `instanceOfDaySearchRequest.copyWith.fieldName(value)` for a single field.
class _$DaySearchRequestCWProxyImpl implements _$DaySearchRequestCWProxy {
  const _$DaySearchRequestCWProxyImpl(this._value);

  final DaySearchRequest _value;

  @override
  DaySearchRequest items(List<AppointmentItemRequest> items) =>
      call(items: items);

  @override
  DaySearchRequest sameStaffForAll(bool? sameStaffForAll) =>
      call(sameStaffForAll: sameStaffForAll);

  @override
  DaySearchRequest from(DateTime from) => call(from: from);

  @override
  DaySearchRequest to(DateTime to) => call(to: to);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DaySearchRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DaySearchRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  DaySearchRequest call({
    Object? items = const $CopyWithPlaceholder(),
    Object? sameStaffForAll = const $CopyWithPlaceholder(),
    Object? from = const $CopyWithPlaceholder(),
    Object? to = const $CopyWithPlaceholder(),
  }) {
    return DaySearchRequest(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<AppointmentItemRequest>,
      sameStaffForAll: sameStaffForAll == const $CopyWithPlaceholder()
          ? _value.sameStaffForAll
          // ignore: cast_nullable_to_non_nullable
          : sameStaffForAll as bool?,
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

extension $DaySearchRequestCopyWith on DaySearchRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfDaySearchRequest.copyWith(...)` or `instanceOfDaySearchRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DaySearchRequestCWProxy get copyWith => _$DaySearchRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DaySearchRequest _$DaySearchRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DaySearchRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'from', 'to']);
      final val = DaySearchRequest(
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

Map<String, dynamic> _$DaySearchRequestToJson(DaySearchRequest instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'sameStaffForAll': ?instance.sameStaffForAll,
      'from': const DateOnlyConverter().toJson(instance.from),
      'to': const DateOnlyConverter().toJson(instance.to),
    };
