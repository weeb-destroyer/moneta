import 'package:data/src/debt/debt_repository.dart';
import 'package:data/src/debt/remote_client/debt_api_client.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Minimal [DebtApiClient] fake returning configured DTOs or throwing an exception.
class _FakeDebtApiClient extends DebtApiClient {
  /// Optional error thrown by the next call.
  final Exception? errorToThrow;

  /// DTO returned by [getById] or [update].
  final DebtDto? dtoToReturn;

  /// DTO list returned by [getAll].
  final List<DebtDto> dtos;

  /// Creates a fake debt API client.
  _FakeDebtApiClient({this.errorToThrow, this.dtoToReturn, this.dtos = const []})
    : super(SupabaseClient('https://example.supabase.co', 'anon-key'));

  @override
  Future<List<DebtDto>> getAll() async {
    final error = errorToThrow;
    if (error != null) throw error;
    return dtos;
  }

  @override
  Future<DebtDto> getById(String id) async {
    final error = errorToThrow;
    if (error != null) throw error;
    return dtoToReturn!;
  }

  @override
  Future<String> create({
    required String contactId,
    required DebtDirection direction,
    required String title,
    required String currencyCode,
    required int principalMinor,
    required DateTime issuedAt,
    DateTime? dueAt,
    String? note,
    bool recordTransaction = false,
    String? ledgerId,
    String? walletId,
    double exchangeRate = 1.0,
    int? baseAmountMinor,
  }) async {
    final error = errorToThrow;
    if (error != null) throw error;
    return dtoToReturn!.id;
  }

  @override
  Future<DebtDto> update({required String id, required String title, DateTime? dueAt, String? note}) async {
    final error = errorToThrow;
    if (error != null) throw error;
    return dtoToReturn!;
  }

  @override
  Future<String> recordSettlement({
    required String debtId,
    required int principalMinor,
    int interestMinor = 0,
    required DateTime settledAt,
    String? note,
    bool recordTransaction = false,
    String? ledgerId,
    String? walletId,
    String? interestCategoryId,
    double exchangeRate = 1.0,
    int? basePrincipalMinor,
    int? baseInterestMinor,
  }) async {
    final error = errorToThrow;
    if (error != null) throw error;
    return 'settlement-1';
  }

  @override
  Future<void> deleteSettlement(String settlementId) async {
    final error = errorToThrow;
    if (error != null) throw error;
  }

  @override
  Future<void> delete(String id) async {
    final error = errorToThrow;
    if (error != null) throw error;
  }
}

void main() {
  final timestamp = DateTime.utc(2026, 12, 22);
  final older = DateTime.utc(2026, 12, 10);
  final sampleDto = DebtDto(
    id: 'debt-1',
    ownerId: 'uid-123',
    contactId: 'contact-1',
    direction: 'receivable',
    title: 'Cho vay tiền nhà',
    currencyCode: 'VND',
    principalMinor: 5000000,
    remainingMinor: 3000000,
    issuedAt: older,
    status: 'partial',
    createdAt: older,
    updatedAt: timestamp,
    settlements: [
      DebtSettlementDto(
        id: 'set-old',
        debtId: 'debt-1',
        principalMinor: 1000000,
        interestMinor: 0,
        settledAt: older,
        createdAt: older,
      ),
      DebtSettlementDto(
        id: 'set-new',
        debtId: 'debt-1',
        principalMinor: 1000000,
        interestMinor: 50000,
        settledAt: timestamp,
        createdAt: timestamp,
      ),
    ],
  );

  test('DebtDto.toDomain sorts nested settlements newest first', () {
    final domain = sampleDto.toDomain();

    expect(domain.direction, DebtDirection.receivable);
    expect(domain.status, DebtStatus.partial);
    expect(domain.settlements.map((s) => s.id).toList(), ['set-new', 'set-old']);
    expect(domain.settlements.first.interestMinor, 50000);
  });

  test('maps database and network exceptions to typed DebtFailures', () {
    final repo = DebtRepositoryImpl(_FakeDebtApiClient());

    expect(
      repo.provideDefaultFailure(const DatabaseException('22023 | Settlement amount exceeds remaining debt balance.')),
      isA<DebtExceedsRemainingFailure>(),
    );
    expect(
      repo.provideDefaultFailure(const DatabaseException('22023 | Debt principal_minor must be positive.')),
      isA<DebtInvalidAmountFailure>(),
    );
    expect(
      repo.provideDefaultFailure(
        const DatabaseException('22023 | Settlement wallet currency (USD) must match debt currency (VND).'),
      ),
      isA<DebtInvalidReferenceFailure>(),
    );
    final networkFailure = repo.provideDefaultFailure(const NetworkException('No connection'));
    expect(networkFailure, isA<DebtDefaultFailure>());
    expect(networkFailure.type, FailureType.network);
  });

  test('create, recordSettlement, deleteSettlement, and delete complete cleanly', () async {
    final repo = DebtRepositoryImpl(_FakeDebtApiClient(dtos: [sampleDto], dtoToReturn: sampleDto));

    final created = await repo
        .create(
          contactId: 'contact-1',
          direction: DebtDirection.receivable,
          title: 'Cho vay tiền nhà',
          currencyCode: 'VND',
          principalMinor: 5000000,
          issuedAt: older,
        )
        .run();
    final settled = await repo
        .recordSettlement(debtId: 'debt-1', principalMinor: 1000000, interestMinor: 50000, settledAt: timestamp)
        .run();
    final deletedSettlement = await repo.deleteSettlement('set-new').run();
    final deletedDebt = await repo.delete('debt-1').run();

    expect(created.isRight(), isTrue);
    expect(settled.isRight(), isTrue);
    expect(deletedSettlement.isRight(), isTrue);
    expect(deletedDebt.isRight(), isTrue);

    final failingRepo = DebtRepositoryImpl(
      _FakeDebtApiClient(
        errorToThrow: const DatabaseException('22023 | Settlement amount exceeds remaining debt balance.'),
      ),
    );
    final failResult = await failingRepo
        .recordSettlement(debtId: 'debt-1', principalMinor: 9999999, settledAt: timestamp)
        .run();
    expect(failResult.fold((f) => f, (_) => null), isA<DebtExceedsRemainingFailure>());
  });
}
