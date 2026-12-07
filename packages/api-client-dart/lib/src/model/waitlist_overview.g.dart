// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'waitlist_overview.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$WaitlistOverviewCWProxy {
  WaitlistOverview waitingCount(int waitingCount);

  WaitlistOverview oldestJoinedUtc(DateTime? oldestJoinedUtc);

  WaitlistOverview convertedThisMonth(int convertedThisMonth);

  WaitlistOverview offerHoldMinutes(int offerHoldMinutes);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `WaitlistOverview(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// WaitlistOverview(...).copyWith(id: 12, name: "My name")
  /// ```
  WaitlistOverview call({
    int waitingCount,
    DateTime? oldestJoinedUtc,
    int convertedThisMonth,
    int offerHoldMinutes,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfWaitlistOverview.copyWith(...)` or call `instanceOfWaitlistOverview.copyWith.fieldName(value)` for a single field.
class _$WaitlistOverviewCWProxyImpl implements _$WaitlistOverviewCWProxy {
  const _$WaitlistOverviewCWProxyImpl(this._value);

  final WaitlistOverview _value;

  @override
  WaitlistOverview waitingCount(int waitingCount) =>
      call(waitingCount: waitingCount);

  @override
  WaitlistOverview oldestJoinedUtc(DateTime? oldestJoinedUtc) =>
      call(oldestJoinedUtc: oldestJoinedUtc);

  @override
  WaitlistOverview convertedThisMonth(int convertedThisMonth) =>
      call(convertedThisMonth: convertedThisMonth);

  @override
  WaitlistOverview offerHoldMinutes(int offerHoldMinutes) =>
      call(offerHoldMinutes: offerHoldMinutes);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `WaitlistOverview(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// WaitlistOverview(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  WaitlistOverview call({
    Object? waitingCount = const $CopyWithPlaceholder(),
    Object? oldestJoinedUtc = const $CopyWithPlaceholder(),
    Object? convertedThisMonth = const $CopyWithPlaceholder(),
    Object? offerHoldMinutes = const $CopyWithPlaceholder(),
  }) {
    return WaitlistOverview(
      waitingCount:
          waitingCount == const $CopyWithPlaceholder() || waitingCount == null
          ? _value.waitingCount
          // ignore: cast_nullable_to_non_nullable
          : waitingCount as int,
      oldestJoinedUtc: oldestJoinedUtc == const $CopyWithPlaceholder()
          ? _value.oldestJoinedUtc
          // ignore: cast_nullable_to_non_nullable
          : oldestJoinedUtc as DateTime?,
      convertedThisMonth:
          convertedThisMonth == const $CopyWithPlaceholder() ||
              convertedThisMonth == null
          ? _value.convertedThisMonth
          // ignore: cast_nullable_to_non_nullable
          : convertedThisMonth as int,
      offerHoldMinutes:
          offerHoldMinutes == const $CopyWithPlaceholder() ||
              offerHoldMinutes == null
          ? _value.offerHoldMinutes
          // ignore: cast_nullable_to_non_nullable
          : offerHoldMinutes as int,
    );
  }
}

extension $WaitlistOverviewCopyWith on WaitlistOverview {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfWaitlistOverview.copyWith(...)` or `instanceOfWaitlistOverview.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$WaitlistOverviewCWProxy get copyWith => _$WaitlistOverviewCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WaitlistOverview _$WaitlistOverviewFromJson(Map<String, dynamic> json) =>
    $checkedCreate('WaitlistOverview', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'waitingCount',
          'convertedThisMonth',
          'offerHoldMinutes',
        ],
      );
      final val = WaitlistOverview(
        waitingCount: $checkedConvert(
          'waitingCount',
          (v) => (v as num).toInt(),
        ),
        oldestJoinedUtc: $checkedConvert(
          'oldestJoinedUtc',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        convertedThisMonth: $checkedConvert(
          'convertedThisMonth',
          (v) => (v as num).toInt(),
        ),
        offerHoldMinutes: $checkedConvert(
          'offerHoldMinutes',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$WaitlistOverviewToJson(WaitlistOverview instance) =>
    <String, dynamic>{
      'waitingCount': instance.waitingCount,
      'oldestJoinedUtc': ?instance.oldestJoinedUtc?.toIso8601String(),
      'convertedThisMonth': instance.convertedThisMonth,
      'offerHoldMinutes': instance.offerHoldMinutes,
    };
