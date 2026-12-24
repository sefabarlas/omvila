// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_suspension.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageSuspensionCWProxy {
  ManageSuspension suspendedUtc(DateTime suspendedUtc);

  ManageSuspension messageToBrand(String? messageToBrand);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageSuspension(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageSuspension(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageSuspension call({DateTime suspendedUtc, String? messageToBrand});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageSuspension.copyWith(...)` or call `instanceOfManageSuspension.copyWith.fieldName(value)` for a single field.
class _$ManageSuspensionCWProxyImpl implements _$ManageSuspensionCWProxy {
  const _$ManageSuspensionCWProxyImpl(this._value);

  final ManageSuspension _value;

  @override
  ManageSuspension suspendedUtc(DateTime suspendedUtc) =>
      call(suspendedUtc: suspendedUtc);

  @override
  ManageSuspension messageToBrand(String? messageToBrand) =>
      call(messageToBrand: messageToBrand);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageSuspension(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageSuspension(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageSuspension call({
    Object? suspendedUtc = const $CopyWithPlaceholder(),
    Object? messageToBrand = const $CopyWithPlaceholder(),
  }) {
    return ManageSuspension(
      suspendedUtc:
          suspendedUtc == const $CopyWithPlaceholder() || suspendedUtc == null
          ? _value.suspendedUtc
          // ignore: cast_nullable_to_non_nullable
          : suspendedUtc as DateTime,
      messageToBrand: messageToBrand == const $CopyWithPlaceholder()
          ? _value.messageToBrand
          // ignore: cast_nullable_to_non_nullable
          : messageToBrand as String?,
    );
  }
}

extension $ManageSuspensionCopyWith on ManageSuspension {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageSuspension.copyWith(...)` or `instanceOfManageSuspension.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageSuspensionCWProxy get copyWith => _$ManageSuspensionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageSuspension _$ManageSuspensionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ManageSuspension', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['suspendedUtc']);
      final val = ManageSuspension(
        suspendedUtc: $checkedConvert(
          'suspendedUtc',
          (v) => DateTime.parse(v as String),
        ),
        messageToBrand: $checkedConvert('messageToBrand', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$ManageSuspensionToJson(ManageSuspension instance) =>
    <String, dynamic>{
      'suspendedUtc': instance.suspendedUtc.toIso8601String(),
      'messageToBrand': ?instance.messageToBrand,
    };
