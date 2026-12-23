// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_brand_timeline.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminBrandTimelineCWProxy {
  AdminBrandTimeline signedUpUtc(DateTime signedUpUtc);

  AdminBrandTimeline firstServiceUtc(DateTime? firstServiceUtc);

  AdminBrandTimeline firstAppointmentUtc(DateTime? firstAppointmentUtc);

  AdminBrandTimeline firstOnlineAppointmentUtc(
    DateTime? firstOnlineAppointmentUtc,
  );

  AdminBrandTimeline firstSubscriptionPaymentUtc(
    DateTime? firstSubscriptionPaymentUtc,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandTimeline(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandTimeline(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminBrandTimeline call({
    DateTime signedUpUtc,
    DateTime? firstServiceUtc,
    DateTime? firstAppointmentUtc,
    DateTime? firstOnlineAppointmentUtc,
    DateTime? firstSubscriptionPaymentUtc,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminBrandTimeline.copyWith(...)` or call `instanceOfAdminBrandTimeline.copyWith.fieldName(value)` for a single field.
class _$AdminBrandTimelineCWProxyImpl implements _$AdminBrandTimelineCWProxy {
  const _$AdminBrandTimelineCWProxyImpl(this._value);

  final AdminBrandTimeline _value;

  @override
  AdminBrandTimeline signedUpUtc(DateTime signedUpUtc) =>
      call(signedUpUtc: signedUpUtc);

  @override
  AdminBrandTimeline firstServiceUtc(DateTime? firstServiceUtc) =>
      call(firstServiceUtc: firstServiceUtc);

  @override
  AdminBrandTimeline firstAppointmentUtc(DateTime? firstAppointmentUtc) =>
      call(firstAppointmentUtc: firstAppointmentUtc);

  @override
  AdminBrandTimeline firstOnlineAppointmentUtc(
    DateTime? firstOnlineAppointmentUtc,
  ) => call(firstOnlineAppointmentUtc: firstOnlineAppointmentUtc);

  @override
  AdminBrandTimeline firstSubscriptionPaymentUtc(
    DateTime? firstSubscriptionPaymentUtc,
  ) => call(firstSubscriptionPaymentUtc: firstSubscriptionPaymentUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandTimeline(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandTimeline(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminBrandTimeline call({
    Object? signedUpUtc = const $CopyWithPlaceholder(),
    Object? firstServiceUtc = const $CopyWithPlaceholder(),
    Object? firstAppointmentUtc = const $CopyWithPlaceholder(),
    Object? firstOnlineAppointmentUtc = const $CopyWithPlaceholder(),
    Object? firstSubscriptionPaymentUtc = const $CopyWithPlaceholder(),
  }) {
    return AdminBrandTimeline(
      signedUpUtc:
          signedUpUtc == const $CopyWithPlaceholder() || signedUpUtc == null
          ? _value.signedUpUtc
          // ignore: cast_nullable_to_non_nullable
          : signedUpUtc as DateTime,
      firstServiceUtc: firstServiceUtc == const $CopyWithPlaceholder()
          ? _value.firstServiceUtc
          // ignore: cast_nullable_to_non_nullable
          : firstServiceUtc as DateTime?,
      firstAppointmentUtc: firstAppointmentUtc == const $CopyWithPlaceholder()
          ? _value.firstAppointmentUtc
          // ignore: cast_nullable_to_non_nullable
          : firstAppointmentUtc as DateTime?,
      firstOnlineAppointmentUtc:
          firstOnlineAppointmentUtc == const $CopyWithPlaceholder()
          ? _value.firstOnlineAppointmentUtc
          // ignore: cast_nullable_to_non_nullable
          : firstOnlineAppointmentUtc as DateTime?,
      firstSubscriptionPaymentUtc:
          firstSubscriptionPaymentUtc == const $CopyWithPlaceholder()
          ? _value.firstSubscriptionPaymentUtc
          // ignore: cast_nullable_to_non_nullable
          : firstSubscriptionPaymentUtc as DateTime?,
    );
  }
}

extension $AdminBrandTimelineCopyWith on AdminBrandTimeline {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminBrandTimeline.copyWith(...)` or `instanceOfAdminBrandTimeline.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminBrandTimelineCWProxy get copyWith =>
      _$AdminBrandTimelineCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminBrandTimeline _$AdminBrandTimelineFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminBrandTimeline', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'signedUpUtc',
          'firstServiceUtc',
          'firstAppointmentUtc',
          'firstOnlineAppointmentUtc',
          'firstSubscriptionPaymentUtc',
        ],
      );
      final val = AdminBrandTimeline(
        signedUpUtc: $checkedConvert(
          'signedUpUtc',
          (v) => DateTime.parse(v as String),
        ),
        firstServiceUtc: $checkedConvert(
          'firstServiceUtc',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        firstAppointmentUtc: $checkedConvert(
          'firstAppointmentUtc',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        firstOnlineAppointmentUtc: $checkedConvert(
          'firstOnlineAppointmentUtc',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        firstSubscriptionPaymentUtc: $checkedConvert(
          'firstSubscriptionPaymentUtc',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AdminBrandTimelineToJson(AdminBrandTimeline instance) =>
    <String, dynamic>{
      'signedUpUtc': instance.signedUpUtc.toIso8601String(),
      'firstServiceUtc': instance.firstServiceUtc?.toIso8601String(),
      'firstAppointmentUtc': instance.firstAppointmentUtc?.toIso8601String(),
      'firstOnlineAppointmentUtc': instance.firstOnlineAppointmentUtc
          ?.toIso8601String(),
      'firstSubscriptionPaymentUtc': instance.firstSubscriptionPaymentUtc
          ?.toIso8601String(),
    };
