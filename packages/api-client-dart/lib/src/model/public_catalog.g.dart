// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_catalog.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicCatalogCWProxy {
  PublicCatalog branchId(String branchId);

  PublicCatalog timeZone(String timeZone);

  PublicCatalog allowStaffSelection(bool allowStaffSelection);

  PublicCatalog allowAnyStaffOption(bool allowAnyStaffOption);

  PublicCatalog priceNote(String? priceNote);

  PublicCatalog categories(List<PublicCatalogCategoriesInner> categories);

  PublicCatalog services(List<PublicCatalogServicesInner> services);

  PublicCatalog staff(List<PublicCatalogStaffInner> staff);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicCatalog(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicCatalog(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicCatalog call({
    String branchId,
    String timeZone,
    bool allowStaffSelection,
    bool allowAnyStaffOption,
    String? priceNote,
    List<PublicCatalogCategoriesInner> categories,
    List<PublicCatalogServicesInner> services,
    List<PublicCatalogStaffInner> staff,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicCatalog.copyWith(...)` or call `instanceOfPublicCatalog.copyWith.fieldName(value)` for a single field.
class _$PublicCatalogCWProxyImpl implements _$PublicCatalogCWProxy {
  const _$PublicCatalogCWProxyImpl(this._value);

  final PublicCatalog _value;

  @override
  PublicCatalog branchId(String branchId) => call(branchId: branchId);

  @override
  PublicCatalog timeZone(String timeZone) => call(timeZone: timeZone);

  @override
  PublicCatalog allowStaffSelection(bool allowStaffSelection) =>
      call(allowStaffSelection: allowStaffSelection);

  @override
  PublicCatalog allowAnyStaffOption(bool allowAnyStaffOption) =>
      call(allowAnyStaffOption: allowAnyStaffOption);

  @override
  PublicCatalog priceNote(String? priceNote) => call(priceNote: priceNote);

  @override
  PublicCatalog categories(List<PublicCatalogCategoriesInner> categories) =>
      call(categories: categories);

  @override
  PublicCatalog services(List<PublicCatalogServicesInner> services) =>
      call(services: services);

  @override
  PublicCatalog staff(List<PublicCatalogStaffInner> staff) =>
      call(staff: staff);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicCatalog(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicCatalog(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicCatalog call({
    Object? branchId = const $CopyWithPlaceholder(),
    Object? timeZone = const $CopyWithPlaceholder(),
    Object? allowStaffSelection = const $CopyWithPlaceholder(),
    Object? allowAnyStaffOption = const $CopyWithPlaceholder(),
    Object? priceNote = const $CopyWithPlaceholder(),
    Object? categories = const $CopyWithPlaceholder(),
    Object? services = const $CopyWithPlaceholder(),
    Object? staff = const $CopyWithPlaceholder(),
  }) {
    return PublicCatalog(
      branchId: branchId == const $CopyWithPlaceholder() || branchId == null
          ? _value.branchId
          // ignore: cast_nullable_to_non_nullable
          : branchId as String,
      timeZone: timeZone == const $CopyWithPlaceholder() || timeZone == null
          ? _value.timeZone
          // ignore: cast_nullable_to_non_nullable
          : timeZone as String,
      allowStaffSelection:
          allowStaffSelection == const $CopyWithPlaceholder() ||
              allowStaffSelection == null
          ? _value.allowStaffSelection
          // ignore: cast_nullable_to_non_nullable
          : allowStaffSelection as bool,
      allowAnyStaffOption:
          allowAnyStaffOption == const $CopyWithPlaceholder() ||
              allowAnyStaffOption == null
          ? _value.allowAnyStaffOption
          // ignore: cast_nullable_to_non_nullable
          : allowAnyStaffOption as bool,
      priceNote: priceNote == const $CopyWithPlaceholder()
          ? _value.priceNote
          // ignore: cast_nullable_to_non_nullable
          : priceNote as String?,
      categories:
          categories == const $CopyWithPlaceholder() || categories == null
          ? _value.categories
          // ignore: cast_nullable_to_non_nullable
          : categories as List<PublicCatalogCategoriesInner>,
      services: services == const $CopyWithPlaceholder() || services == null
          ? _value.services
          // ignore: cast_nullable_to_non_nullable
          : services as List<PublicCatalogServicesInner>,
      staff: staff == const $CopyWithPlaceholder() || staff == null
          ? _value.staff
          // ignore: cast_nullable_to_non_nullable
          : staff as List<PublicCatalogStaffInner>,
    );
  }
}

extension $PublicCatalogCopyWith on PublicCatalog {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicCatalog.copyWith(...)` or `instanceOfPublicCatalog.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicCatalogCWProxy get copyWith => _$PublicCatalogCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicCatalog _$PublicCatalogFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PublicCatalog', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'branchId',
          'timeZone',
          'allowStaffSelection',
          'allowAnyStaffOption',
          'categories',
          'services',
          'staff',
        ],
      );
      final val = PublicCatalog(
        branchId: $checkedConvert('branchId', (v) => v as String),
        timeZone: $checkedConvert('timeZone', (v) => v as String),
        allowStaffSelection: $checkedConvert(
          'allowStaffSelection',
          (v) => v as bool,
        ),
        allowAnyStaffOption: $checkedConvert(
          'allowAnyStaffOption',
          (v) => v as bool,
        ),
        priceNote: $checkedConvert('priceNote', (v) => v as String?),
        categories: $checkedConvert(
          'categories',
          (v) => (v as List<dynamic>)
              .map(
                (e) => PublicCatalogCategoriesInner.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
        services: $checkedConvert(
          'services',
          (v) => (v as List<dynamic>)
              .map(
                (e) => PublicCatalogServicesInner.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
        staff: $checkedConvert(
          'staff',
          (v) => (v as List<dynamic>)
              .map(
                (e) =>
                    PublicCatalogStaffInner.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PublicCatalogToJson(PublicCatalog instance) =>
    <String, dynamic>{
      'branchId': instance.branchId,
      'timeZone': instance.timeZone,
      'allowStaffSelection': instance.allowStaffSelection,
      'allowAnyStaffOption': instance.allowAnyStaffOption,
      'priceNote': ?instance.priceNote,
      'categories': instance.categories.map((e) => e.toJson()).toList(),
      'services': instance.services.map((e) => e.toJson()).toList(),
      'staff': instance.staff.map((e) => e.toJson()).toList(),
    };
