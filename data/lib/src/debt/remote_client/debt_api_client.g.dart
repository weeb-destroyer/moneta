// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'debt_api_client.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DebtSettlementDto _$DebtSettlementDtoFromJson(Map<String, dynamic> json) =>
    _DebtSettlementDto(
      id: json['id'] as String,
      debtId: json['debt_id'] as String,
      principalMinor: (json['principal_minor'] as num).toInt(),
      interestMinor: (json['interest_minor'] as num?)?.toInt() ?? 0,
      settledAt: DateTime.parse(json['settled_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      transactionId: json['transaction_id'] as String?,
      interestTransactionId: json['interest_transaction_id'] as String?,
      note: json['note'] as String?,
    );

Map<String, dynamic> _$DebtSettlementDtoToJson(_DebtSettlementDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'debt_id': instance.debtId,
      'principal_minor': instance.principalMinor,
      'interest_minor': instance.interestMinor,
      'settled_at': instance.settledAt.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
      'transaction_id': instance.transactionId,
      'interest_transaction_id': instance.interestTransactionId,
      'note': instance.note,
    };

_DebtOriginTransactionDto _$DebtOriginTransactionDtoFromJson(
  Map<String, dynamic> json,
) => _DebtOriginTransactionDto(
  ledgerId: json['ledger_id'] as String,
  walletId: json['wallet_id'] as String,
);

Map<String, dynamic> _$DebtOriginTransactionDtoToJson(
  _DebtOriginTransactionDto instance,
) => <String, dynamic>{
  'ledger_id': instance.ledgerId,
  'wallet_id': instance.walletId,
};

_DebtDto _$DebtDtoFromJson(Map<String, dynamic> json) => _DebtDto(
  id: json['id'] as String,
  ownerId: json['owner_id'] as String,
  contactId: json['contact_id'] as String,
  direction: json['direction'] as String,
  title: json['title'] as String,
  currencyCode: json['currency_code'] as String,
  principalMinor: (json['principal_minor'] as num).toInt(),
  remainingMinor: (json['remaining_minor'] as num).toInt(),
  issuedAt: DateTime.parse(json['issued_at'] as String),
  status: json['status'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  dueAt: json['due_at'] == null
      ? null
      : DateTime.parse(json['due_at'] as String),
  originTransactionId: json['origin_transaction_id'] as String?,
  originTransaction: json['origin_transaction'] == null
      ? null
      : DebtOriginTransactionDto.fromJson(
          json['origin_transaction'] as Map<String, dynamic>,
        ),
  note: json['note'] as String?,
  settlements:
      (json['debt_settlements'] as List<dynamic>?)
          ?.map((e) => DebtSettlementDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <DebtSettlementDto>[],
);

Map<String, dynamic> _$DebtDtoToJson(_DebtDto instance) => <String, dynamic>{
  'id': instance.id,
  'owner_id': instance.ownerId,
  'contact_id': instance.contactId,
  'direction': instance.direction,
  'title': instance.title,
  'currency_code': instance.currencyCode,
  'principal_minor': instance.principalMinor,
  'remaining_minor': instance.remainingMinor,
  'issued_at': instance.issuedAt.toIso8601String(),
  'status': instance.status,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
  'due_at': instance.dueAt?.toIso8601String(),
  'origin_transaction_id': instance.originTransactionId,
  'origin_transaction': instance.originTransaction,
  'note': instance.note,
  'debt_settlements': instance.settlements,
};
