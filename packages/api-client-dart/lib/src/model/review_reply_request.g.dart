// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review_reply_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ReviewReplyRequestCWProxy {
  ReviewReplyRequest text(String text);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ReviewReplyRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ReviewReplyRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  ReviewReplyRequest call({String text});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfReviewReplyRequest.copyWith(...)` or call `instanceOfReviewReplyRequest.copyWith.fieldName(value)` for a single field.
class _$ReviewReplyRequestCWProxyImpl implements _$ReviewReplyRequestCWProxy {
  const _$ReviewReplyRequestCWProxyImpl(this._value);

  final ReviewReplyRequest _value;

  @override
  ReviewReplyRequest text(String text) => call(text: text);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ReviewReplyRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ReviewReplyRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ReviewReplyRequest call({Object? text = const $CopyWithPlaceholder()}) {
    return ReviewReplyRequest(
      text: text == const $CopyWithPlaceholder() || text == null
          ? _value.text
          // ignore: cast_nullable_to_non_nullable
          : text as String,
    );
  }
}

extension $ReviewReplyRequestCopyWith on ReviewReplyRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfReviewReplyRequest.copyWith(...)` or `instanceOfReviewReplyRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ReviewReplyRequestCWProxy get copyWith =>
      _$ReviewReplyRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReviewReplyRequest _$ReviewReplyRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ReviewReplyRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['text']);
      final val = ReviewReplyRequest(
        text: $checkedConvert('text', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$ReviewReplyRequestToJson(ReviewReplyRequest instance) =>
    <String, dynamic>{'text': instance.text};
