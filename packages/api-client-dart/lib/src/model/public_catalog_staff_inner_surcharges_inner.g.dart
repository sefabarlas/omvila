// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_catalog_staff_inner_surcharges_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicCatalogStaffInnerSurchargesInnerCWProxy {
  PublicCatalogStaffInnerSurchargesInner serviceId(String serviceId);

  PublicCatalogStaffInnerSurchargesInner amount(Money amount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicCatalogStaffInnerSurchargesInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicCatalogStaffInnerSurchargesInner(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicCatalogStaffInnerSurchargesInner call({String serviceId, Money amount});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicCatalogStaffInnerSurchargesInner.copyWith(...)` or call `instanceOfPublicCatalogStaffInnerSurchargesInner.copyWith.fieldName(value)` for a single field.
class _$PublicCatalogStaffInnerSurchargesInnerCWProxyImpl
    implements _$PublicCatalogStaffInnerSurchargesInnerCWProxy {
  const _$PublicCatalogStaffInnerSurchargesInnerCWProxyImpl(this._value);

  final PublicCatalogStaffInnerSurchargesInner _value;

  @override
  PublicCatalogStaffInnerSurchargesInner serviceId(String serviceId) =>
      call(serviceId: serviceId);

  @override
  PublicCatalogStaffInnerSurchargesInner amount(Money amount) =>
      call(amount: amount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicCatalogStaffInnerSurchargesInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicCatalogStaffInnerSurchargesInner(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicCatalogStaffInnerSurchargesInner call({
    Object? serviceId = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
  }) {
    return PublicCatalogStaffInnerSurchargesInner(
      serviceId: serviceId == const $CopyWithPlaceholder() || serviceId == null
          ? _value.serviceId
          // ignore: cast_nullable_to_non_nullable
          : serviceId as String,
      amount: amount == const $CopyWithPlaceholder() || amount == null
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as Money,
    );
  }
}

extension $PublicCatalogStaffInnerSurchargesInnerCopyWith
    on PublicCatalogStaffInnerSurchargesInner {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicCatalogStaffInnerSurchargesInner.copyWith(...)` or `instanceOfPublicCatalogStaffInnerSurchargesInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicCatalogStaffInnerSurchargesInnerCWProxy get copyWith =>
      _$PublicCatalogStaffInnerSurchargesInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicCatalogStaffInnerSurchargesInner
_$PublicCatalogStaffInnerSurchargesInnerFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PublicCatalogStaffInnerSurchargesInner', json, (
      $checkedConvert,
    ) {
      $checkKeys(json, requiredKeys: const ['serviceId', 'amount']);
      final val = PublicCatalogStaffInnerSurchargesInner(
        serviceId: $checkedConvert('serviceId', (v) => v as String),
        amount: $checkedConvert(
          'amount',
          (v) => Money.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PublicCatalogStaffInnerSurchargesInnerToJson(
  PublicCatalogStaffInnerSurchargesInner instance,
) => <String, dynamic>{
  'serviceId': instance.serviceId,
  'amount': instance.amount.toJson(),
};
