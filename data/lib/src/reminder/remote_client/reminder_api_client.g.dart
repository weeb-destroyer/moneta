// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminder_api_client.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ReminderTransactionSummaryDto _$ReminderTransactionSummaryDtoFromJson(
  Map<String, dynamic> json,
) => _ReminderTransactionSummaryDto(
  amountMinor: (json['amount_minor'] as num).toInt(),
  currencyCode: json['currency_code'] as String,
  ledgerId: json['ledger_id'] as String,
  categoryId: json['category_id'] as String?,
);

Map<String, dynamic> _$ReminderTransactionSummaryDtoToJson(
  _ReminderTransactionSummaryDto instance,
) => <String, dynamic>{
  'amount_minor': instance.amountMinor,
  'currency_code': instance.currencyCode,
  'ledger_id': instance.ledgerId,
  'category_id': instance.categoryId,
};

_ReminderDto _$ReminderDtoFromJson(Map<String, dynamic> json) => _ReminderDto(
  id: json['id'] as String,
  ownerId: json['owner_id'] as String,
  title: json['title'] as String,
  remindAt: DateTime.parse(json['remind_at'] as String),
  status: json['status'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  transactionId: json['transaction_id'] as String?,
  completedAt: json['completed_at'] == null
      ? null
      : DateTime.parse(json['completed_at'] as String),
  note: json['note'] as String?,
  transaction: _parseEmbeddedTransaction(json['transactions']),
);

Map<String, dynamic> _$ReminderDtoToJson(_ReminderDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'owner_id': instance.ownerId,
      'title': instance.title,
      'remind_at': instance.remindAt.toIso8601String(),
      'status': instance.status,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'transaction_id': instance.transactionId,
      'completed_at': instance.completedAt?.toIso8601String(),
      'note': instance.note,
      'transactions': instance.transaction,
    };
