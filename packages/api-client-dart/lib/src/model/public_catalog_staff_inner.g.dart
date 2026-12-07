// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_catalog_staff_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicCatalogStaffInnerCWProxy {
  PublicCatalogStaffInner id(String id);

  PublicCatalogStaffInner displayName(String displayName);

  PublicCatalogStaffInner title(String? title);

  PublicCatalogStaffInner photoUrl(String? photoUrl);

  PublicCatalogStaffInner surcharges(
    List<PublicCatalogStaffInnerSurchargesInner>? surcharges,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicCatalogStaffInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicCatalogStaffInner(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicCatalogStaffInner call({
    String id,
    String displayName,
    String? title,
    String? photoUrl,
    List<PublicCatalogStaffInnerSurchargesInner>? surcharges,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicCatalogStaffInner.copyWith(...)` or call `instanceOfPublicCatalogStaffInner.copyWith.fieldName(value)` for a single field.
class _$PublicCatalogStaffInnerCWProxyImpl
    implements _$PublicCatalogStaffInnerCWProxy {
  const _$PublicCatalogStaffInnerCWProxyImpl(this._value);

  final PublicCatalogStaffInner _value;

  @override
  PublicCatalogStaffInner id(String id) => call(id: id);

  @override
  PublicCatalogStaffInner displayName(String displayName) =>
      call(displayName: displayName);

  @override
  PublicCatalogStaffInner title(String? title) => call(title: title);

  @override
  PublicCatalogStaffInner photoUrl(String? photoUrl) =>
      call(photoUrl: photoUrl);

  @override
  PublicCatalogStaffInner surcharges(
    List<PublicCatalogStaffInnerSurchargesInner>? surcharges,
  ) => call(surcharges: surcharges);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicCatalogStaffInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicCatalogStaffInner(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicCatalogStaffInner call({
    Object? id = const $CopyWithPlaceholder(),
    Object? displayName = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? photoUrl = const $CopyWithPlaceholder(),
    Object? surcharges = const $CopyWithPlaceholder(),
  }) {
    return PublicCatalogStaffInner(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      displayName:
          displayName == const $CopyWithPlaceholder() || displayName == null
          ? _value.displayName
          // ignore: cast_nullable_to_non_nullable
          : displayName as String,
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String?,
      photoUrl: photoUrl == const $CopyWithPlaceholder()
          ? _value.photoUrl
          // ignore: cast_nullable_to_non_nullable
          : photoUrl as String?,
      surcharges: surcharges == const $CopyWithPlaceholder()
          ? _value.surcharges
          // ignore: cast_nullable_to_non_nullable
          : surcharges as List<PublicCatalogStaffInnerSurchargesInner>?,
    );
  }
}

extension $PublicCatalogStaffInnerCopyWith on PublicCatalogStaffInner {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicCatalogStaffInner.copyWith(...)` or `instanceOfPublicCatalogStaffInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicCatalogStaffInnerCWProxy get copyWith =>
      _$PublicCatalogStaffInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicCatalogStaffInner _$PublicCatalogStaffInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PublicCatalogStaffInner', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['id', 'displayName']);
  final val = PublicCatalogStaffInner(
    id: $checkedConvert('id', (v) => v as String),
    displayName: $checkedConvert('displayName', (v) => v as String),
    title: $checkedConvert('title', (v) => v as String?),
    photoUrl: $checkedConvert('photoUrl', (v) => v as String?),
    surcharges: $checkedConvert(
      'surcharges',
      (v) => (v as List<dynamic>?)
          ?.map(
            (e) => PublicCatalogStaffInnerSurchargesInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$PublicCatalogStaffInnerToJson(
  PublicCatalogStaffInner instance,
) => <String, dynamic>{
  'id': instance.id,
  'displayName': instance.displayName,
  'title': ?instance.title,
  'photoUrl': ?instance.photoUrl,
  'surcharges': ?instance.surcharges?.map((e) => e.toJson()).toList(),
};
