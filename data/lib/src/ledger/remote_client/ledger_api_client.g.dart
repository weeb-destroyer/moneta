// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ledger_api_client.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TransactionCountDto _$TransactionCountDtoFromJson(Map<String, dynamic> json) =>
    _TransactionCountDto(count: (json['count'] as num?)?.toInt() ?? 0);

Map<String, dynamic> _$TransactionCountDtoToJson(
  _TransactionCountDto instance,
) => <String, dynamic>{'count': instance.count};

_LedgerDto _$LedgerDtoFromJson(Map<String, dynamic> json) => _LedgerDto(
  id: json['id'] as String,
  ownerId: json['owner_id'] as String,
  name: json['name'] as String,
  baseCurrencyCode: json['base_currency_code'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  transactions:
      (json['transactions'] as List<dynamic>?)
          ?.map((e) => TransactionCountDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <TransactionCountDto>[],
  categories:
      (json['categories'] as List<dynamic>?)
          ?.map((e) => TransactionCountDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <TransactionCountDto>[],
);

Map<String, dynamic> _$LedgerDtoToJson(_LedgerDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'owner_id': instance.ownerId,
      'name': instance.name,
      'base_currency_code': instance.baseCurrencyCode,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'transactions': instance.transactions,
      'categories': instance.categories,
    };
