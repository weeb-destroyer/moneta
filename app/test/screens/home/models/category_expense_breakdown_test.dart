import 'package:app/screens/home/models/models.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final timestamp = DateTime.utc(2026, 12, 20, 9);

  Category makeCategory({required String id, required String name, String? parentId, String? color}) {
    return Category(
      id: id,
      ledgerId: 'ledger-1',
      name: name,
      type: CategoryType.expense,
      parentId: parentId,
      color: color,
      sortOrder: 0,
      isSystem: false,
      isArchived: false,
      createdAt: timestamp,
      updatedAt: timestamp,
    );
  }

  Transaction makeTx({
    required String id,
    required TransactionType type,
    required int baseAmountMinor,
    String? categoryId,
  }) {
    return Transaction(
      id: id,
      ledgerId: 'ledger-1',
      type: type,
      transactedAt: timestamp,
      incurredAt: timestamp,
      walletId: 'wallet-1',
      amountMinor: baseAmountMinor,
      currencyCode: 'VND',
      exchangeRate: 1.0,
      baseAmountMinor: baseAmountMinor,
      categoryId: categoryId,
      createdBy: 'uid-1',
      createdAt: timestamp,
      updatedAt: timestamp,
    );
  }

  group('CategoryExpenseBreakdown.fromTransactions', () {
    test('rolls child and grandchild subcategories up into root parent category', () {
      final categories = [
        makeCategory(id: 'food', name: 'Ăn uống', color: '#FF6B6B'),
        makeCategory(id: 'food-coffee', name: 'Cà phê', parentId: 'food'),
        makeCategory(id: 'food-latte', name: 'Latte', parentId: 'food-coffee'),
        makeCategory(id: 'transport', name: 'Di chuyển', color: '#4ECDC4'),
      ];
      final transactions = [
        makeTx(id: '1', type: TransactionType.expense, baseAmountMinor: 100000, categoryId: 'food'),
        makeTx(id: '2', type: TransactionType.expense, baseAmountMinor: 50000, categoryId: 'food-coffee'),
        makeTx(id: '3', type: TransactionType.expense, baseAmountMinor: 50000, categoryId: 'food-latte'),
        makeTx(id: '4', type: TransactionType.expense, baseAmountMinor: 200000, categoryId: 'transport'),
      ];

      final breakdown = CategoryExpenseBreakdown.fromTransactions(
        transactions: transactions,
        categories: categories,
        uncategorizedLabel: 'Chưa phân loại',
      );

      expect(breakdown.totalMinor, 400000);
      expect(breakdown.slices, hasLength(2));
      expect(breakdown.slices[0].amountMinor, 200000);
      expect(breakdown.slices[0].percentage, closeTo(50.0, 0.001));
      expect(breakdown.slices[1].amountMinor, 200000);
      expect(breakdown.slices[1].percentage, closeTo(50.0, 0.001));
      expect(breakdown.slices.map((s) => s.categoryId).toSet(), {'food', 'transport'});
    });

    test('ignores income and transfer transactions and groups missing categories as uncategorized', () {
      final categories = [makeCategory(id: 'food', name: 'Ăn uống')];
      final transactions = [
        makeTx(id: '1', type: TransactionType.income, baseAmountMinor: 5000000, categoryId: 'food'),
        makeTx(id: '2', type: TransactionType.transfer, baseAmountMinor: 1000000),
        makeTx(id: '3', type: TransactionType.expense, baseAmountMinor: 300000, categoryId: 'food'),
        makeTx(id: '4', type: TransactionType.expense, baseAmountMinor: 100000, categoryId: 'missing'),
      ];

      final breakdown = CategoryExpenseBreakdown.fromTransactions(
        transactions: transactions,
        categories: categories,
        uncategorizedLabel: 'Chưa phân loại',
      );

      expect(breakdown.totalMinor, 400000);
      expect(breakdown.slices, hasLength(2));
      expect(breakdown.slices[0].categoryId, 'food');
      expect(breakdown.slices[0].percentage, closeTo(75.0, 0.001));
      expect(breakdown.slices[1].categoryName, 'Chưa phân loại');
      expect(breakdown.slices[1].percentage, closeTo(25.0, 0.001));
    });

    test('returns empty breakdown when there are no expense transactions', () {
      final breakdown = CategoryExpenseBreakdown.fromTransactions(
        transactions: [makeTx(id: '1', type: TransactionType.income, baseAmountMinor: 100000)],
        categories: const [],
        uncategorizedLabel: 'Chưa phân loại',
      );

      expect(breakdown.totalMinor, 0);
      expect(breakdown.slices, isEmpty);
    });

    test('handles circular parent references safely without infinite loop', () {
      final categories = [
        makeCategory(id: 'a', name: 'A', parentId: 'b'),
        makeCategory(id: 'b', name: 'B', parentId: 'a'),
      ];
      final breakdown = CategoryExpenseBreakdown.fromTransactions(
        transactions: [makeTx(id: '1', type: TransactionType.expense, baseAmountMinor: 100000, categoryId: 'a')],
        categories: categories,
        uncategorizedLabel: 'Chưa phân loại',
      );

      expect(breakdown.totalMinor, 100000);
      expect(breakdown.slices, hasLength(1));
      expect(breakdown.slices.first.percentage, closeTo(100.0, 0.001));
    });
  });
}
