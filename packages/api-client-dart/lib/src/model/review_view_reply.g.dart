// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review_view_reply.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ReviewViewReplyCWProxy {
  ReviewViewReply text(String text);

  ReviewViewReply repliedUtc(DateTime repliedUtc);

  ReviewViewReply repliedByName(String? repliedByName);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ReviewViewReply(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ReviewViewReply(...).copyWith(id: 12, name: "My name")
  /// ```
  ReviewViewReply call({
    String text,
    DateTime repliedUtc,
    String? repliedByName,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfReviewViewReply.copyWith(...)` or call `instanceOfReviewViewReply.copyWith.fieldName(value)` for a single field.
class _$ReviewViewReplyCWProxyImpl implements _$ReviewViewReplyCWProxy {
  const _$ReviewViewReplyCWProxyImpl(this._value);

  final ReviewViewReply _value;

  @override
  ReviewViewReply text(String text) => call(text: text);

  @override
  ReviewViewReply repliedUtc(DateTime repliedUtc) =>
      call(repliedUtc: repliedUtc);

  @override
  ReviewViewReply repliedByName(String? repliedByName) =>
      call(repliedByName: repliedByName);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ReviewViewReply(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ReviewViewReply(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ReviewViewReply call({
    Object? text = const $CopyWithPlaceholder(),
    Object? repliedUtc = const $CopyWithPlaceholder(),
    Object? repliedByName = const $CopyWithPlaceholder(),
  }) {
    return ReviewViewReply(
      text: text == const $CopyWithPlaceholder() || text == null
          ? _value.text
          // ignore: cast_nullable_to_non_nullable
          : text as String,
      repliedUtc:
          repliedUtc == const $CopyWithPlaceholder() || repliedUtc == null
          ? _value.repliedUtc
          // ignore: cast_nullable_to_non_nullable
          : repliedUtc as DateTime,
      repliedByName: repliedByName == const $CopyWithPlaceholder()
          ? _value.repliedByName
          // ignore: cast_nullable_to_non_nullable
          : repliedByName as String?,
    );
  }
}

extension $ReviewViewReplyCopyWith on ReviewViewReply {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfReviewViewReply.copyWith(...)` or `instanceOfReviewViewReply.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ReviewViewReplyCWProxy get copyWith => _$ReviewViewReplyCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReviewViewReply _$ReviewViewReplyFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ReviewViewReply', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['text', 'repliedUtc']);
      final val = ReviewViewReply(
        text: $checkedConvert('text', (v) => v as String),
        repliedUtc: $checkedConvert(
          'repliedUtc',
          (v) => DateTime.parse(v as String),
        ),
        repliedByName: $checkedConvert('repliedByName', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$ReviewViewReplyToJson(ReviewViewReply instance) =>
    <String, dynamic>{
      'text': instance.text,
      'repliedUtc': instance.repliedUtc.toIso8601String(),
      'repliedByName': ?instance.repliedByName,
    };
