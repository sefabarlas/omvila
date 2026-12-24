// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_brand_status_change.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminBrandStatusChangeCWProxy {
  AdminBrandStatusChange status(AdminBrandStatusChangeStatusEnum status);

  AdminBrandStatusChange reason(String reason);

  AdminBrandStatusChange messageToBrand(String? messageToBrand);

  AdminBrandStatusChange noticeGiven(bool? noticeGiven);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandStatusChange(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandStatusChange(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminBrandStatusChange call({
    AdminBrandStatusChangeStatusEnum status,
    String reason,
    String? messageToBrand,
    bool? noticeGiven,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminBrandStatusChange.copyWith(...)` or call `instanceOfAdminBrandStatusChange.copyWith.fieldName(value)` for a single field.
class _$AdminBrandStatusChangeCWProxyImpl
    implements _$AdminBrandStatusChangeCWProxy {
  const _$AdminBrandStatusChangeCWProxyImpl(this._value);

  final AdminBrandStatusChange _value;

  @override
  AdminBrandStatusChange status(AdminBrandStatusChangeStatusEnum status) =>
      call(status: status);

  @override
  AdminBrandStatusChange reason(String reason) => call(reason: reason);

  @override
  AdminBrandStatusChange messageToBrand(String? messageToBrand) =>
      call(messageToBrand: messageToBrand);

  @override
  AdminBrandStatusChange noticeGiven(bool? noticeGiven) =>
      call(noticeGiven: noticeGiven);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandStatusChange(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandStatusChange(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminBrandStatusChange call({
    Object? status = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
    Object? messageToBrand = const $CopyWithPlaceholder(),
    Object? noticeGiven = const $CopyWithPlaceholder(),
  }) {
    return AdminBrandStatusChange(
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as AdminBrandStatusChangeStatusEnum,
      reason: reason == const $CopyWithPlaceholder() || reason == null
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String,
      messageToBrand: messageToBrand == const $CopyWithPlaceholder()
          ? _value.messageToBrand
          // ignore: cast_nullable_to_non_nullable
          : messageToBrand as String?,
      noticeGiven: noticeGiven == const $CopyWithPlaceholder()
          ? _value.noticeGiven
          // ignore: cast_nullable_to_non_nullable
          : noticeGiven as bool?,
    );
  }
}

extension $AdminBrandStatusChangeCopyWith on AdminBrandStatusChange {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminBrandStatusChange.copyWith(...)` or `instanceOfAdminBrandStatusChange.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminBrandStatusChangeCWProxy get copyWith =>
      _$AdminBrandStatusChangeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminBrandStatusChange _$AdminBrandStatusChangeFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminBrandStatusChange', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['status', 'reason']);
  final val = AdminBrandStatusChange(
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$AdminBrandStatusChangeStatusEnumEnumMap,
        v,
        unknownValue: AdminBrandStatusChangeStatusEnum.unknownDefaultOpenApi,
      ),
    ),
    reason: $checkedConvert('reason', (v) => v as String),
    messageToBrand: $checkedConvert('messageToBrand', (v) => v as String?),
    noticeGiven: $checkedConvert('noticeGiven', (v) => v as bool?),
  );
  return val;
});

Map<String, dynamic> _$AdminBrandStatusChangeToJson(
  AdminBrandStatusChange instance,
) => <String, dynamic>{
  'status': _$AdminBrandStatusChangeStatusEnumEnumMap[instance.status]!,
  'reason': instance.reason,
  'messageToBrand': ?instance.messageToBrand,
  'noticeGiven': ?instance.noticeGiven,
};

const _$AdminBrandStatusChangeStatusEnumEnumMap = {
  AdminBrandStatusChangeStatusEnum.active: 'Active',
  AdminBrandStatusChangeStatusEnum.suspended: 'Suspended',
  AdminBrandStatusChangeStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
