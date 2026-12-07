// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_list_branch_overrides200_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageListBranchOverrides200ResponseCWProxy {
  ManageListBranchOverrides200Response items(List<WorkingHoursOverride> items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageListBranchOverrides200Response(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageListBranchOverrides200Response(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageListBranchOverrides200Response call({List<WorkingHoursOverride> items});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageListBranchOverrides200Response.copyWith(...)` or call `instanceOfManageListBranchOverrides200Response.copyWith.fieldName(value)` for a single field.
class _$ManageListBranchOverrides200ResponseCWProxyImpl
    implements _$ManageListBranchOverrides200ResponseCWProxy {
  const _$ManageListBranchOverrides200ResponseCWProxyImpl(this._value);

  final ManageListBranchOverrides200Response _value;

  @override
  ManageListBranchOverrides200Response items(
    List<WorkingHoursOverride> items,
  ) => call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageListBranchOverrides200Response(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageListBranchOverrides200Response(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageListBranchOverrides200Response call({
    Object? items = const $CopyWithPlaceholder(),
  }) {
    return ManageListBranchOverrides200Response(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<WorkingHoursOverride>,
    );
  }
}

extension $ManageListBranchOverrides200ResponseCopyWith
    on ManageListBranchOverrides200Response {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageListBranchOverrides200Response.copyWith(...)` or `instanceOfManageListBranchOverrides200Response.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageListBranchOverrides200ResponseCWProxy get copyWith =>
      _$ManageListBranchOverrides200ResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageListBranchOverrides200Response
_$ManageListBranchOverrides200ResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ManageListBranchOverrides200Response', json, (
      $checkedConvert,
    ) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = ManageListBranchOverrides200Response(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map(
                (e) => WorkingHoursOverride.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ManageListBranchOverrides200ResponseToJson(
  ManageListBranchOverrides200Response instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
