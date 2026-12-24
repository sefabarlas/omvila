// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_session.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageSessionCWProxy {
  ManageSession user(ManageSessionUser user);

  ManageSession brand(ManageSessionBrand brand);

  ManageSession suspension(ManageSuspension? suspension);

  ManageSession messageChannels(MessageChannels? messageChannels);

  ManageSession googleCalendarEnabled(bool? googleCalendarEnabled);

  ManageSession membership(ManageSessionMembership membership);

  ManageSession permissions(List<String> permissions);

  ManageSession branches(List<BranchRef> branches);

  ManageSession subscription(SubscriptionBanner subscription);

  ManageSession smsCredits(ManageSessionSmsCredits? smsCredits);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageSession(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageSession(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageSession call({
    ManageSessionUser user,
    ManageSessionBrand brand,
    ManageSuspension? suspension,
    MessageChannels? messageChannels,
    bool? googleCalendarEnabled,
    ManageSessionMembership membership,
    List<String> permissions,
    List<BranchRef> branches,
    SubscriptionBanner subscription,
    ManageSessionSmsCredits? smsCredits,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageSession.copyWith(...)` or call `instanceOfManageSession.copyWith.fieldName(value)` for a single field.
class _$ManageSessionCWProxyImpl implements _$ManageSessionCWProxy {
  const _$ManageSessionCWProxyImpl(this._value);

  final ManageSession _value;

  @override
  ManageSession user(ManageSessionUser user) => call(user: user);

  @override
  ManageSession brand(ManageSessionBrand brand) => call(brand: brand);

  @override
  ManageSession suspension(ManageSuspension? suspension) =>
      call(suspension: suspension);

  @override
  ManageSession messageChannels(MessageChannels? messageChannels) =>
      call(messageChannels: messageChannels);

  @override
  ManageSession googleCalendarEnabled(bool? googleCalendarEnabled) =>
      call(googleCalendarEnabled: googleCalendarEnabled);

  @override
  ManageSession membership(ManageSessionMembership membership) =>
      call(membership: membership);

  @override
  ManageSession permissions(List<String> permissions) =>
      call(permissions: permissions);

  @override
  ManageSession branches(List<BranchRef> branches) => call(branches: branches);

  @override
  ManageSession subscription(SubscriptionBanner subscription) =>
      call(subscription: subscription);

  @override
  ManageSession smsCredits(ManageSessionSmsCredits? smsCredits) =>
      call(smsCredits: smsCredits);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageSession(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageSession(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageSession call({
    Object? user = const $CopyWithPlaceholder(),
    Object? brand = const $CopyWithPlaceholder(),
    Object? suspension = const $CopyWithPlaceholder(),
    Object? messageChannels = const $CopyWithPlaceholder(),
    Object? googleCalendarEnabled = const $CopyWithPlaceholder(),
    Object? membership = const $CopyWithPlaceholder(),
    Object? permissions = const $CopyWithPlaceholder(),
    Object? branches = const $CopyWithPlaceholder(),
    Object? subscription = const $CopyWithPlaceholder(),
    Object? smsCredits = const $CopyWithPlaceholder(),
  }) {
    return ManageSession(
      user: user == const $CopyWithPlaceholder() || user == null
          ? _value.user
          // ignore: cast_nullable_to_non_nullable
          : user as ManageSessionUser,
      brand: brand == const $CopyWithPlaceholder() || brand == null
          ? _value.brand
          // ignore: cast_nullable_to_non_nullable
          : brand as ManageSessionBrand,
      suspension: suspension == const $CopyWithPlaceholder()
          ? _value.suspension
          // ignore: cast_nullable_to_non_nullable
          : suspension as ManageSuspension?,
      messageChannels: messageChannels == const $CopyWithPlaceholder()
          ? _value.messageChannels
          // ignore: cast_nullable_to_non_nullable
          : messageChannels as MessageChannels?,
      googleCalendarEnabled:
          googleCalendarEnabled == const $CopyWithPlaceholder()
          ? _value.googleCalendarEnabled
          // ignore: cast_nullable_to_non_nullable
          : googleCalendarEnabled as bool?,
      membership:
          membership == const $CopyWithPlaceholder() || membership == null
          ? _value.membership
          // ignore: cast_nullable_to_non_nullable
          : membership as ManageSessionMembership,
      permissions:
          permissions == const $CopyWithPlaceholder() || permissions == null
          ? _value.permissions
          // ignore: cast_nullable_to_non_nullable
          : permissions as List<String>,
      branches: branches == const $CopyWithPlaceholder() || branches == null
          ? _value.branches
          // ignore: cast_nullable_to_non_nullable
          : branches as List<BranchRef>,
      subscription:
          subscription == const $CopyWithPlaceholder() || subscription == null
          ? _value.subscription
          // ignore: cast_nullable_to_non_nullable
          : subscription as SubscriptionBanner,
      smsCredits: smsCredits == const $CopyWithPlaceholder()
          ? _value.smsCredits
          // ignore: cast_nullable_to_non_nullable
          : smsCredits as ManageSessionSmsCredits?,
    );
  }
}

extension $ManageSessionCopyWith on ManageSession {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageSession.copyWith(...)` or `instanceOfManageSession.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageSessionCWProxy get copyWith => _$ManageSessionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageSession _$ManageSessionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ManageSession', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'user',
          'brand',
          'membership',
          'permissions',
          'branches',
          'subscription',
        ],
      );
      final val = ManageSession(
        user: $checkedConvert(
          'user',
          (v) => ManageSessionUser.fromJson(v as Map<String, dynamic>),
        ),
        brand: $checkedConvert(
          'brand',
          (v) => ManageSessionBrand.fromJson(v as Map<String, dynamic>),
        ),
        suspension: $checkedConvert(
          'suspension',
          (v) => v == null
              ? null
              : ManageSuspension.fromJson(v as Map<String, dynamic>),
        ),
        messageChannels: $checkedConvert(
          'messageChannels',
          (v) => v == null
              ? null
              : MessageChannels.fromJson(v as Map<String, dynamic>),
        ),
        googleCalendarEnabled: $checkedConvert(
          'googleCalendarEnabled',
          (v) => v as bool?,
        ),
        membership: $checkedConvert(
          'membership',
          (v) => ManageSessionMembership.fromJson(v as Map<String, dynamic>),
        ),
        permissions: $checkedConvert(
          'permissions',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        branches: $checkedConvert(
          'branches',
          (v) => (v as List<dynamic>)
              .map((e) => BranchRef.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        subscription: $checkedConvert(
          'subscription',
          (v) => SubscriptionBanner.fromJson(v as Map<String, dynamic>),
        ),
        smsCredits: $checkedConvert(
          'smsCredits',
          (v) => v == null
              ? null
              : ManageSessionSmsCredits.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ManageSessionToJson(ManageSession instance) =>
    <String, dynamic>{
      'user': instance.user.toJson(),
      'brand': instance.brand.toJson(),
      'suspension': ?instance.suspension?.toJson(),
      'messageChannels': ?instance.messageChannels?.toJson(),
      'googleCalendarEnabled': ?instance.googleCalendarEnabled,
      'membership': instance.membership.toJson(),
      'permissions': instance.permissions,
      'branches': instance.branches.map((e) => e.toJson()).toList(),
      'subscription': instance.subscription.toJson(),
      'smsCredits': ?instance.smsCredits?.toJson(),
    };
