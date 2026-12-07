// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_consent_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeConsentListCWProxy {
  MeConsentList items(List<MeConsent> items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeConsentList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeConsentList(...).copyWith(id: 12, name: "My name")
  /// ```
  MeConsentList call({List<MeConsent> items});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMeConsentList.copyWith(...)` or call `instanceOfMeConsentList.copyWith.fieldName(value)` for a single field.
class _$MeConsentListCWProxyImpl implements _$MeConsentListCWProxy {
  const _$MeConsentListCWProxyImpl(this._value);

  final MeConsentList _value;

  @override
  MeConsentList items(List<MeConsent> items) => call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeConsentList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeConsentList(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MeConsentList call({Object? items = const $CopyWithPlaceholder()}) {
    return MeConsentList(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<MeConsent>,
    );
  }
}

extension $MeConsentListCopyWith on MeConsentList {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMeConsentList.copyWith(...)` or `instanceOfMeConsentList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeConsentListCWProxy get copyWith => _$MeConsentListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeConsentList _$MeConsentListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MeConsentList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = MeConsentList(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => MeConsent.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$MeConsentListToJson(MeConsentList instance) =>
    <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
