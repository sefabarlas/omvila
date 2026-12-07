// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_banner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SubscriptionBannerCWProxy {
  SubscriptionBanner status(SubscriptionBannerStatusEnum status);

  SubscriptionBanner trialEndsOn(DateTime? trialEndsOn);

  SubscriptionBanner pastDueSince(DateTime? pastDueSince);

  SubscriptionBanner readOnlyOn(DateTime? readOnlyOn);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SubscriptionBanner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SubscriptionBanner(...).copyWith(id: 12, name: "My name")
  /// ```
  SubscriptionBanner call({
    SubscriptionBannerStatusEnum status,
    DateTime? trialEndsOn,
    DateTime? pastDueSince,
    DateTime? readOnlyOn,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfSubscriptionBanner.copyWith(...)` or call `instanceOfSubscriptionBanner.copyWith.fieldName(value)` for a single field.
class _$SubscriptionBannerCWProxyImpl implements _$SubscriptionBannerCWProxy {
  const _$SubscriptionBannerCWProxyImpl(this._value);

  final SubscriptionBanner _value;

  @override
  SubscriptionBanner status(SubscriptionBannerStatusEnum status) =>
      call(status: status);

  @override
  SubscriptionBanner trialEndsOn(DateTime? trialEndsOn) =>
      call(trialEndsOn: trialEndsOn);

  @override
  SubscriptionBanner pastDueSince(DateTime? pastDueSince) =>
      call(pastDueSince: pastDueSince);

  @override
  SubscriptionBanner readOnlyOn(DateTime? readOnlyOn) =>
      call(readOnlyOn: readOnlyOn);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SubscriptionBanner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SubscriptionBanner(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  SubscriptionBanner call({
    Object? status = const $CopyWithPlaceholder(),
    Object? trialEndsOn = const $CopyWithPlaceholder(),
    Object? pastDueSince = const $CopyWithPlaceholder(),
    Object? readOnlyOn = const $CopyWithPlaceholder(),
  }) {
    return SubscriptionBanner(
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as SubscriptionBannerStatusEnum,
      trialEndsOn: trialEndsOn == const $CopyWithPlaceholder()
          ? _value.trialEndsOn
          // ignore: cast_nullable_to_non_nullable
          : trialEndsOn as DateTime?,
      pastDueSince: pastDueSince == const $CopyWithPlaceholder()
          ? _value.pastDueSince
          // ignore: cast_nullable_to_non_nullable
          : pastDueSince as DateTime?,
      readOnlyOn: readOnlyOn == const $CopyWithPlaceholder()
          ? _value.readOnlyOn
          // ignore: cast_nullable_to_non_nullable
          : readOnlyOn as DateTime?,
    );
  }
}

extension $SubscriptionBannerCopyWith on SubscriptionBanner {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfSubscriptionBanner.copyWith(...)` or `instanceOfSubscriptionBanner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SubscriptionBannerCWProxy get copyWith =>
      _$SubscriptionBannerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubscriptionBanner _$SubscriptionBannerFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SubscriptionBanner', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['status']);
      final val = SubscriptionBanner(
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(
            _$SubscriptionBannerStatusEnumEnumMap,
            v,
            unknownValue: SubscriptionBannerStatusEnum.unknownDefaultOpenApi,
          ),
        ),
        trialEndsOn: $checkedConvert(
          'trialEndsOn',
          (v) => _$JsonConverterFromJson<String, DateTime>(
            v,
            const DateOnlyConverter().fromJson,
          ),
        ),
        pastDueSince: $checkedConvert(
          'pastDueSince',
          (v) => _$JsonConverterFromJson<String, DateTime>(
            v,
            const DateOnlyConverter().fromJson,
          ),
        ),
        readOnlyOn: $checkedConvert(
          'readOnlyOn',
          (v) => _$JsonConverterFromJson<String, DateTime>(
            v,
            const DateOnlyConverter().fromJson,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SubscriptionBannerToJson(SubscriptionBanner instance) =>
    <String, dynamic>{
      'status': _$SubscriptionBannerStatusEnumEnumMap[instance.status]!,
      'trialEndsOn': ?_$JsonConverterToJson<String, DateTime>(
        instance.trialEndsOn,
        const DateOnlyConverter().toJson,
      ),
      'pastDueSince': ?_$JsonConverterToJson<String, DateTime>(
        instance.pastDueSince,
        const DateOnlyConverter().toJson,
      ),
      'readOnlyOn': ?_$JsonConverterToJson<String, DateTime>(
        instance.readOnlyOn,
        const DateOnlyConverter().toJson,
      ),
    };

const _$SubscriptionBannerStatusEnumEnumMap = {
  SubscriptionBannerStatusEnum.trialing: 'Trialing',
  SubscriptionBannerStatusEnum.active: 'Active',
  SubscriptionBannerStatusEnum.pastDue: 'PastDue',
  SubscriptionBannerStatusEnum.readOnly: 'ReadOnly',
  SubscriptionBannerStatusEnum.cancelled: 'Cancelled',
  SubscriptionBannerStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
