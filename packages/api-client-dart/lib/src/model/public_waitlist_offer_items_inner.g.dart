// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_waitlist_offer_items_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicWaitlistOfferItemsInnerCWProxy {
  PublicWaitlistOfferItemsInner serviceName(String serviceName);

  PublicWaitlistOfferItemsInner staffName(String? staffName);

  PublicWaitlistOfferItemsInner durationMinutes(int durationMinutes);

  PublicWaitlistOfferItemsInner price(Money price);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicWaitlistOfferItemsInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicWaitlistOfferItemsInner(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicWaitlistOfferItemsInner call({
    String serviceName,
    String? staffName,
    int durationMinutes,
    Money price,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicWaitlistOfferItemsInner.copyWith(...)` or call `instanceOfPublicWaitlistOfferItemsInner.copyWith.fieldName(value)` for a single field.
class _$PublicWaitlistOfferItemsInnerCWProxyImpl
    implements _$PublicWaitlistOfferItemsInnerCWProxy {
  const _$PublicWaitlistOfferItemsInnerCWProxyImpl(this._value);

  final PublicWaitlistOfferItemsInner _value;

  @override
  PublicWaitlistOfferItemsInner serviceName(String serviceName) =>
      call(serviceName: serviceName);

  @override
  PublicWaitlistOfferItemsInner staffName(String? staffName) =>
      call(staffName: staffName);

  @override
  PublicWaitlistOfferItemsInner durationMinutes(int durationMinutes) =>
      call(durationMinutes: durationMinutes);

  @override
  PublicWaitlistOfferItemsInner price(Money price) => call(price: price);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicWaitlistOfferItemsInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicWaitlistOfferItemsInner(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicWaitlistOfferItemsInner call({
    Object? serviceName = const $CopyWithPlaceholder(),
    Object? staffName = const $CopyWithPlaceholder(),
    Object? durationMinutes = const $CopyWithPlaceholder(),
    Object? price = const $CopyWithPlaceholder(),
  }) {
    return PublicWaitlistOfferItemsInner(
      serviceName:
          serviceName == const $CopyWithPlaceholder() || serviceName == null
          ? _value.serviceName
          // ignore: cast_nullable_to_non_nullable
          : serviceName as String,
      staffName: staffName == const $CopyWithPlaceholder()
          ? _value.staffName
          // ignore: cast_nullable_to_non_nullable
          : staffName as String?,
      durationMinutes:
          durationMinutes == const $CopyWithPlaceholder() ||
              durationMinutes == null
          ? _value.durationMinutes
          // ignore: cast_nullable_to_non_nullable
          : durationMinutes as int,
      price: price == const $CopyWithPlaceholder() || price == null
          ? _value.price
          // ignore: cast_nullable_to_non_nullable
          : price as Money,
    );
  }
}

extension $PublicWaitlistOfferItemsInnerCopyWith
    on PublicWaitlistOfferItemsInner {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicWaitlistOfferItemsInner.copyWith(...)` or `instanceOfPublicWaitlistOfferItemsInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicWaitlistOfferItemsInnerCWProxy get copyWith =>
      _$PublicWaitlistOfferItemsInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicWaitlistOfferItemsInner _$PublicWaitlistOfferItemsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PublicWaitlistOfferItemsInner', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['serviceName', 'durationMinutes', 'price'],
  );
  final val = PublicWaitlistOfferItemsInner(
    serviceName: $checkedConvert('serviceName', (v) => v as String),
    staffName: $checkedConvert('staffName', (v) => v as String?),
    durationMinutes: $checkedConvert(
      'durationMinutes',
      (v) => (v as num).toInt(),
    ),
    price: $checkedConvert(
      'price',
      (v) => Money.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$PublicWaitlistOfferItemsInnerToJson(
  PublicWaitlistOfferItemsInner instance,
) => <String, dynamic>{
  'serviceName': instance.serviceName,
  'staffName': ?instance.staffName,
  'durationMinutes': instance.durationMinutes,
  'price': instance.price.toJson(),
};
