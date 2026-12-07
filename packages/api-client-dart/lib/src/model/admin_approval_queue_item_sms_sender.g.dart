// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_approval_queue_item_sms_sender.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminApprovalQueueItemSmsSenderCWProxy {
  AdminApprovalQueueItemSmsSender requestedName(String requestedName);

  AdminApprovalQueueItemSmsSender currentEffectiveName(
    String currentEffectiveName,
  );

  AdminApprovalQueueItemSmsSender version(String version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminApprovalQueueItemSmsSender(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminApprovalQueueItemSmsSender(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminApprovalQueueItemSmsSender call({
    String requestedName,
    String currentEffectiveName,
    String version,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminApprovalQueueItemSmsSender.copyWith(...)` or call `instanceOfAdminApprovalQueueItemSmsSender.copyWith.fieldName(value)` for a single field.
class _$AdminApprovalQueueItemSmsSenderCWProxyImpl
    implements _$AdminApprovalQueueItemSmsSenderCWProxy {
  const _$AdminApprovalQueueItemSmsSenderCWProxyImpl(this._value);

  final AdminApprovalQueueItemSmsSender _value;

  @override
  AdminApprovalQueueItemSmsSender requestedName(String requestedName) =>
      call(requestedName: requestedName);

  @override
  AdminApprovalQueueItemSmsSender currentEffectiveName(
    String currentEffectiveName,
  ) => call(currentEffectiveName: currentEffectiveName);

  @override
  AdminApprovalQueueItemSmsSender version(String version) =>
      call(version: version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminApprovalQueueItemSmsSender(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminApprovalQueueItemSmsSender(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminApprovalQueueItemSmsSender call({
    Object? requestedName = const $CopyWithPlaceholder(),
    Object? currentEffectiveName = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return AdminApprovalQueueItemSmsSender(
      requestedName:
          requestedName == const $CopyWithPlaceholder() || requestedName == null
          ? _value.requestedName
          // ignore: cast_nullable_to_non_nullable
          : requestedName as String,
      currentEffectiveName:
          currentEffectiveName == const $CopyWithPlaceholder() ||
              currentEffectiveName == null
          ? _value.currentEffectiveName
          // ignore: cast_nullable_to_non_nullable
          : currentEffectiveName as String,
      version: version == const $CopyWithPlaceholder() || version == null
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
    );
  }
}

extension $AdminApprovalQueueItemSmsSenderCopyWith
    on AdminApprovalQueueItemSmsSender {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminApprovalQueueItemSmsSender.copyWith(...)` or `instanceOfAdminApprovalQueueItemSmsSender.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminApprovalQueueItemSmsSenderCWProxy get copyWith =>
      _$AdminApprovalQueueItemSmsSenderCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminApprovalQueueItemSmsSender _$AdminApprovalQueueItemSmsSenderFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminApprovalQueueItemSmsSender', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['requestedName', 'currentEffectiveName', 'version'],
  );
  final val = AdminApprovalQueueItemSmsSender(
    requestedName: $checkedConvert('requestedName', (v) => v as String),
    currentEffectiveName: $checkedConvert(
      'currentEffectiveName',
      (v) => v as String,
    ),
    version: $checkedConvert('version', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$AdminApprovalQueueItemSmsSenderToJson(
  AdminApprovalQueueItemSmsSender instance,
) => <String, dynamic>{
  'requestedName': instance.requestedName,
  'currentEffectiveName': instance.currentEffectiveName,
  'version': instance.version,
};
