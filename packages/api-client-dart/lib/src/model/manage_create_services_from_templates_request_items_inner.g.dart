// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_create_services_from_templates_request_items_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageCreateServicesFromTemplatesRequestItemsInnerCWProxy {
  ManageCreateServicesFromTemplatesRequestItemsInner templateId(
    String templateId,
  );

  ManageCreateServicesFromTemplatesRequestItemsInner price(Money? price);

  ManageCreateServicesFromTemplatesRequestItemsInner durationMinutes(
    int? durationMinutes,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageCreateServicesFromTemplatesRequestItemsInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageCreateServicesFromTemplatesRequestItemsInner(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageCreateServicesFromTemplatesRequestItemsInner call({
    String templateId,
    Money? price,
    int? durationMinutes,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageCreateServicesFromTemplatesRequestItemsInner.copyWith(...)` or call `instanceOfManageCreateServicesFromTemplatesRequestItemsInner.copyWith.fieldName(value)` for a single field.
class _$ManageCreateServicesFromTemplatesRequestItemsInnerCWProxyImpl
    implements _$ManageCreateServicesFromTemplatesRequestItemsInnerCWProxy {
  const _$ManageCreateServicesFromTemplatesRequestItemsInnerCWProxyImpl(
    this._value,
  );

  final ManageCreateServicesFromTemplatesRequestItemsInner _value;

  @override
  ManageCreateServicesFromTemplatesRequestItemsInner templateId(
    String templateId,
  ) => call(templateId: templateId);

  @override
  ManageCreateServicesFromTemplatesRequestItemsInner price(Money? price) =>
      call(price: price);

  @override
  ManageCreateServicesFromTemplatesRequestItemsInner durationMinutes(
    int? durationMinutes,
  ) => call(durationMinutes: durationMinutes);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageCreateServicesFromTemplatesRequestItemsInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageCreateServicesFromTemplatesRequestItemsInner(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageCreateServicesFromTemplatesRequestItemsInner call({
    Object? templateId = const $CopyWithPlaceholder(),
    Object? price = const $CopyWithPlaceholder(),
    Object? durationMinutes = const $CopyWithPlaceholder(),
  }) {
    return ManageCreateServicesFromTemplatesRequestItemsInner(
      templateId:
          templateId == const $CopyWithPlaceholder() || templateId == null
          ? _value.templateId
          // ignore: cast_nullable_to_non_nullable
          : templateId as String,
      price: price == const $CopyWithPlaceholder()
          ? _value.price
          // ignore: cast_nullable_to_non_nullable
          : price as Money?,
      durationMinutes: durationMinutes == const $CopyWithPlaceholder()
          ? _value.durationMinutes
          // ignore: cast_nullable_to_non_nullable
          : durationMinutes as int?,
    );
  }
}

extension $ManageCreateServicesFromTemplatesRequestItemsInnerCopyWith
    on ManageCreateServicesFromTemplatesRequestItemsInner {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageCreateServicesFromTemplatesRequestItemsInner.copyWith(...)` or `instanceOfManageCreateServicesFromTemplatesRequestItemsInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageCreateServicesFromTemplatesRequestItemsInnerCWProxy get copyWith =>
      _$ManageCreateServicesFromTemplatesRequestItemsInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageCreateServicesFromTemplatesRequestItemsInner
_$ManageCreateServicesFromTemplatesRequestItemsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'ManageCreateServicesFromTemplatesRequestItemsInner',
  json,
  ($checkedConvert) {
    $checkKeys(json, requiredKeys: const ['templateId']);
    final val = ManageCreateServicesFromTemplatesRequestItemsInner(
      templateId: $checkedConvert('templateId', (v) => v as String),
      price: $checkedConvert(
        'price',
        (v) => v == null ? null : Money.fromJson(v as Map<String, dynamic>),
      ),
      durationMinutes: $checkedConvert(
        'durationMinutes',
        (v) => (v as num?)?.toInt(),
      ),
    );
    return val;
  },
);

Map<String, dynamic> _$ManageCreateServicesFromTemplatesRequestItemsInnerToJson(
  ManageCreateServicesFromTemplatesRequestItemsInner instance,
) => <String, dynamic>{
  'templateId': instance.templateId,
  'price': ?instance.price?.toJson(),
  'durationMinutes': ?instance.durationMinutes,
};
