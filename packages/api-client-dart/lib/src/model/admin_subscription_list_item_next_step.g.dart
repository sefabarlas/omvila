// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_subscription_list_item_next_step.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminSubscriptionListItemNextStepCWProxy {
  AdminSubscriptionListItemNextStep type(
    AdminSubscriptionListItemNextStepTypeEnum type,
  );

  AdminSubscriptionListItemNextStep date(DateTime? date);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminSubscriptionListItemNextStep(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminSubscriptionListItemNextStep(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminSubscriptionListItemNextStep call({
    AdminSubscriptionListItemNextStepTypeEnum type,
    DateTime? date,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminSubscriptionListItemNextStep.copyWith(...)` or call `instanceOfAdminSubscriptionListItemNextStep.copyWith.fieldName(value)` for a single field.
class _$AdminSubscriptionListItemNextStepCWProxyImpl
    implements _$AdminSubscriptionListItemNextStepCWProxy {
  const _$AdminSubscriptionListItemNextStepCWProxyImpl(this._value);

  final AdminSubscriptionListItemNextStep _value;

  @override
  AdminSubscriptionListItemNextStep type(
    AdminSubscriptionListItemNextStepTypeEnum type,
  ) => call(type: type);

  @override
  AdminSubscriptionListItemNextStep date(DateTime? date) => call(date: date);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminSubscriptionListItemNextStep(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminSubscriptionListItemNextStep(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminSubscriptionListItemNextStep call({
    Object? type = const $CopyWithPlaceholder(),
    Object? date = const $CopyWithPlaceholder(),
  }) {
    return AdminSubscriptionListItemNextStep(
      type: type == const $CopyWithPlaceholder() || type == null
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as AdminSubscriptionListItemNextStepTypeEnum,
      date: date == const $CopyWithPlaceholder()
          ? _value.date
          // ignore: cast_nullable_to_non_nullable
          : date as DateTime?,
    );
  }
}

extension $AdminSubscriptionListItemNextStepCopyWith
    on AdminSubscriptionListItemNextStep {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminSubscriptionListItemNextStep.copyWith(...)` or `instanceOfAdminSubscriptionListItemNextStep.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminSubscriptionListItemNextStepCWProxy get copyWith =>
      _$AdminSubscriptionListItemNextStepCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminSubscriptionListItemNextStep _$AdminSubscriptionListItemNextStepFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminSubscriptionListItemNextStep', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['type', 'date']);
  final val = AdminSubscriptionListItemNextStep(
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(
        _$AdminSubscriptionListItemNextStepTypeEnumEnumMap,
        v,
        unknownValue:
            AdminSubscriptionListItemNextStepTypeEnum.unknownDefaultOpenApi,
      ),
    ),
    date: $checkedConvert(
      'date',
      (v) => _$JsonConverterFromJson<String, DateTime>(
        v,
        const DateOnlyConverter().fromJson,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$AdminSubscriptionListItemNextStepToJson(
  AdminSubscriptionListItemNextStep instance,
) => <String, dynamic>{
  'type': _$AdminSubscriptionListItemNextStepTypeEnumEnumMap[instance.type]!,
  'date': _$JsonConverterToJson<String, DateTime>(
    instance.date,
    const DateOnlyConverter().toJson,
  ),
};

const _$AdminSubscriptionListItemNextStepTypeEnumEnumMap = {
  AdminSubscriptionListItemNextStepTypeEnum.trialEnds: 'TrialEnds',
  AdminSubscriptionListItemNextStepTypeEnum.readOnlyOn: 'ReadOnlyOn',
  AdminSubscriptionListItemNextStepTypeEnum.renews: 'Renews',
  AdminSubscriptionListItemNextStepTypeEnum.reactivatesOnPayment:
      'ReactivatesOnPayment',
  AdminSubscriptionListItemNextStepTypeEnum.smsStopped: 'SmsStopped',
  AdminSubscriptionListItemNextStepTypeEnum.archivesOn: 'ArchivesOn',
  AdminSubscriptionListItemNextStepTypeEnum.unknownDefaultOpenApi:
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
