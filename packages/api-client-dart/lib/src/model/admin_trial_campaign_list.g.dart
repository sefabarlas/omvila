// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_trial_campaign_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminTrialCampaignListCWProxy {
  AdminTrialCampaignList items(List<AdminTrialCampaign> items);

  AdminTrialCampaignList standardTrialDays(int standardTrialDays);

  AdminTrialCampaignList standardTrialCredits(int? standardTrialCredits);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminTrialCampaignList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminTrialCampaignList(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminTrialCampaignList call({
    List<AdminTrialCampaign> items,
    int standardTrialDays,
    int? standardTrialCredits,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminTrialCampaignList.copyWith(...)` or call `instanceOfAdminTrialCampaignList.copyWith.fieldName(value)` for a single field.
class _$AdminTrialCampaignListCWProxyImpl
    implements _$AdminTrialCampaignListCWProxy {
  const _$AdminTrialCampaignListCWProxyImpl(this._value);

  final AdminTrialCampaignList _value;

  @override
  AdminTrialCampaignList items(List<AdminTrialCampaign> items) =>
      call(items: items);

  @override
  AdminTrialCampaignList standardTrialDays(int standardTrialDays) =>
      call(standardTrialDays: standardTrialDays);

  @override
  AdminTrialCampaignList standardTrialCredits(int? standardTrialCredits) =>
      call(standardTrialCredits: standardTrialCredits);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminTrialCampaignList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminTrialCampaignList(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminTrialCampaignList call({
    Object? items = const $CopyWithPlaceholder(),
    Object? standardTrialDays = const $CopyWithPlaceholder(),
    Object? standardTrialCredits = const $CopyWithPlaceholder(),
  }) {
    return AdminTrialCampaignList(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<AdminTrialCampaign>,
      standardTrialDays:
          standardTrialDays == const $CopyWithPlaceholder() ||
              standardTrialDays == null
          ? _value.standardTrialDays
          // ignore: cast_nullable_to_non_nullable
          : standardTrialDays as int,
      standardTrialCredits: standardTrialCredits == const $CopyWithPlaceholder()
          ? _value.standardTrialCredits
          // ignore: cast_nullable_to_non_nullable
          : standardTrialCredits as int?,
    );
  }
}

extension $AdminTrialCampaignListCopyWith on AdminTrialCampaignList {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminTrialCampaignList.copyWith(...)` or `instanceOfAdminTrialCampaignList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminTrialCampaignListCWProxy get copyWith =>
      _$AdminTrialCampaignListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminTrialCampaignList _$AdminTrialCampaignListFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminTrialCampaignList', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['items', 'standardTrialDays', 'standardTrialCredits'],
  );
  final val = AdminTrialCampaignList(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map((e) => AdminTrialCampaign.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    standardTrialDays: $checkedConvert(
      'standardTrialDays',
      (v) => (v as num).toInt(),
    ),
    standardTrialCredits: $checkedConvert(
      'standardTrialCredits',
      (v) => (v as num?)?.toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$AdminTrialCampaignListToJson(
  AdminTrialCampaignList instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'standardTrialDays': instance.standardTrialDays,
  'standardTrialCredits': instance.standardTrialCredits,
};
