// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_package_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MePackageListCWProxy {
  MePackageList activeCount(int activeCount);

  MePackageList items(List<MePackage> items);

  MePackageList loyaltyCards(List<MeLoyaltyCard>? loyaltyCards);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MePackageList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MePackageList(...).copyWith(id: 12, name: "My name")
  /// ```
  MePackageList call({
    int activeCount,
    List<MePackage> items,
    List<MeLoyaltyCard>? loyaltyCards,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMePackageList.copyWith(...)` or call `instanceOfMePackageList.copyWith.fieldName(value)` for a single field.
class _$MePackageListCWProxyImpl implements _$MePackageListCWProxy {
  const _$MePackageListCWProxyImpl(this._value);

  final MePackageList _value;

  @override
  MePackageList activeCount(int activeCount) => call(activeCount: activeCount);

  @override
  MePackageList items(List<MePackage> items) => call(items: items);

  @override
  MePackageList loyaltyCards(List<MeLoyaltyCard>? loyaltyCards) =>
      call(loyaltyCards: loyaltyCards);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MePackageList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MePackageList(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MePackageList call({
    Object? activeCount = const $CopyWithPlaceholder(),
    Object? items = const $CopyWithPlaceholder(),
    Object? loyaltyCards = const $CopyWithPlaceholder(),
  }) {
    return MePackageList(
      activeCount:
          activeCount == const $CopyWithPlaceholder() || activeCount == null
          ? _value.activeCount
          // ignore: cast_nullable_to_non_nullable
          : activeCount as int,
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<MePackage>,
      loyaltyCards: loyaltyCards == const $CopyWithPlaceholder()
          ? _value.loyaltyCards
          // ignore: cast_nullable_to_non_nullable
          : loyaltyCards as List<MeLoyaltyCard>?,
    );
  }
}

extension $MePackageListCopyWith on MePackageList {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMePackageList.copyWith(...)` or `instanceOfMePackageList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MePackageListCWProxy get copyWith => _$MePackageListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MePackageList _$MePackageListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MePackageList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['activeCount', 'items']);
      final val = MePackageList(
        activeCount: $checkedConvert('activeCount', (v) => (v as num).toInt()),
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => MePackage.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        loyaltyCards: $checkedConvert(
          'loyaltyCards',
          (v) => (v as List<dynamic>?)
              ?.map((e) => MeLoyaltyCard.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$MePackageListToJson(MePackageList instance) =>
    <String, dynamic>{
      'activeCount': instance.activeCount,
      'items': instance.items.map((e) => e.toJson()).toList(),
      'loyaltyCards': ?instance.loyaltyCards?.map((e) => e.toJson()).toList(),
    };
