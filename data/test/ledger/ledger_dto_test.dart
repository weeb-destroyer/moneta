import 'package:data/src/category/remote_client/category_api_client.dart';
import 'package:data/src/ledger/remote_client/ledger_api_client.dart';
import 'package:data/src/wallet/remote_client/wallet_api_client.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LedgerDto', () {
    test('decodes Supabase row with embedded transaction count and maps to domain', () {
      final dto = LedgerDto.fromJson({
        'id': 'ledger-1',
        'owner_id': 'uid-123',
        'name': 'Cá nhân',
        'base_currency_code': 'VND',
        'created_at': '2026-12-19T00:00:00Z',
        'updated_at': '2026-12-19T01:00:00Z',
        'transactions': [
          {'count': 32},
        ],
        'categories': [
          {'count': 15},
        ],
      });

      final domain = dto.toDomain();
      expect(domain.id, 'ledger-1');
      expect(domain.ownerId, 'uid-123');
      expect(domain.name, 'Cá nhân');
      expect(domain.baseCurrencyCode, 'VND');
      expect(domain.transactionCount, 32);
      expect(domain.categoryCount, 15);
    });
  });

  group('CategoryDto', () {
    test('decodes Supabase row and maps category type and embedded count', () {
      final dto = CategoryDto.fromJson({
        'id': 'cat-1',
        'ledger_id': 'ledger-1',
        'parent_id': null,
        'name': 'Lương thưởng',
        'type': 'income',
        'icon': 'briefcase',
        'color': '#047857',
        'sort_order': 1,
        'is_system': true,
        'is_archived': false,
        'created_at': '2026-12-19T00:00:00Z',
        'updated_at': '2026-12-19T01:00:00Z',
        'transactions': [
          {'count': 6},
        ],
      });

      final domain = dto.toDomain();
      expect(domain.id, 'cat-1');
      expect(domain.type, CategoryType.income);
      expect(domain.isSystem, isTrue);
      expect(domain.transactionCount, 6);
    });
  });

  group('WalletDto', () {
    test('decodes Supabase row and maps wallet type and minor balances', () {
      final dto = WalletDto.fromJson({
        'id': 'wallet-1',
        'ledger_id': 'ledger-1',
        'name': 'Tiền mặt',
        'type': 'cash',
        'currency_code': 'VND',
        'opening_balance_minor': 0,
        'current_balance_minor': 1500000,
        'icon': 'banknote',
        'color': null,
        'sort_order': 1,
        'is_archived': false,
        'created_at': '2026-12-19T00:00:00Z',
        'updated_at': '2026-12-19T01:00:00Z',
      });

      final domain = dto.toDomain();
      expect(domain.id, 'wallet-1');
      expect(domain.type, WalletType.cash);
      expect(domain.openingBalanceMinor, 0);
      expect(domain.currentBalanceMinor, 1500000);
    });
  });
}
