// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_api_client.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TransactionCreateRequestDto _$TransactionCreateRequestDtoFromJson(
  Map<String, dynamic> json,
) => _TransactionCreateRequestDto(
  ledgerId: json['ledger_id'] as String,
  type: json['type'] as String,
  transactedAt: json['transacted_at'] as String,
  incurredAt: json['incurred_at'] as String,
  walletId: json['wallet_id'] as String,
  amountMinor: (json['amount_minor'] as num).toInt(),
  currencyCode: json['currency_code'] as String,
  exchangeRate: (json['exchange_rate'] as num).toDouble(),
  baseAmountMinor: (json['base_amount_minor'] as num).toInt(),
  categoryId: json['category_id'] as String?,
  destinationWalletId: json['destination_wallet_id'] as String?,
  destinationAmountMinor: (json['destination_amount_minor'] as num?)?.toInt(),
  destinationCurrencyCode: json['destination_currency_code'] as String?,
  description: json['description'] as String?,
  note: json['note'] as String?,
);

Map<String, dynamic> _$TransactionCreateRequestDtoToJson(
  _TransactionCreateRequestDto instance,
) => <String, dynamic>{
  'ledger_id': instance.ledgerId,
  'type': instance.type,
  'transacted_at': instance.transactedAt,
  'incurred_at': instance.incurredAt,
  'wallet_id': instance.walletId,
  'amount_minor': instance.amountMinor,
  'currency_code': instance.currencyCode,
  'exchange_rate': instance.exchangeRate,
  'base_amount_minor': instance.baseAmountMinor,
  'category_id': instance.categoryId,
  'destination_wallet_id': instance.destinationWalletId,
  'destination_amount_minor': instance.destinationAmountMinor,
  'destination_currency_code': instance.destinationCurrencyCode,
  'description': instance.description,
  'note': instance.note,
};

_TransactionUpdateRequestDto _$TransactionUpdateRequestDtoFromJson(
  Map<String, dynamic> json,
) => _TransactionUpdateRequestDto(
  type: json['type'] as String,
  transactedAt: json['transacted_at'] as String,
  incurredAt: json['incurred_at'] as String,
  walletId: json['wallet_id'] as String,
  amountMinor: (json['amount_minor'] as num).toInt(),
  currencyCode: json['currency_code'] as String,
  exchangeRate: (json['exchange_rate'] as num).toDouble(),
  baseAmountMinor: (json['base_amount_minor'] as num).toInt(),
  categoryId: json['category_id'] as String?,
  destinationWalletId: json['destination_wallet_id'] as String?,
  destinationAmountMinor: (json['destination_amount_minor'] as num?)?.toInt(),
  destinationCurrencyCode: json['destination_currency_code'] as String?,
  description: json['description'] as String?,
  note: json['note'] as String?,
);

Map<String, dynamic> _$TransactionUpdateRequestDtoToJson(
  _TransactionUpdateRequestDto instance,
) => <String, dynamic>{
  'type': instance.type,
  'transacted_at': instance.transactedAt,
  'incurred_at': instance.incurredAt,
  'wallet_id': instance.walletId,
  'amount_minor': instance.amountMinor,
  'currency_code': instance.currencyCode,
  'exchange_rate': instance.exchangeRate,
  'base_amount_minor': instance.baseAmountMinor,
  'category_id': instance.categoryId,
  'destination_wallet_id': instance.destinationWalletId,
  'destination_amount_minor': instance.destinationAmountMinor,
  'destination_currency_code': instance.destinationCurrencyCode,
  'description': instance.description,
  'note': instance.note,
};

_TransactionDto _$TransactionDtoFromJson(
  Map<String, dynamic> json,
) => _TransactionDto(
  id: json['id'] as String,
  ledgerId: json['ledger_id'] as String,
  type: json['type'] as String,
  transactedAt: DateTime.parse(json['transacted_at'] as String),
  incurredAt: DateTime.parse(json['incurred_at'] as String),
  walletId: json['wallet_id'] as String,
  amountMinor: (json['amount_minor'] as num).toInt(),
  currencyCode: json['currency_code'] as String,
  exchangeRate: _parseNumericDouble(json['exchange_rate']),
  baseAmountMinor: (json['base_amount_minor'] as num).toInt(),
  createdBy: json['created_by'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  categoryId: json['category_id'] as String?,
  destinationWalletId: json['destination_wallet_id'] as String?,
  destinationAmountMinor: (json['destination_amount_minor'] as num?)?.toInt(),
  destinationCurrencyCode: json['destination_currency_code'] as String?,
  description: json['description'] as String?,
  note: json['note'] as String?,
  groupId: json['group_id'] as String?,
  contactIds: json['transaction_contacts'] == null
      ? const <String>[]
      : _parseContactIds(json['transaction_contacts']),
  reminder: _parseEmbeddedReminder(json['reminders']),
  originDebtContact: _parseOriginDebtContact(json['origin_debts']),
  settlementDebtContact: _parseSettlementDebtContact(json['settlement_debts']),
  settlementInterestDebtContact: _parseSettlementDebtContact(
    json['settlement_interest_debts'],
  ),
);

Map<String, dynamic> _$TransactionDtoToJson(_TransactionDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'ledger_id': instance.ledgerId,
      'type': instance.type,
      'transacted_at': instance.transactedAt.toIso8601String(),
      'incurred_at': instance.incurredAt.toIso8601String(),
      'wallet_id': instance.walletId,
      'amount_minor': instance.amountMinor,
      'currency_code': instance.currencyCode,
      'exchange_rate': instance.exchangeRate,
      'base_amount_minor': instance.baseAmountMinor,
      'created_by': instance.createdBy,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'category_id': instance.categoryId,
      'destination_wallet_id': instance.destinationWalletId,
      'destination_amount_minor': instance.destinationAmountMinor,
      'destination_currency_code': instance.destinationCurrencyCode,
      'description': instance.description,
      'note': instance.note,
      'group_id': instance.groupId,
      'transaction_contacts': instance.contactIds,
    };

_SplitExpenseParticipantDto _$SplitExpenseParticipantDtoFromJson(
  Map<String, dynamic> json,
) => _SplitExpenseParticipantDto(
  debtId: json['debt_id'] as String,
  contactId: json['contact_id'] as String,
  contactName: json['contact_name'] as String,
  transactionId: json['transaction_id'] as String,
  amountMinor: (json['amount_minor'] as num).toInt(),
  remainingMinor: (json['remaining_minor'] as num).toInt(),
  hasSettlements: json['has_settlements'] as bool,
);

Map<String, dynamic> _$SplitExpenseParticipantDtoToJson(
  _SplitExpenseParticipantDto instance,
) => <String, dynamic>{
  'debt_id': instance.debtId,
  'contact_id': instance.contactId,
  'contact_name': instance.contactName,
  'transaction_id': instance.transactionId,
  'amount_minor': instance.amountMinor,
  'remaining_minor': instance.remainingMinor,
  'has_settlements': instance.hasSettlements,
};
