// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'segment_view.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SegmentViewCWProxy {
  SegmentView startUtc(DateTime startUtc);

  SegmentView endUtc(DateTime endUtc);

  SegmentView staffBusy(bool staffBusy);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SegmentView(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SegmentView(...).copyWith(id: 12, name: "My name")
  /// ```
  SegmentView call({DateTime startUtc, DateTime endUtc, bool staffBusy});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfSegmentView.copyWith(...)` or call `instanceOfSegmentView.copyWith.fieldName(value)` for a single field.
class _$SegmentViewCWProxyImpl implements _$SegmentViewCWProxy {
  const _$SegmentViewCWProxyImpl(this._value);

  final SegmentView _value;

  @override
  SegmentView startUtc(DateTime startUtc) => call(startUtc: startUtc);

  @override
  SegmentView endUtc(DateTime endUtc) => call(endUtc: endUtc);

  @override
  SegmentView staffBusy(bool staffBusy) => call(staffBusy: staffBusy);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SegmentView(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SegmentView(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  SegmentView call({
    Object? startUtc = const $CopyWithPlaceholder(),
    Object? endUtc = const $CopyWithPlaceholder(),
    Object? staffBusy = const $CopyWithPlaceholder(),
  }) {
    return SegmentView(
      startUtc: startUtc == const $CopyWithPlaceholder() || startUtc == null
          ? _value.startUtc
          // ignore: cast_nullable_to_non_nullable
          : startUtc as DateTime,
      endUtc: endUtc == const $CopyWithPlaceholder() || endUtc == null
          ? _value.endUtc
          // ignore: cast_nullable_to_non_nullable
          : endUtc as DateTime,
      staffBusy: staffBusy == const $CopyWithPlaceholder() || staffBusy == null
          ? _value.staffBusy
          // ignore: cast_nullable_to_non_nullable
          : staffBusy as bool,
    );
  }
}

extension $SegmentViewCopyWith on SegmentView {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfSegmentView.copyWith(...)` or `instanceOfSegmentView.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SegmentViewCWProxy get copyWith => _$SegmentViewCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SegmentView _$SegmentViewFromJson(Map<String, dynamic> json) => $checkedCreate(
  'SegmentView',
  json,
  ($checkedConvert) {
    $checkKeys(json, requiredKeys: const ['startUtc', 'endUtc', 'staffBusy']);
    final val = SegmentView(
      startUtc: $checkedConvert('startUtc', (v) => DateTime.parse(v as String)),
      endUtc: $checkedConvert('endUtc', (v) => DateTime.parse(v as String)),
      staffBusy: $checkedConvert('staffBusy', (v) => v as bool),
    );
    return val;
  },
);

Map<String, dynamic> _$SegmentViewToJson(SegmentView instance) =>
    <String, dynamic>{
      'startUtc': instance.startUtc.toIso8601String(),
      'endUtc': instance.endUtc.toIso8601String(),
      'staffBusy': instance.staffBusy,
    };
