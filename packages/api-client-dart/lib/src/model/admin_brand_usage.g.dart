// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_brand_usage.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminBrandUsageCWProxy {
  AdminBrandUsage weeks(List<AdminBrandUsageWeek> weeks);

  AdminBrandUsage features(List<AdminBrandFeatureUsage> features);

  AdminBrandUsage undeliveredMessages(
    AdminBrandUsageUndeliveredMessages undeliveredMessages,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandUsage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandUsage(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminBrandUsage call({
    List<AdminBrandUsageWeek> weeks,
    List<AdminBrandFeatureUsage> features,
    AdminBrandUsageUndeliveredMessages undeliveredMessages,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminBrandUsage.copyWith(...)` or call `instanceOfAdminBrandUsage.copyWith.fieldName(value)` for a single field.
class _$AdminBrandUsageCWProxyImpl implements _$AdminBrandUsageCWProxy {
  const _$AdminBrandUsageCWProxyImpl(this._value);

  final AdminBrandUsage _value;

  @override
  AdminBrandUsage weeks(List<AdminBrandUsageWeek> weeks) => call(weeks: weeks);

  @override
  AdminBrandUsage features(List<AdminBrandFeatureUsage> features) =>
      call(features: features);

  @override
  AdminBrandUsage undeliveredMessages(
    AdminBrandUsageUndeliveredMessages undeliveredMessages,
  ) => call(undeliveredMessages: undeliveredMessages);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandUsage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandUsage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminBrandUsage call({
    Object? weeks = const $CopyWithPlaceholder(),
    Object? features = const $CopyWithPlaceholder(),
    Object? undeliveredMessages = const $CopyWithPlaceholder(),
  }) {
    return AdminBrandUsage(
      weeks: weeks == const $CopyWithPlaceholder() || weeks == null
          ? _value.weeks
          // ignore: cast_nullable_to_non_nullable
          : weeks as List<AdminBrandUsageWeek>,
      features: features == const $CopyWithPlaceholder() || features == null
          ? _value.features
          // ignore: cast_nullable_to_non_nullable
          : features as List<AdminBrandFeatureUsage>,
      undeliveredMessages:
          undeliveredMessages == const $CopyWithPlaceholder() ||
              undeliveredMessages == null
          ? _value.undeliveredMessages
          // ignore: cast_nullable_to_non_nullable
          : undeliveredMessages as AdminBrandUsageUndeliveredMessages,
    );
  }
}

extension $AdminBrandUsageCopyWith on AdminBrandUsage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminBrandUsage.copyWith(...)` or `instanceOfAdminBrandUsage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminBrandUsageCWProxy get copyWith => _$AdminBrandUsageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminBrandUsage _$AdminBrandUsageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminBrandUsage', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['weeks', 'features', 'undeliveredMessages'],
      );
      final val = AdminBrandUsage(
        weeks: $checkedConvert(
          'weeks',
          (v) => (v as List<dynamic>)
              .map(
                (e) => AdminBrandUsageWeek.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
        features: $checkedConvert(
          'features',
          (v) => (v as List<dynamic>)
              .map(
                (e) =>
                    AdminBrandFeatureUsage.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
        undeliveredMessages: $checkedConvert(
          'undeliveredMessages',
          (v) => AdminBrandUsageUndeliveredMessages.fromJson(
            v as Map<String, dynamic>,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AdminBrandUsageToJson(AdminBrandUsage instance) =>
    <String, dynamic>{
      'weeks': instance.weeks.map((e) => e.toJson()).toList(),
      'features': instance.features.map((e) => e.toJson()).toList(),
      'undeliveredMessages': instance.undeliveredMessages.toJson(),
    };
