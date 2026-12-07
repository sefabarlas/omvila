// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_appointment_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeAppointmentPageCWProxy {
  MeAppointmentPage items(List<MeAppointmentSummary> items);

  MeAppointmentPage nextCursor(String? nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeAppointmentPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeAppointmentPage(...).copyWith(id: 12, name: "My name")
  /// ```
  MeAppointmentPage call({
    List<MeAppointmentSummary> items,
    String? nextCursor,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMeAppointmentPage.copyWith(...)` or call `instanceOfMeAppointmentPage.copyWith.fieldName(value)` for a single field.
class _$MeAppointmentPageCWProxyImpl implements _$MeAppointmentPageCWProxy {
  const _$MeAppointmentPageCWProxyImpl(this._value);

  final MeAppointmentPage _value;

  @override
  MeAppointmentPage items(List<MeAppointmentSummary> items) =>
      call(items: items);

  @override
  MeAppointmentPage nextCursor(String? nextCursor) =>
      call(nextCursor: nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeAppointmentPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeAppointmentPage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MeAppointmentPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return MeAppointmentPage(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<MeAppointmentSummary>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $MeAppointmentPageCopyWith on MeAppointmentPage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMeAppointmentPage.copyWith(...)` or `instanceOfMeAppointmentPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeAppointmentPageCWProxy get copyWith =>
      _$MeAppointmentPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeAppointmentPage _$MeAppointmentPageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MeAppointmentPage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
      final val = MeAppointmentPage(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map(
                (e) => MeAppointmentSummary.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$MeAppointmentPageToJson(MeAppointmentPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextCursor': instance.nextCursor,
    };
