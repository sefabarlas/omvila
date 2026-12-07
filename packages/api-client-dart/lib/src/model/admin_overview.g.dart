// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_overview.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminOverviewCWProxy {
  AdminOverview generatedUtc(DateTime generatedUtc);

  AdminOverview activeBrands(AdminOverviewActiveBrands activeBrands);

  AdminOverview pendingApprovals(
    AdminOverviewPendingApprovals pendingApprovals,
  );

  AdminOverview trialing(AdminOverviewTrialing trialing);

  AdminOverview pastDue(AdminOverviewPastDue pastDue);

  AdminOverview funnel(AdminOverviewFunnel funnel);

  AdminOverview attentionBrands(List<AdminAttentionBrand> attentionBrands);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminOverview(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminOverview(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminOverview call({
    DateTime generatedUtc,
    AdminOverviewActiveBrands activeBrands,
    AdminOverviewPendingApprovals pendingApprovals,
    AdminOverviewTrialing trialing,
    AdminOverviewPastDue pastDue,
    AdminOverviewFunnel funnel,
    List<AdminAttentionBrand> attentionBrands,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminOverview.copyWith(...)` or call `instanceOfAdminOverview.copyWith.fieldName(value)` for a single field.
class _$AdminOverviewCWProxyImpl implements _$AdminOverviewCWProxy {
  const _$AdminOverviewCWProxyImpl(this._value);

  final AdminOverview _value;

  @override
  AdminOverview generatedUtc(DateTime generatedUtc) =>
      call(generatedUtc: generatedUtc);

  @override
  AdminOverview activeBrands(AdminOverviewActiveBrands activeBrands) =>
      call(activeBrands: activeBrands);

  @override
  AdminOverview pendingApprovals(
    AdminOverviewPendingApprovals pendingApprovals,
  ) => call(pendingApprovals: pendingApprovals);

  @override
  AdminOverview trialing(AdminOverviewTrialing trialing) =>
      call(trialing: trialing);

  @override
  AdminOverview pastDue(AdminOverviewPastDue pastDue) => call(pastDue: pastDue);

  @override
  AdminOverview funnel(AdminOverviewFunnel funnel) => call(funnel: funnel);

  @override
  AdminOverview attentionBrands(List<AdminAttentionBrand> attentionBrands) =>
      call(attentionBrands: attentionBrands);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminOverview(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminOverview(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminOverview call({
    Object? generatedUtc = const $CopyWithPlaceholder(),
    Object? activeBrands = const $CopyWithPlaceholder(),
    Object? pendingApprovals = const $CopyWithPlaceholder(),
    Object? trialing = const $CopyWithPlaceholder(),
    Object? pastDue = const $CopyWithPlaceholder(),
    Object? funnel = const $CopyWithPlaceholder(),
    Object? attentionBrands = const $CopyWithPlaceholder(),
  }) {
    return AdminOverview(
      generatedUtc:
          generatedUtc == const $CopyWithPlaceholder() || generatedUtc == null
          ? _value.generatedUtc
          // ignore: cast_nullable_to_non_nullable
          : generatedUtc as DateTime,
      activeBrands:
          activeBrands == const $CopyWithPlaceholder() || activeBrands == null
          ? _value.activeBrands
          // ignore: cast_nullable_to_non_nullable
          : activeBrands as AdminOverviewActiveBrands,
      pendingApprovals:
          pendingApprovals == const $CopyWithPlaceholder() ||
              pendingApprovals == null
          ? _value.pendingApprovals
          // ignore: cast_nullable_to_non_nullable
          : pendingApprovals as AdminOverviewPendingApprovals,
      trialing: trialing == const $CopyWithPlaceholder() || trialing == null
          ? _value.trialing
          // ignore: cast_nullable_to_non_nullable
          : trialing as AdminOverviewTrialing,
      pastDue: pastDue == const $CopyWithPlaceholder() || pastDue == null
          ? _value.pastDue
          // ignore: cast_nullable_to_non_nullable
          : pastDue as AdminOverviewPastDue,
      funnel: funnel == const $CopyWithPlaceholder() || funnel == null
          ? _value.funnel
          // ignore: cast_nullable_to_non_nullable
          : funnel as AdminOverviewFunnel,
      attentionBrands:
          attentionBrands == const $CopyWithPlaceholder() ||
              attentionBrands == null
          ? _value.attentionBrands
          // ignore: cast_nullable_to_non_nullable
          : attentionBrands as List<AdminAttentionBrand>,
    );
  }
}

extension $AdminOverviewCopyWith on AdminOverview {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminOverview.copyWith(...)` or `instanceOfAdminOverview.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminOverviewCWProxy get copyWith => _$AdminOverviewCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminOverview _$AdminOverviewFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminOverview', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'generatedUtc',
          'activeBrands',
          'pendingApprovals',
          'trialing',
          'pastDue',
          'funnel',
          'attentionBrands',
        ],
      );
      final val = AdminOverview(
        generatedUtc: $checkedConvert(
          'generatedUtc',
          (v) => DateTime.parse(v as String),
        ),
        activeBrands: $checkedConvert(
          'activeBrands',
          (v) => AdminOverviewActiveBrands.fromJson(v as Map<String, dynamic>),
        ),
        pendingApprovals: $checkedConvert(
          'pendingApprovals',
          (v) =>
              AdminOverviewPendingApprovals.fromJson(v as Map<String, dynamic>),
        ),
        trialing: $checkedConvert(
          'trialing',
          (v) => AdminOverviewTrialing.fromJson(v as Map<String, dynamic>),
        ),
        pastDue: $checkedConvert(
          'pastDue',
          (v) => AdminOverviewPastDue.fromJson(v as Map<String, dynamic>),
        ),
        funnel: $checkedConvert(
          'funnel',
          (v) => AdminOverviewFunnel.fromJson(v as Map<String, dynamic>),
        ),
        attentionBrands: $checkedConvert(
          'attentionBrands',
          (v) => (v as List<dynamic>)
              .map(
                (e) => AdminAttentionBrand.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AdminOverviewToJson(
  AdminOverview instance,
) => <String, dynamic>{
  'generatedUtc': instance.generatedUtc.toIso8601String(),
  'activeBrands': instance.activeBrands.toJson(),
  'pendingApprovals': instance.pendingApprovals.toJson(),
  'trialing': instance.trialing.toJson(),
  'pastDue': instance.pastDue.toJson(),
  'funnel': instance.funnel.toJson(),
  'attentionBrands': instance.attentionBrands.map((e) => e.toJson()).toList(),
};
