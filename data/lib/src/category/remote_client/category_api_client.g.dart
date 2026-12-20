// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_api_client.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CategoryDto _$CategoryDtoFromJson(Map<String, dynamic> json) => _CategoryDto(
  id: json['id'] as String,
  ledgerId: json['ledger_id'] as String,
  name: json['name'] as String,
  type: json['type'] as String,
  sortOrder: (json['sort_order'] as num).toInt(),
  isSystem: json['is_system'] as bool,
  isArchived: json['is_archived'] as bool,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  parentId: json['parent_id'] as String?,
  icon: json['icon'] as String?,
  color: json['color'] as String?,
  transactions:
      (json['transactions'] as List<dynamic>?)
          ?.map((e) => TransactionCountDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <TransactionCountDto>[],
);

Map<String, dynamic> _$CategoryDtoToJson(_CategoryDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'ledger_id': instance.ledgerId,
      'name': instance.name,
      'type': instance.type,
      'sort_order': instance.sortOrder,
      'is_system': instance.isSystem,
      'is_archived': instance.isArchived,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'parent_id': instance.parentId,
      'icon': instance.icon,
      'color': instance.color,
      'transactions': instance.transactions,
    };
