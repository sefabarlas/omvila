// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_brand_package_badge.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeBrandPackageBadgeCWProxy {
  MeBrandPackageBadge customerPackageId(String customerPackageId);

  MeBrandPackageBadge packageName(String packageName);

  MeBrandPackageBadge remainingSessions(int remainingSessions);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeBrandPackageBadge(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeBrandPackageBadge(...).copyWith(id: 12, name: "My name")
  /// ```
  MeBrandPackageBadge call({
    String customerPackageId,
    String packageName,
    int remainingSessions,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMeBrandPackageBadge.copyWith(...)` or call `instanceOfMeBrandPackageBadge.copyWith.fieldName(value)` for a single field.
class _$MeBrandPackageBadgeCWProxyImpl implements _$MeBrandPackageBadgeCWProxy {
  const _$MeBrandPackageBadgeCWProxyImpl(this._value);

  final MeBrandPackageBadge _value;

  @override
  MeBrandPackageBadge customerPackageId(String customerPackageId) =>
      call(customerPackageId: customerPackageId);

  @override
  MeBrandPackageBadge packageName(String packageName) =>
      call(packageName: packageName);

  @override
  MeBrandPackageBadge remainingSessions(int remainingSessions) =>
      call(remainingSessions: remainingSessions);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeBrandPackageBadge(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeBrandPackageBadge(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MeBrandPackageBadge call({
    Object? customerPackageId = const $CopyWithPlaceholder(),
    Object? packageName = const $CopyWithPlaceholder(),
    Object? remainingSessions = const $CopyWithPlaceholder(),
  }) {
    return MeBrandPackageBadge(
      customerPackageId:
          customerPackageId == const $CopyWithPlaceholder() ||
              customerPackageId == null
          ? _value.customerPackageId
          // ignore: cast_nullable_to_non_nullable
          : customerPackageId as String,
      packageName:
          packageName == const $CopyWithPlaceholder() || packageName == null
          ? _value.packageName
          // ignore: cast_nullable_to_non_nullable
          : packageName as String,
      remainingSessions:
          remainingSessions == const $CopyWithPlaceholder() ||
              remainingSessions == null
          ? _value.remainingSessions
          // ignore: cast_nullable_to_non_nullable
          : remainingSessions as int,
    );
  }
}

extension $MeBrandPackageBadgeCopyWith on MeBrandPackageBadge {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMeBrandPackageBadge.copyWith(...)` or `instanceOfMeBrandPackageBadge.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeBrandPackageBadgeCWProxy get copyWith =>
      _$MeBrandPackageBadgeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeBrandPackageBadge _$MeBrandPackageBadgeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MeBrandPackageBadge', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'customerPackageId',
          'packageName',
          'remainingSessions',
        ],
      );
      final val = MeBrandPackageBadge(
        customerPackageId: $checkedConvert(
          'customerPackageId',
          (v) => v as String,
        ),
        packageName: $checkedConvert('packageName', (v) => v as String),
        remainingSessions: $checkedConvert(
          'remainingSessions',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$MeBrandPackageBadgeToJson(
  MeBrandPackageBadge instance,
) => <String, dynamic>{
  'customerPackageId': instance.customerPackageId,
  'packageName': instance.packageName,
  'remainingSessions': instance.remainingSessions,
};
