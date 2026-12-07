// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'service_stage.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ServiceStageCWProxy {
  ServiceStage name(String name);

  ServiceStage durationMinutes(int durationMinutes);

  ServiceStage staffBusy(bool staffBusy);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ServiceStage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ServiceStage(...).copyWith(id: 12, name: "My name")
  /// ```
  ServiceStage call({String name, int durationMinutes, bool staffBusy});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfServiceStage.copyWith(...)` or call `instanceOfServiceStage.copyWith.fieldName(value)` for a single field.
class _$ServiceStageCWProxyImpl implements _$ServiceStageCWProxy {
  const _$ServiceStageCWProxyImpl(this._value);

  final ServiceStage _value;

  @override
  ServiceStage name(String name) => call(name: name);

  @override
  ServiceStage durationMinutes(int durationMinutes) =>
      call(durationMinutes: durationMinutes);

  @override
  ServiceStage staffBusy(bool staffBusy) => call(staffBusy: staffBusy);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ServiceStage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ServiceStage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ServiceStage call({
    Object? name = const $CopyWithPlaceholder(),
    Object? durationMinutes = const $CopyWithPlaceholder(),
    Object? staffBusy = const $CopyWithPlaceholder(),
  }) {
    return ServiceStage(
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      durationMinutes:
          durationMinutes == const $CopyWithPlaceholder() ||
              durationMinutes == null
          ? _value.durationMinutes
          // ignore: cast_nullable_to_non_nullable
          : durationMinutes as int,
      staffBusy: staffBusy == const $CopyWithPlaceholder() || staffBusy == null
          ? _value.staffBusy
          // ignore: cast_nullable_to_non_nullable
          : staffBusy as bool,
    );
  }
}

extension $ServiceStageCopyWith on ServiceStage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfServiceStage.copyWith(...)` or `instanceOfServiceStage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ServiceStageCWProxy get copyWith => _$ServiceStageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ServiceStage _$ServiceStageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ServiceStage', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['name', 'durationMinutes', 'staffBusy'],
      );
      final val = ServiceStage(
        name: $checkedConvert('name', (v) => v as String),
        durationMinutes: $checkedConvert(
          'durationMinutes',
          (v) => (v as num).toInt(),
        ),
        staffBusy: $checkedConvert('staffBusy', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$ServiceStageToJson(ServiceStage instance) =>
    <String, dynamic>{
      'name': instance.name,
      'durationMinutes': instance.durationMinutes,
      'staffBusy': instance.staffBusy,
    };
