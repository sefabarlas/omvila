// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ReviewPageCWProxy {
  ReviewPage items(List<ReviewView> items);

  ReviewPage nextCursor(String? nextCursor);

  ReviewPage overview(ReviewOverview overview);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ReviewPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ReviewPage(...).copyWith(id: 12, name: "My name")
  /// ```
  ReviewPage call({
    List<ReviewView> items,
    String? nextCursor,
    ReviewOverview overview,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfReviewPage.copyWith(...)` or call `instanceOfReviewPage.copyWith.fieldName(value)` for a single field.
class _$ReviewPageCWProxyImpl implements _$ReviewPageCWProxy {
  const _$ReviewPageCWProxyImpl(this._value);

  final ReviewPage _value;

  @override
  ReviewPage items(List<ReviewView> items) => call(items: items);

  @override
  ReviewPage nextCursor(String? nextCursor) => call(nextCursor: nextCursor);

  @override
  ReviewPage overview(ReviewOverview overview) => call(overview: overview);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ReviewPage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ReviewPage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ReviewPage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
    Object? overview = const $CopyWithPlaceholder(),
  }) {
    return ReviewPage(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<ReviewView>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
      overview: overview == const $CopyWithPlaceholder() || overview == null
          ? _value.overview
          // ignore: cast_nullable_to_non_nullable
          : overview as ReviewOverview,
    );
  }
}

extension $ReviewPageCopyWith on ReviewPage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfReviewPage.copyWith(...)` or `instanceOfReviewPage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ReviewPageCWProxy get copyWith => _$ReviewPageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReviewPage _$ReviewPageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ReviewPage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'nextCursor', 'overview']);
      final val = ReviewPage(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => ReviewView.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
        overview: $checkedConvert(
          'overview',
          (v) => ReviewOverview.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ReviewPageToJson(ReviewPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextCursor': instance.nextCursor,
      'overview': instance.overview.toJson(),
    };
