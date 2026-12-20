// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet_api_client.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WalletDto _$WalletDtoFromJson(Map<String, dynamic> json) => _WalletDto(
  id: json['id'] as String,
  ledgerId: json['ledger_id'] as String,
  name: json['name'] as String,
  type: json['type'] as String,
  currencyCode: json['currency_code'] as String,
  openingBalanceMinor: (json['opening_balance_minor'] as num).toInt(),
  currentBalanceMinor: (json['current_balance_minor'] as num).toInt(),
  sortOrder: (json['sort_order'] as num).toInt(),
  isArchived: json['is_archived'] as bool,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  icon: json['icon'] as String?,
  color: json['color'] as String?,
);

Map<String, dynamic> _$WalletDtoToJson(_WalletDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'ledger_id': instance.ledgerId,
      'name': instance.name,
      'type': instance.type,
      'currency_code': instance.currencyCode,
      'opening_balance_minor': instance.openingBalanceMinor,
      'current_balance_minor': instance.currentBalanceMinor,
      'sort_order': instance.sortOrder,
      'is_archived': instance.isArchived,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'icon': instance.icon,
      'color': instance.color,
    };
