// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rebook_due_customer.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RebookDueCustomerCWProxy {
  RebookDueCustomer id(String id);

  RebookDueCustomer fullName(String fullName);

  RebookDueCustomer phone(String phone);

  RebookDueCustomer visitCount(int visitCount);

  RebookDueCustomer lastVisitOn(DateTime lastVisitOn);

  RebookDueCustomer usualIntervalDays(int usualIntervalDays);

  RebookDueCustomer overdueDays(int overdueDays);

  RebookDueCustomer lastServiceNames(List<String> lastServiceNames);

  RebookDueCustomer lastStaffNames(List<String> lastStaffNames);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `RebookDueCustomer(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// RebookDueCustomer(...).copyWith(id: 12, name: "My name")
  /// ```
  RebookDueCustomer call({
    String id,
    String fullName,
    String phone,
    int visitCount,
    DateTime lastVisitOn,
    int usualIntervalDays,
    int overdueDays,
    List<String> lastServiceNames,
    List<String> lastStaffNames,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfRebookDueCustomer.copyWith(...)` or call `instanceOfRebookDueCustomer.copyWith.fieldName(value)` for a single field.
class _$RebookDueCustomerCWProxyImpl implements _$RebookDueCustomerCWProxy {
  const _$RebookDueCustomerCWProxyImpl(this._value);

  final RebookDueCustomer _value;

  @override
  RebookDueCustomer id(String id) => call(id: id);

  @override
  RebookDueCustomer fullName(String fullName) => call(fullName: fullName);

  @override
  RebookDueCustomer phone(String phone) => call(phone: phone);

  @override
  RebookDueCustomer visitCount(int visitCount) => call(visitCount: visitCount);

  @override
  RebookDueCustomer lastVisitOn(DateTime lastVisitOn) =>
      call(lastVisitOn: lastVisitOn);

  @override
  RebookDueCustomer usualIntervalDays(int usualIntervalDays) =>
      call(usualIntervalDays: usualIntervalDays);

  @override
  RebookDueCustomer overdueDays(int overdueDays) =>
      call(overdueDays: overdueDays);

  @override
  RebookDueCustomer lastServiceNames(List<String> lastServiceNames) =>
      call(lastServiceNames: lastServiceNames);

  @override
  RebookDueCustomer lastStaffNames(List<String> lastStaffNames) =>
      call(lastStaffNames: lastStaffNames);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `RebookDueCustomer(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// RebookDueCustomer(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  RebookDueCustomer call({
    Object? id = const $CopyWithPlaceholder(),
    Object? fullName = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? visitCount = const $CopyWithPlaceholder(),
    Object? lastVisitOn = const $CopyWithPlaceholder(),
    Object? usualIntervalDays = const $CopyWithPlaceholder(),
    Object? overdueDays = const $CopyWithPlaceholder(),
    Object? lastServiceNames = const $CopyWithPlaceholder(),
    Object? lastStaffNames = const $CopyWithPlaceholder(),
  }) {
    return RebookDueCustomer(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      fullName: fullName == const $CopyWithPlaceholder() || fullName == null
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String,
      phone: phone == const $CopyWithPlaceholder() || phone == null
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String,
      visitCount:
          visitCount == const $CopyWithPlaceholder() || visitCount == null
          ? _value.visitCount
          // ignore: cast_nullable_to_non_nullable
          : visitCount as int,
      lastVisitOn:
          lastVisitOn == const $CopyWithPlaceholder() || lastVisitOn == null
          ? _value.lastVisitOn
          // ignore: cast_nullable_to_non_nullable
          : lastVisitOn as DateTime,
      usualIntervalDays:
          usualIntervalDays == const $CopyWithPlaceholder() ||
              usualIntervalDays == null
          ? _value.usualIntervalDays
          // ignore: cast_nullable_to_non_nullable
          : usualIntervalDays as int,
      overdueDays:
          overdueDays == const $CopyWithPlaceholder() || overdueDays == null
          ? _value.overdueDays
          // ignore: cast_nullable_to_non_nullable
          : overdueDays as int,
      lastServiceNames:
          lastServiceNames == const $CopyWithPlaceholder() ||
              lastServiceNames == null
          ? _value.lastServiceNames
          // ignore: cast_nullable_to_non_nullable
          : lastServiceNames as List<String>,
      lastStaffNames:
          lastStaffNames == const $CopyWithPlaceholder() ||
              lastStaffNames == null
          ? _value.lastStaffNames
          // ignore: cast_nullable_to_non_nullable
          : lastStaffNames as List<String>,
    );
  }
}

extension $RebookDueCustomerCopyWith on RebookDueCustomer {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfRebookDueCustomer.copyWith(...)` or `instanceOfRebookDueCustomer.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RebookDueCustomerCWProxy get copyWith =>
      _$RebookDueCustomerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RebookDueCustomer _$RebookDueCustomerFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RebookDueCustomer', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'fullName',
          'phone',
          'visitCount',
          'lastVisitOn',
          'usualIntervalDays',
          'overdueDays',
          'lastServiceNames',
          'lastStaffNames',
        ],
      );
      final val = RebookDueCustomer(
        id: $checkedConvert('id', (v) => v as String),
        fullName: $checkedConvert('fullName', (v) => v as String),
        phone: $checkedConvert('phone', (v) => v as String),
        visitCount: $checkedConvert('visitCount', (v) => (v as num).toInt()),
        lastVisitOn: $checkedConvert(
          'lastVisitOn',
          (v) => const DateOnlyConverter().fromJson(v as String),
        ),
        usualIntervalDays: $checkedConvert(
          'usualIntervalDays',
          (v) => (v as num).toInt(),
        ),
        overdueDays: $checkedConvert('overdueDays', (v) => (v as num).toInt()),
        lastServiceNames: $checkedConvert(
          'lastServiceNames',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        lastStaffNames: $checkedConvert(
          'lastStaffNames',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$RebookDueCustomerToJson(RebookDueCustomer instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fullName': instance.fullName,
      'phone': instance.phone,
      'visitCount': instance.visitCount,
      'lastVisitOn': const DateOnlyConverter().toJson(instance.lastVisitOn),
      'usualIntervalDays': instance.usualIntervalDays,
      'overdueDays': instance.overdueDays,
      'lastServiceNames': instance.lastServiceNames,
      'lastStaffNames': instance.lastStaffNames,
    };
