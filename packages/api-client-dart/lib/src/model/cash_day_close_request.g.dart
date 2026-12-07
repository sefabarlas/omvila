// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_day_close_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CashDayCloseRequestCWProxy {
  CashDayCloseRequest branchId(String branchId);

  CashDayCloseRequest date(DateTime date);

  CashDayCloseRequest countedCash(Money countedCash);

  CashDayCloseRequest differenceNote(String? differenceNote);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CashDayCloseRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CashDayCloseRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  CashDayCloseRequest call({
    String branchId,
    DateTime date,
    Money countedCash,
    String? differenceNote,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCashDayCloseRequest.copyWith(...)` or call `instanceOfCashDayCloseRequest.copyWith.fieldName(value)` for a single field.
class _$CashDayCloseRequestCWProxyImpl implements _$CashDayCloseRequestCWProxy {
  const _$CashDayCloseRequestCWProxyImpl(this._value);

  final CashDayCloseRequest _value;

  @override
  CashDayCloseRequest branchId(String branchId) => call(branchId: branchId);

  @override
  CashDayCloseRequest date(DateTime date) => call(date: date);

  @override
  CashDayCloseRequest countedCash(Money countedCash) =>
      call(countedCash: countedCash);

  @override
  CashDayCloseRequest differenceNote(String? differenceNote) =>
      call(differenceNote: differenceNote);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CashDayCloseRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CashDayCloseRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CashDayCloseRequest call({
    Object? branchId = const $CopyWithPlaceholder(),
    Object? date = const $CopyWithPlaceholder(),
    Object? countedCash = const $CopyWithPlaceholder(),
    Object? differenceNote = const $CopyWithPlaceholder(),
  }) {
    return CashDayCloseRequest(
      branchId: branchId == const $CopyWithPlaceholder() || branchId == null
          ? _value.branchId
          // ignore: cast_nullable_to_non_nullable
          : branchId as String,
      date: date == const $CopyWithPlaceholder() || date == null
          ? _value.date
          // ignore: cast_nullable_to_non_nullable
          : date as DateTime,
      countedCash:
          countedCash == const $CopyWithPlaceholder() || countedCash == null
          ? _value.countedCash
          // ignore: cast_nullable_to_non_nullable
          : countedCash as Money,
      differenceNote: differenceNote == const $CopyWithPlaceholder()
          ? _value.differenceNote
          // ignore: cast_nullable_to_non_nullable
          : differenceNote as String?,
    );
  }
}

extension $CashDayCloseRequestCopyWith on CashDayCloseRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCashDayCloseRequest.copyWith(...)` or `instanceOfCashDayCloseRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CashDayCloseRequestCWProxy get copyWith =>
      _$CashDayCloseRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CashDayCloseRequest _$CashDayCloseRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CashDayCloseRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['branchId', 'date', 'countedCash']);
      final val = CashDayCloseRequest(
        branchId: $checkedConvert('branchId', (v) => v as String),
        date: $checkedConvert(
          'date',
          (v) => const DateOnlyConverter().fromJson(v as String),
        ),
        countedCash: $checkedConvert(
          'countedCash',
          (v) => Money.fromJson(v as Map<String, dynamic>),
        ),
        differenceNote: $checkedConvert('differenceNote', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CashDayCloseRequestToJson(
  CashDayCloseRequest instance,
) => <String, dynamic>{
  'branchId': instance.branchId,
  'date': const DateOnlyConverter().toJson(instance.date),
  'countedCash': instance.countedCash.toJson(),
  'differenceNote': instance.differenceNote,
};
