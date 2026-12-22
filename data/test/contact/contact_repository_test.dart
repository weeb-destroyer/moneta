import 'package:data/src/contact/contact_repository.dart';
import 'package:data/src/contact/remote_client/contact_api_client.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Minimal [ContactApiClient] fake returning configured DTOs or throwing an exception.
class _FakeContactApiClient extends ContactApiClient {
  /// Optional error thrown by the next call.
  final Exception? errorToThrow;

  /// DTO list returned by [getAll].
  final List<ContactDto> dtos;

  /// Single DTO returned by [create] and [update].
  final ContactDto? dtoToReturn;

  /// Creates a fake contact API client.
  _FakeContactApiClient({this.errorToThrow, this.dtos = const [], this.dtoToReturn})
    : super(SupabaseClient('https://example.supabase.co', 'anon-key'));

  @override
  Future<List<ContactDto>> getAll() async {
    final error = errorToThrow;
    if (error != null) throw error;
    return dtos;
  }

  @override
  Future<ContactDto> create({required String name, String? phone, String? note}) async {
    final error = errorToThrow;
    if (error != null) throw error;
    return dtoToReturn!;
  }

  @override
  Future<ContactDto> update({required String id, required String name, String? phone, String? note}) async {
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
  final timestamp = DateTime.utc(2026, 12, 22);
  final sampleDto = ContactDto(
    id: 'contact-1',
    ownerId: 'uid-123',
    name: 'Nguyễn Văn A',
    phone: '0901234567',
    isArchived: false,
    createdAt: timestamp,
    updatedAt: timestamp,
  );

  test('getAll and create map ContactDto to domain Contact', () async {
    final repo = ContactRepositoryImpl(_FakeContactApiClient(dtos: [sampleDto], dtoToReturn: sampleDto));
    final listResult = await repo.getAll().run();
    final createdResult = await repo.create(name: 'Nguyễn Văn A', phone: '0901234567').run();

    expect(listResult.fold((_) => <Contact>[], (value) => value).single.name, 'Nguyễn Văn A');
    expect(createdResult.fold((_) => null, (value) => value)?.id, 'contact-1');
  });

  test('maps debts_contact_id_fkey error to ContactInUseFailure', () async {
    final repo = ContactRepositoryImpl(
      _FakeContactApiClient(
        errorToThrow: const DatabaseException(
          '23503 | update or delete on table "contacts" violates foreign key constraint "debts_contact_id_fkey"',
        ),
      ),
    );
    final result = await repo.delete('contact-1').run();
    final failure = result.fold((f) => f, (_) => null);

    expect(failure, isA<ContactInUseFailure>());
    expect(failure?.code, ContactInUseFailure.failureCode);
    expect(failure?.type, FailureType.custom);
  });

  test('maps NetworkException to ContactDefaultFailure with FailureType.network', () {
    final repo = ContactRepositoryImpl(_FakeContactApiClient());
    final failure = repo.provideDefaultFailure(const NetworkException('Offline'));

    expect(failure, isA<ContactDefaultFailure>());
    expect(failure.type, FailureType.network);
  });
}
