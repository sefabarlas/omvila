// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loyalty_adjustment_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LoyaltyAdjustmentRequestCWProxy {
  LoyaltyAdjustmentRequest direction(
    LoyaltyAdjustmentRequestDirectionEnum direction,
  );

  LoyaltyAdjustmentRequest count(int count);

  LoyaltyAdjustmentRequest reason(String reason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LoyaltyAdjustmentRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LoyaltyAdjustmentRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  LoyaltyAdjustmentRequest call({
    LoyaltyAdjustmentRequestDirectionEnum direction,
    int count,
    String reason,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfLoyaltyAdjustmentRequest.copyWith(...)` or call `instanceOfLoyaltyAdjustmentRequest.copyWith.fieldName(value)` for a single field.
class _$LoyaltyAdjustmentRequestCWProxyImpl
    implements _$LoyaltyAdjustmentRequestCWProxy {
  const _$LoyaltyAdjustmentRequestCWProxyImpl(this._value);

  final LoyaltyAdjustmentRequest _value;

  @override
  LoyaltyAdjustmentRequest direction(
    LoyaltyAdjustmentRequestDirectionEnum direction,
  ) => call(direction: direction);

  @override
  LoyaltyAdjustmentRequest count(int count) => call(count: count);

  @override
  LoyaltyAdjustmentRequest reason(String reason) => call(reason: reason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LoyaltyAdjustmentRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LoyaltyAdjustmentRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  LoyaltyAdjustmentRequest call({
    Object? direction = const $CopyWithPlaceholder(),
    Object? count = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
  }) {
    return LoyaltyAdjustmentRequest(
      direction: direction == const $CopyWithPlaceholder() || direction == null
          ? _value.direction
          // ignore: cast_nullable_to_non_nullable
          : direction as LoyaltyAdjustmentRequestDirectionEnum,
      count: count == const $CopyWithPlaceholder() || count == null
          ? _value.count
          // ignore: cast_nullable_to_non_nullable
          : count as int,
      reason: reason == const $CopyWithPlaceholder() || reason == null
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String,
    );
  }
}

extension $LoyaltyAdjustmentRequestCopyWith on LoyaltyAdjustmentRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfLoyaltyAdjustmentRequest.copyWith(...)` or `instanceOfLoyaltyAdjustmentRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LoyaltyAdjustmentRequestCWProxy get copyWith =>
      _$LoyaltyAdjustmentRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoyaltyAdjustmentRequest _$LoyaltyAdjustmentRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('LoyaltyAdjustmentRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['direction', 'count', 'reason']);
  final val = LoyaltyAdjustmentRequest(
    direction: $checkedConvert(
      'direction',
      (v) => $enumDecode(
        _$LoyaltyAdjustmentRequestDirectionEnumEnumMap,
        v,
        unknownValue:
            LoyaltyAdjustmentRequestDirectionEnum.unknownDefaultOpenApi,
      ),
    ),
    count: $checkedConvert('count', (v) => (v as num).toInt()),
    reason: $checkedConvert('reason', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$LoyaltyAdjustmentRequestToJson(
  LoyaltyAdjustmentRequest instance,
) => <String, dynamic>{
  'direction':
      _$LoyaltyAdjustmentRequestDirectionEnumEnumMap[instance.direction]!,
  'count': instance.count,
  'reason': instance.reason,
};

const _$LoyaltyAdjustmentRequestDirectionEnumEnumMap = {
  LoyaltyAdjustmentRequestDirectionEnum.add: 'Add',
  LoyaltyAdjustmentRequestDirectionEnum.remove: 'Remove',
  LoyaltyAdjustmentRequestDirectionEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
