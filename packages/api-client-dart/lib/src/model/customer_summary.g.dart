// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_summary.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerSummaryCWProxy {
  CustomerSummary id(String id);

  CustomerSummary fullName(String fullName);

  CustomerSummary phone(String? phone);

  CustomerSummary phoneMasked(String? phoneMasked);

  CustomerSummary birthYear(int? birthYear);

  CustomerSummary visitCount(int visitCount);

  CustomerSummary noShowCount(int noShowCount);

  CustomerSummary lastVisitOn(DateTime? lastVisitOn);

  CustomerSummary lastVisitNoShowOn(DateTime? lastVisitNoShowOn);

  CustomerSummary nextAppointmentUtc(DateTime? nextAppointmentUtc);

  CustomerSummary totalSpent(Money? totalSpent);

  CustomerSummary isNew(bool? isNew);

  CustomerSummary isNoShowRisk(bool? isNoShowRisk);

  CustomerSummary tags(List<String> tags);

  CustomerSummary notes(String? notes);

  CustomerSummary messageChannel(MessageChannel? messageChannel);

  CustomerSummary lastNotification(CustomerLastNotification? lastNotification);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerSummary(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerSummary(...).copyWith(id: 12, name: "My name")
  /// ```
  CustomerSummary call({
    String id,
    String fullName,
    String? phone,
    String? phoneMasked,
    int? birthYear,
    int visitCount,
    int noShowCount,
    DateTime? lastVisitOn,
    DateTime? lastVisitNoShowOn,
    DateTime? nextAppointmentUtc,
    Money? totalSpent,
    bool? isNew,
    bool? isNoShowRisk,
    List<String> tags,
    String? notes,
    MessageChannel? messageChannel,
    CustomerLastNotification? lastNotification,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomerSummary.copyWith(...)` or call `instanceOfCustomerSummary.copyWith.fieldName(value)` for a single field.
class _$CustomerSummaryCWProxyImpl implements _$CustomerSummaryCWProxy {
  const _$CustomerSummaryCWProxyImpl(this._value);

  final CustomerSummary _value;

  @override
  CustomerSummary id(String id) => call(id: id);

  @override
  CustomerSummary fullName(String fullName) => call(fullName: fullName);

  @override
  CustomerSummary phone(String? phone) => call(phone: phone);

  @override
  CustomerSummary phoneMasked(String? phoneMasked) =>
      call(phoneMasked: phoneMasked);

  @override
  CustomerSummary birthYear(int? birthYear) => call(birthYear: birthYear);

  @override
  CustomerSummary visitCount(int visitCount) => call(visitCount: visitCount);

  @override
  CustomerSummary noShowCount(int noShowCount) =>
      call(noShowCount: noShowCount);

  @override
  CustomerSummary lastVisitOn(DateTime? lastVisitOn) =>
      call(lastVisitOn: lastVisitOn);

  @override
  CustomerSummary lastVisitNoShowOn(DateTime? lastVisitNoShowOn) =>
      call(lastVisitNoShowOn: lastVisitNoShowOn);

  @override
  CustomerSummary nextAppointmentUtc(DateTime? nextAppointmentUtc) =>
      call(nextAppointmentUtc: nextAppointmentUtc);

  @override
  CustomerSummary totalSpent(Money? totalSpent) => call(totalSpent: totalSpent);

  @override
  CustomerSummary isNew(bool? isNew) => call(isNew: isNew);

  @override
  CustomerSummary isNoShowRisk(bool? isNoShowRisk) =>
      call(isNoShowRisk: isNoShowRisk);

  @override
  CustomerSummary tags(List<String> tags) => call(tags: tags);

  @override
  CustomerSummary notes(String? notes) => call(notes: notes);

  @override
  CustomerSummary messageChannel(MessageChannel? messageChannel) =>
      call(messageChannel: messageChannel);

  @override
  CustomerSummary lastNotification(
    CustomerLastNotification? lastNotification,
  ) => call(lastNotification: lastNotification);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerSummary(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerSummary(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CustomerSummary call({
    Object? id = const $CopyWithPlaceholder(),
    Object? fullName = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? phoneMasked = const $CopyWithPlaceholder(),
    Object? birthYear = const $CopyWithPlaceholder(),
    Object? visitCount = const $CopyWithPlaceholder(),
    Object? noShowCount = const $CopyWithPlaceholder(),
    Object? lastVisitOn = const $CopyWithPlaceholder(),
    Object? lastVisitNoShowOn = const $CopyWithPlaceholder(),
    Object? nextAppointmentUtc = const $CopyWithPlaceholder(),
    Object? totalSpent = const $CopyWithPlaceholder(),
    Object? isNew = const $CopyWithPlaceholder(),
    Object? isNoShowRisk = const $CopyWithPlaceholder(),
    Object? tags = const $CopyWithPlaceholder(),
    Object? notes = const $CopyWithPlaceholder(),
    Object? messageChannel = const $CopyWithPlaceholder(),
    Object? lastNotification = const $CopyWithPlaceholder(),
  }) {
    return CustomerSummary(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      fullName: fullName == const $CopyWithPlaceholder() || fullName == null
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String,
      phone: phone == const $CopyWithPlaceholder()
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String?,
      phoneMasked: phoneMasked == const $CopyWithPlaceholder()
          ? _value.phoneMasked
          // ignore: cast_nullable_to_non_nullable
          : phoneMasked as String?,
      birthYear: birthYear == const $CopyWithPlaceholder()
          ? _value.birthYear
          // ignore: cast_nullable_to_non_nullable
          : birthYear as int?,
      visitCount:
          visitCount == const $CopyWithPlaceholder() || visitCount == null
          ? _value.visitCount
          // ignore: cast_nullable_to_non_nullable
          : visitCount as int,
      noShowCount:
          noShowCount == const $CopyWithPlaceholder() || noShowCount == null
          ? _value.noShowCount
          // ignore: cast_nullable_to_non_nullable
          : noShowCount as int,
      lastVisitOn: lastVisitOn == const $CopyWithPlaceholder()
          ? _value.lastVisitOn
          // ignore: cast_nullable_to_non_nullable
          : lastVisitOn as DateTime?,
      lastVisitNoShowOn: lastVisitNoShowOn == const $CopyWithPlaceholder()
          ? _value.lastVisitNoShowOn
          // ignore: cast_nullable_to_non_nullable
          : lastVisitNoShowOn as DateTime?,
      nextAppointmentUtc: nextAppointmentUtc == const $CopyWithPlaceholder()
          ? _value.nextAppointmentUtc
          // ignore: cast_nullable_to_non_nullable
          : nextAppointmentUtc as DateTime?,
      totalSpent: totalSpent == const $CopyWithPlaceholder()
          ? _value.totalSpent
          // ignore: cast_nullable_to_non_nullable
          : totalSpent as Money?,
      isNew: isNew == const $CopyWithPlaceholder()
          ? _value.isNew
          // ignore: cast_nullable_to_non_nullable
          : isNew as bool?,
      isNoShowRisk: isNoShowRisk == const $CopyWithPlaceholder()
          ? _value.isNoShowRisk
          // ignore: cast_nullable_to_non_nullable
          : isNoShowRisk as bool?,
      tags: tags == const $CopyWithPlaceholder() || tags == null
          ? _value.tags
          // ignore: cast_nullable_to_non_nullable
          : tags as List<String>,
      notes: notes == const $CopyWithPlaceholder()
          ? _value.notes
          // ignore: cast_nullable_to_non_nullable
          : notes as String?,
      messageChannel: messageChannel == const $CopyWithPlaceholder()
          ? _value.messageChannel
          // ignore: cast_nullable_to_non_nullable
          : messageChannel as MessageChannel?,
      lastNotification: lastNotification == const $CopyWithPlaceholder()
          ? _value.lastNotification
          // ignore: cast_nullable_to_non_nullable
          : lastNotification as CustomerLastNotification?,
    );
  }
}

extension $CustomerSummaryCopyWith on CustomerSummary {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomerSummary.copyWith(...)` or `instanceOfCustomerSummary.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerSummaryCWProxy get copyWith => _$CustomerSummaryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerSummary _$CustomerSummaryFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CustomerSummary', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'fullName',
          'visitCount',
          'noShowCount',
          'tags',
        ],
      );
      final val = CustomerSummary(
        id: $checkedConvert('id', (v) => v as String),
        fullName: $checkedConvert('fullName', (v) => v as String),
        phone: $checkedConvert('phone', (v) => v as String?),
        phoneMasked: $checkedConvert('phoneMasked', (v) => v as String?),
        birthYear: $checkedConvert('birthYear', (v) => (v as num?)?.toInt()),
        visitCount: $checkedConvert('visitCount', (v) => (v as num).toInt()),
        noShowCount: $checkedConvert('noShowCount', (v) => (v as num).toInt()),
        lastVisitOn: $checkedConvert(
          'lastVisitOn',
          (v) => _$JsonConverterFromJson<String, DateTime>(
            v,
            const DateOnlyConverter().fromJson,
          ),
        ),
        lastVisitNoShowOn: $checkedConvert(
          'lastVisitNoShowOn',
          (v) => _$JsonConverterFromJson<String, DateTime>(
            v,
            const DateOnlyConverter().fromJson,
          ),
        ),
        nextAppointmentUtc: $checkedConvert(
          'nextAppointmentUtc',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        totalSpent: $checkedConvert(
          'totalSpent',
          (v) => v == null ? null : Money.fromJson(v as Map<String, dynamic>),
        ),
        isNew: $checkedConvert('isNew', (v) => v as bool?),
        isNoShowRisk: $checkedConvert('isNoShowRisk', (v) => v as bool?),
        tags: $checkedConvert(
          'tags',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        notes: $checkedConvert('notes', (v) => v as String?),
        messageChannel: $checkedConvert(
          'messageChannel',
          (v) => $enumDecodeNullable(
            _$MessageChannelEnumMap,
            v,
            unknownValue: MessageChannel.unknownDefaultOpenApi,
          ),
        ),
        lastNotification: $checkedConvert(
          'lastNotification',
          (v) => v == null
              ? null
              : CustomerLastNotification.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CustomerSummaryToJson(CustomerSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fullName': instance.fullName,
      'phone': ?instance.phone,
      'phoneMasked': ?instance.phoneMasked,
      'birthYear': ?instance.birthYear,
      'visitCount': instance.visitCount,
      'noShowCount': instance.noShowCount,
      'lastVisitOn': ?_$JsonConverterToJson<String, DateTime>(
        instance.lastVisitOn,
        const DateOnlyConverter().toJson,
      ),
      'lastVisitNoShowOn': ?_$JsonConverterToJson<String, DateTime>(
        instance.lastVisitNoShowOn,
        const DateOnlyConverter().toJson,
      ),
      'nextAppointmentUtc': ?instance.nextAppointmentUtc?.toIso8601String(),
      'totalSpent': ?instance.totalSpent?.toJson(),
      'isNew': ?instance.isNew,
      'isNoShowRisk': ?instance.isNoShowRisk,
      'tags': instance.tags,
      'notes': ?instance.notes,
      'messageChannel': ?_$MessageChannelEnumMap[instance.messageChannel],
      'lastNotification': ?instance.lastNotification?.toJson(),
    };

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

const _$MessageChannelEnumMap = {
  MessageChannel.whatsApp: 'WhatsApp',
  MessageChannel.sms: 'Sms',
  MessageChannel.unknownDefaultOpenApi: 'unknown_default_open_api',
};

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
