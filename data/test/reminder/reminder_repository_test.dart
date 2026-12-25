import 'package:data/src/reminder/reminder_repository.dart';
import 'package:data/src/reminder/remote_client/reminder_api_client.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Minimal [ReminderApiClient] fake returning configured DTOs or throwing an exception.
class _FakeReminderApiClient extends ReminderApiClient {
  /// Optional error thrown by the next call.
  final Exception? errorToThrow;

  /// DTO list returned by [getAll].
  final List<ReminderDto> dtos;

  /// Single DTO returned by [create], [update], and [setStatus].
  final ReminderDto? dtoToReturn;

  /// Creates a fake reminder API client.
  _FakeReminderApiClient({this.errorToThrow, this.dtos = const [], this.dtoToReturn})
    : super(SupabaseClient('https://example.supabase.co', 'anon-key'));

  @override
  Future<List<ReminderDto>> getAll() async {
    final error = errorToThrow;
    if (error != null) throw error;
    return dtos;
  }

  @override
  Future<ReminderDto> create({
    required String title,
    required DateTime remindAt,
    String? transactionId,
    String? note,
  }) async {
    final error = errorToThrow;
    if (error != null) throw error;
    return dtoToReturn!;
  }

  @override
  Future<ReminderDto> update({
    required String id,
    required String title,
    required DateTime remindAt,
    ReminderStatus? status,
    String? note,
  }) async {
    final error = errorToThrow;
    if (error != null) throw error;
    return dtoToReturn!;
  }

  @override
  Future<ReminderDto> setStatus({required String id, required ReminderStatus status}) async {
    final error = errorToThrow;
    if (error != null) throw error;
    return dtoToReturn!;
  }

  @override
  Future<void> delete(String id) async {
    final error = errorToThrow;
    if (error != null) throw error;
  }
}

void main() {
  final timestamp = DateTime.utc(2026, 12, 25);
  final remindAt = DateTime.utc(2027, 1, 25);
  final sampleDto = ReminderDto(
    id: 'rem-1',
    ownerId: 'uid-123',
    transactionId: 'tx-1',
    title: 'Netflix subscription renewal',
    remindAt: remindAt,
    status: 'pending',
    note: 'Cancel if unused',
    createdAt: timestamp,
    updatedAt: timestamp,
    transaction: const ReminderTransactionSummaryDto(
      amountMinor: 260000,
      currencyCode: 'VND',
      ledgerId: 'ledger-1',
      categoryId: 'cat-1',
    ),
  );

  test('getAll and create map ReminderDto and embedded transaction summary to domain Reminder', () async {
    final repo = ReminderRepositoryImpl(_FakeReminderApiClient(dtos: [sampleDto], dtoToReturn: sampleDto));

    final listResult = await repo.getAll().run();
    final items = listResult.fold((_) => <Reminder>[], (value) => value);
    expect(items, hasLength(1));
    expect(items.single.title, 'Netflix subscription renewal');
    expect(items.single.status, ReminderStatus.pending);
    expect(items.single.transactionAmountMinor, 260000);
    expect(items.single.transactionCurrencyCode, 'VND');

    final createdResult = await repo.create(title: 'Netflix subscription renewal', remindAt: remindAt).run();
    expect(createdResult.fold((_) => null, (value) => value)?.id, 'rem-1');
  });

  test('maps non-expense transaction error to ReminderInvalidTransactionFailure', () async {
    final repo = ReminderRepositoryImpl(
      _FakeReminderApiClient(
        errorToThrow: const DatabaseException('22023 | Only expense transactions can have a reminder.'),
      ),
    );

    final result = await repo.create(title: 'Invalid', remindAt: remindAt, transactionId: 'tx-income').run();
    final failure = result.fold((f) => f, (_) => null);

    expect(failure, isA<ReminderInvalidTransactionFailure>());
    expect(failure?.code, ReminderInvalidTransactionFailure.failureCode);
    expect(failure?.type, FailureType.custom);
  });

  test('maps NetworkException to ReminderDefaultFailure with FailureType.network', () {
    final repo = ReminderRepositoryImpl(_FakeReminderApiClient());
    final failure = repo.provideDefaultFailure(const NetworkException('Offline'));

    expect(failure, isA<ReminderDefaultFailure>());
    expect(failure.type, FailureType.network);
  });
}
