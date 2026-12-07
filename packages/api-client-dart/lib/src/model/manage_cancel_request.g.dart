// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_cancel_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageCancelRequestCWProxy {
  ManageCancelRequest reason(ManageCancelRequestReasonEnum reason);

  ManageCancelRequest note(String? note);

  ManageCancelRequest scope(ManageCancelRequestScopeEnum? scope);

  ManageCancelRequest notifyCustomer(bool? notifyCustomer);

  ManageCancelRequest offerToWaitlist(bool? offerToWaitlist);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageCancelRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageCancelRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageCancelRequest call({
    ManageCancelRequestReasonEnum reason,
    String? note,
    ManageCancelRequestScopeEnum? scope,
    bool? notifyCustomer,
    bool? offerToWaitlist,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageCancelRequest.copyWith(...)` or call `instanceOfManageCancelRequest.copyWith.fieldName(value)` for a single field.
class _$ManageCancelRequestCWProxyImpl implements _$ManageCancelRequestCWProxy {
  const _$ManageCancelRequestCWProxyImpl(this._value);

  final ManageCancelRequest _value;

  @override
  ManageCancelRequest reason(ManageCancelRequestReasonEnum reason) =>
      call(reason: reason);

  @override
  ManageCancelRequest note(String? note) => call(note: note);

  @override
  ManageCancelRequest scope(ManageCancelRequestScopeEnum? scope) =>
      call(scope: scope);

  @override
  ManageCancelRequest notifyCustomer(bool? notifyCustomer) =>
      call(notifyCustomer: notifyCustomer);

  @override
  ManageCancelRequest offerToWaitlist(bool? offerToWaitlist) =>
      call(offerToWaitlist: offerToWaitlist);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageCancelRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageCancelRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageCancelRequest call({
    Object? reason = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
    Object? scope = const $CopyWithPlaceholder(),
    Object? notifyCustomer = const $CopyWithPlaceholder(),
    Object? offerToWaitlist = const $CopyWithPlaceholder(),
  }) {
    return ManageCancelRequest(
      reason: reason == const $CopyWithPlaceholder() || reason == null
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as ManageCancelRequestReasonEnum,
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
      scope: scope == const $CopyWithPlaceholder()
          ? _value.scope
          // ignore: cast_nullable_to_non_nullable
          : scope as ManageCancelRequestScopeEnum?,
      notifyCustomer: notifyCustomer == const $CopyWithPlaceholder()
          ? _value.notifyCustomer
          // ignore: cast_nullable_to_non_nullable
          : notifyCustomer as bool?,
      offerToWaitlist: offerToWaitlist == const $CopyWithPlaceholder()
          ? _value.offerToWaitlist
          // ignore: cast_nullable_to_non_nullable
          : offerToWaitlist as bool?,
    );
  }
}

extension $ManageCancelRequestCopyWith on ManageCancelRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageCancelRequest.copyWith(...)` or `instanceOfManageCancelRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageCancelRequestCWProxy get copyWith =>
      _$ManageCancelRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageCancelRequest _$ManageCancelRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ManageCancelRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['reason']);
      final val = ManageCancelRequest(
        reason: $checkedConvert(
          'reason',
          (v) => $enumDecode(
            _$ManageCancelRequestReasonEnumEnumMap,
            v,
            unknownValue: ManageCancelRequestReasonEnum.unknownDefaultOpenApi,
          ),
        ),
        note: $checkedConvert('note', (v) => v as String?),
        scope: $checkedConvert(
          'scope',
          (v) => $enumDecodeNullable(
            _$ManageCancelRequestScopeEnumEnumMap,
            v,
            unknownValue: ManageCancelRequestScopeEnum.unknownDefaultOpenApi,
          ),
        ),
        notifyCustomer: $checkedConvert(
          'notifyCustomer',
          (v) => v as bool? ?? true,
        ),
        offerToWaitlist: $checkedConvert(
          'offerToWaitlist',
          (v) => v as bool? ?? true,
        ),
      );
      return val;
    });

Map<String, dynamic> _$ManageCancelRequestToJson(
  ManageCancelRequest instance,
) => <String, dynamic>{
  'reason': _$ManageCancelRequestReasonEnumEnumMap[instance.reason]!,
  'note': instance.note,
  'scope': ?_$ManageCancelRequestScopeEnumEnumMap[instance.scope],
  'notifyCustomer': ?instance.notifyCustomer,
  'offerToWaitlist': ?instance.offerToWaitlist,
};

const _$ManageCancelRequestReasonEnumEnumMap = {
  ManageCancelRequestReasonEnum.customerRequested: 'CustomerRequested',
  ManageCancelRequestReasonEnum.staffUnavailable: 'StaffUnavailable',
  ManageCancelRequestReasonEnum.other: 'Other',
  ManageCancelRequestReasonEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$ManageCancelRequestScopeEnumEnumMap = {
  ManageCancelRequestScopeEnum.thisOnly: 'ThisOnly',
  ManageCancelRequestScopeEnum.thisAndFollowing: 'ThisAndFollowing',
  ManageCancelRequestScopeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
