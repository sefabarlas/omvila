// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_search_reschedule_slots_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicSearchRescheduleSlotsRequestCWProxy {
  PublicSearchRescheduleSlotsRequest date(DateTime date);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicSearchRescheduleSlotsRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicSearchRescheduleSlotsRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicSearchRescheduleSlotsRequest call({DateTime date});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicSearchRescheduleSlotsRequest.copyWith(...)` or call `instanceOfPublicSearchRescheduleSlotsRequest.copyWith.fieldName(value)` for a single field.
class _$PublicSearchRescheduleSlotsRequestCWProxyImpl
    implements _$PublicSearchRescheduleSlotsRequestCWProxy {
  const _$PublicSearchRescheduleSlotsRequestCWProxyImpl(this._value);

  final PublicSearchRescheduleSlotsRequest _value;

  @override
  PublicSearchRescheduleSlotsRequest date(DateTime date) => call(date: date);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicSearchRescheduleSlotsRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicSearchRescheduleSlotsRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicSearchRescheduleSlotsRequest call({
    Object? date = const $CopyWithPlaceholder(),
  }) {
    return PublicSearchRescheduleSlotsRequest(
      date: date == const $CopyWithPlaceholder() || date == null
          ? _value.date
          // ignore: cast_nullable_to_non_nullable
          : date as DateTime,
    );
  }
}

extension $PublicSearchRescheduleSlotsRequestCopyWith
    on PublicSearchRescheduleSlotsRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicSearchRescheduleSlotsRequest.copyWith(...)` or `instanceOfPublicSearchRescheduleSlotsRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicSearchRescheduleSlotsRequestCWProxy get copyWith =>
      _$PublicSearchRescheduleSlotsRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicSearchRescheduleSlotsRequest _$PublicSearchRescheduleSlotsRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PublicSearchRescheduleSlotsRequest', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['date']);
  final val = PublicSearchRescheduleSlotsRequest(
    date: $checkedConvert(
      'date',
      (v) => const DateOnlyConverter().fromJson(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$PublicSearchRescheduleSlotsRequestToJson(
  PublicSearchRescheduleSlotsRequest instance,
) => <String, dynamic>{'date': const DateOnlyConverter().toJson(instance.date)};
