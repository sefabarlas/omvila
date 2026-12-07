// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_account_deletion_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeAccountDeletionResultCWProxy {
  MeAccountDeletionResult deletedUtc(DateTime deletedUtc);

  MeAccountDeletionResult cancelledAppointmentCount(
    int cancelledAppointmentCount,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeAccountDeletionResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeAccountDeletionResult(...).copyWith(id: 12, name: "My name")
  /// ```
  MeAccountDeletionResult call({
    DateTime deletedUtc,
    int cancelledAppointmentCount,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMeAccountDeletionResult.copyWith(...)` or call `instanceOfMeAccountDeletionResult.copyWith.fieldName(value)` for a single field.
class _$MeAccountDeletionResultCWProxyImpl
    implements _$MeAccountDeletionResultCWProxy {
  const _$MeAccountDeletionResultCWProxyImpl(this._value);

  final MeAccountDeletionResult _value;

  @override
  MeAccountDeletionResult deletedUtc(DateTime deletedUtc) =>
      call(deletedUtc: deletedUtc);

  @override
  MeAccountDeletionResult cancelledAppointmentCount(
    int cancelledAppointmentCount,
  ) => call(cancelledAppointmentCount: cancelledAppointmentCount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeAccountDeletionResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeAccountDeletionResult(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MeAccountDeletionResult call({
    Object? deletedUtc = const $CopyWithPlaceholder(),
    Object? cancelledAppointmentCount = const $CopyWithPlaceholder(),
  }) {
    return MeAccountDeletionResult(
      deletedUtc:
          deletedUtc == const $CopyWithPlaceholder() || deletedUtc == null
          ? _value.deletedUtc
          // ignore: cast_nullable_to_non_nullable
          : deletedUtc as DateTime,
      cancelledAppointmentCount:
          cancelledAppointmentCount == const $CopyWithPlaceholder() ||
              cancelledAppointmentCount == null
          ? _value.cancelledAppointmentCount
          // ignore: cast_nullable_to_non_nullable
          : cancelledAppointmentCount as int,
    );
  }
}

extension $MeAccountDeletionResultCopyWith on MeAccountDeletionResult {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMeAccountDeletionResult.copyWith(...)` or `instanceOfMeAccountDeletionResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeAccountDeletionResultCWProxy get copyWith =>
      _$MeAccountDeletionResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeAccountDeletionResult _$MeAccountDeletionResultFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MeAccountDeletionResult', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['deletedUtc', 'cancelledAppointmentCount'],
  );
  final val = MeAccountDeletionResult(
    deletedUtc: $checkedConvert(
      'deletedUtc',
      (v) => DateTime.parse(v as String),
    ),
    cancelledAppointmentCount: $checkedConvert(
      'cancelledAppointmentCount',
      (v) => (v as num).toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$MeAccountDeletionResultToJson(
  MeAccountDeletionResult instance,
) => <String, dynamic>{
  'deletedUtc': instance.deletedUtc.toIso8601String(),
  'cancelledAppointmentCount': instance.cancelledAppointmentCount,
};
