// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking_token_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BookingTokenResultCWProxy {
  BookingTokenResult bookingToken(String bookingToken);

  BookingTokenResult expiresInSeconds(int expiresInSeconds);

  BookingTokenResult phoneMasked(String phoneMasked);

  BookingTokenResult knownCustomerFirstName(String? knownCustomerFirstName);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BookingTokenResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BookingTokenResult(...).copyWith(id: 12, name: "My name")
  /// ```
  BookingTokenResult call({
    String bookingToken,
    int expiresInSeconds,
    String phoneMasked,
    String? knownCustomerFirstName,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfBookingTokenResult.copyWith(...)` or call `instanceOfBookingTokenResult.copyWith.fieldName(value)` for a single field.
class _$BookingTokenResultCWProxyImpl implements _$BookingTokenResultCWProxy {
  const _$BookingTokenResultCWProxyImpl(this._value);

  final BookingTokenResult _value;

  @override
  BookingTokenResult bookingToken(String bookingToken) =>
      call(bookingToken: bookingToken);

  @override
  BookingTokenResult expiresInSeconds(int expiresInSeconds) =>
      call(expiresInSeconds: expiresInSeconds);

  @override
  BookingTokenResult phoneMasked(String phoneMasked) =>
      call(phoneMasked: phoneMasked);

  @override
  BookingTokenResult knownCustomerFirstName(String? knownCustomerFirstName) =>
      call(knownCustomerFirstName: knownCustomerFirstName);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BookingTokenResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BookingTokenResult(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  BookingTokenResult call({
    Object? bookingToken = const $CopyWithPlaceholder(),
    Object? expiresInSeconds = const $CopyWithPlaceholder(),
    Object? phoneMasked = const $CopyWithPlaceholder(),
    Object? knownCustomerFirstName = const $CopyWithPlaceholder(),
  }) {
    return BookingTokenResult(
      bookingToken:
          bookingToken == const $CopyWithPlaceholder() || bookingToken == null
          ? _value.bookingToken
          // ignore: cast_nullable_to_non_nullable
          : bookingToken as String,
      expiresInSeconds:
          expiresInSeconds == const $CopyWithPlaceholder() ||
              expiresInSeconds == null
          ? _value.expiresInSeconds
          // ignore: cast_nullable_to_non_nullable
          : expiresInSeconds as int,
      phoneMasked:
          phoneMasked == const $CopyWithPlaceholder() || phoneMasked == null
          ? _value.phoneMasked
          // ignore: cast_nullable_to_non_nullable
          : phoneMasked as String,
      knownCustomerFirstName:
          knownCustomerFirstName == const $CopyWithPlaceholder()
          ? _value.knownCustomerFirstName
          // ignore: cast_nullable_to_non_nullable
          : knownCustomerFirstName as String?,
    );
  }
}

extension $BookingTokenResultCopyWith on BookingTokenResult {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfBookingTokenResult.copyWith(...)` or `instanceOfBookingTokenResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BookingTokenResultCWProxy get copyWith =>
      _$BookingTokenResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BookingTokenResult _$BookingTokenResultFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BookingTokenResult', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['bookingToken', 'expiresInSeconds', 'phoneMasked'],
      );
      final val = BookingTokenResult(
        bookingToken: $checkedConvert('bookingToken', (v) => v as String),
        expiresInSeconds: $checkedConvert(
          'expiresInSeconds',
          (v) => (v as num).toInt(),
        ),
        phoneMasked: $checkedConvert('phoneMasked', (v) => v as String),
        knownCustomerFirstName: $checkedConvert(
          'knownCustomerFirstName',
          (v) => v as String?,
        ),
      );
      return val;
    });

Map<String, dynamic> _$BookingTokenResultToJson(BookingTokenResult instance) =>
    <String, dynamic>{
      'bookingToken': instance.bookingToken,
      'expiresInSeconds': instance.expiresInSeconds,
      'phoneMasked': instance.phoneMasked,
      'knownCustomerFirstName': ?instance.knownCustomerFirstName,
    };
