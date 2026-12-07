// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_waitlist_offer_branch.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicWaitlistOfferBranchCWProxy {
  PublicWaitlistOfferBranch id(String id);

  PublicWaitlistOfferBranch name(String name);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicWaitlistOfferBranch(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicWaitlistOfferBranch(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicWaitlistOfferBranch call({String id, String name});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicWaitlistOfferBranch.copyWith(...)` or call `instanceOfPublicWaitlistOfferBranch.copyWith.fieldName(value)` for a single field.
class _$PublicWaitlistOfferBranchCWProxyImpl
    implements _$PublicWaitlistOfferBranchCWProxy {
  const _$PublicWaitlistOfferBranchCWProxyImpl(this._value);

  final PublicWaitlistOfferBranch _value;

  @override
  PublicWaitlistOfferBranch id(String id) => call(id: id);

  @override
  PublicWaitlistOfferBranch name(String name) => call(name: name);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicWaitlistOfferBranch(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicWaitlistOfferBranch(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicWaitlistOfferBranch call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
  }) {
    return PublicWaitlistOfferBranch(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
    );
  }
}

extension $PublicWaitlistOfferBranchCopyWith on PublicWaitlistOfferBranch {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicWaitlistOfferBranch.copyWith(...)` or `instanceOfPublicWaitlistOfferBranch.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicWaitlistOfferBranchCWProxy get copyWith =>
      _$PublicWaitlistOfferBranchCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicWaitlistOfferBranch _$PublicWaitlistOfferBranchFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PublicWaitlistOfferBranch', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['id', 'name']);
  final val = PublicWaitlistOfferBranch(
    id: $checkedConvert('id', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$PublicWaitlistOfferBranchToJson(
  PublicWaitlistOfferBranch instance,
) => <String, dynamic>{'id': instance.id, 'name': instance.name};
