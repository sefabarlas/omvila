// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_session_user.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageSessionUserCWProxy {
  ManageSessionUser id(String id);

  ManageSessionUser fullName(String fullName);

  ManageSessionUser phoneMasked(String phoneMasked);

  ManageSessionUser seenHints(List<HintKey>? seenHints);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageSessionUser(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageSessionUser(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageSessionUser call({
    String id,
    String fullName,
    String phoneMasked,
    List<HintKey>? seenHints,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageSessionUser.copyWith(...)` or call `instanceOfManageSessionUser.copyWith.fieldName(value)` for a single field.
class _$ManageSessionUserCWProxyImpl implements _$ManageSessionUserCWProxy {
  const _$ManageSessionUserCWProxyImpl(this._value);

  final ManageSessionUser _value;

  @override
  ManageSessionUser id(String id) => call(id: id);

  @override
  ManageSessionUser fullName(String fullName) => call(fullName: fullName);

  @override
  ManageSessionUser phoneMasked(String phoneMasked) =>
      call(phoneMasked: phoneMasked);

  @override
  ManageSessionUser seenHints(List<HintKey>? seenHints) =>
      call(seenHints: seenHints);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageSessionUser(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageSessionUser(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageSessionUser call({
    Object? id = const $CopyWithPlaceholder(),
    Object? fullName = const $CopyWithPlaceholder(),
    Object? phoneMasked = const $CopyWithPlaceholder(),
    Object? seenHints = const $CopyWithPlaceholder(),
  }) {
    return ManageSessionUser(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      fullName: fullName == const $CopyWithPlaceholder() || fullName == null
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String,
      phoneMasked:
          phoneMasked == const $CopyWithPlaceholder() || phoneMasked == null
          ? _value.phoneMasked
          // ignore: cast_nullable_to_non_nullable
          : phoneMasked as String,
      seenHints: seenHints == const $CopyWithPlaceholder()
          ? _value.seenHints
          // ignore: cast_nullable_to_non_nullable
          : seenHints as List<HintKey>?,
    );
  }
}

extension $ManageSessionUserCopyWith on ManageSessionUser {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageSessionUser.copyWith(...)` or `instanceOfManageSessionUser.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageSessionUserCWProxy get copyWith =>
      _$ManageSessionUserCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageSessionUser _$ManageSessionUserFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ManageSessionUser', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'fullName', 'phoneMasked']);
      final val = ManageSessionUser(
        id: $checkedConvert('id', (v) => v as String),
        fullName: $checkedConvert('fullName', (v) => v as String),
        phoneMasked: $checkedConvert('phoneMasked', (v) => v as String),
        seenHints: $checkedConvert(
          'seenHints',
          (v) => (v as List<dynamic>?)
              ?.map(
                (e) => $enumDecode(
                  _$HintKeyEnumMap,
                  e,
                  unknownValue: HintKey.unknownDefaultOpenApi,
                ),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ManageSessionUserToJson(
  ManageSessionUser instance,
) => <String, dynamic>{
  'id': instance.id,
  'fullName': instance.fullName,
  'phoneMasked': instance.phoneMasked,
  'seenHints': ?instance.seenHints?.map((e) => _$HintKeyEnumMap[e]!).toList(),
};

const _$HintKeyEnumMap = {
  HintKey.calendarSwipe: 'CalendarSwipe',
  HintKey.depositConfirm: 'DepositConfirm',
  HintKey.checkout: 'Checkout',
  HintKey.walkInQueue: 'WalkInQueue',
  HintKey.waitlist: 'Waitlist',
  HintKey.unknownDefaultOpenApi: 'unknown_default_open_api',
};
