import 'package:app/constants/constants.dart';
import 'package:app/di/injection.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/layout/layout.dart';
import 'package:app/screens/loans/bloc/loans_bloc.dart';
import 'package:app/screens/loans/loans_view.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mockito/mockito.dart';

import '../../support/mock_setup.dart';

void main() {
  setUpAll(setUpTestMocks);

  final timestamp = DateTime.utc(2026, 12, 22);
  final contactA = Contact(
    id: 'contact-a',
    ownerId: 'uid-123',
    name: 'Nguyễn Văn A',
    isArchived: false,
    createdAt: timestamp,
    updatedAt: timestamp,
  );
  final ledger = Ledger(
    id: 'ledger-1',
    ownerId: 'uid-123',
    name: 'Sổ cá nhân',
    baseCurrencyCode: 'VND',
    createdAt: timestamp,
    updatedAt: timestamp,
  );
  final cashWallet = Wallet(
    id: 'wallet-1',
    ownerId: 'uid-123',
    name: 'Tiền mặt',
    type: WalletType.cash,
    currencyCode: 'VND',
    openingBalanceMinor: 0,
    currentBalanceMinor: 5000000,
    sortOrder: 1,
    isArchived: false,
    createdAt: timestamp,
    updatedAt: timestamp,
  );
  final otherIncomeCategory = Category(
    id: 'cat-other-income',
    ledgerId: 'ledger-1',
    name: 'Khác',
    type: CategoryType.income,
    sortOrder: 4,
    isSystem: true,
    isArchived: false,
    createdAt: timestamp,
    updatedAt: timestamp,
  );
  final receivableDebt = Debt(
    id: 'debt-1',
    ownerId: 'uid-123',
    contactId: 'contact-a',
    direction: DebtDirection.receivable,
    title: 'Cho vay tiền nhà',
    currencyCode: 'VND',
    principalMinor: 2000000,
    remainingMinor: 2000000,
    issuedAt: timestamp,
    status: DebtStatus.open,
    originTransactionId: 'tx-1',
    createdAt: timestamp,
    updatedAt: timestamp,
  );

  late MockContactRepository contactRepo;
  late MockDebtRepository debtRepo;
  late MockLedgerRepository ledgerRepo;
  late MockWalletRepository walletRepo;
  late MockCategoryRepository categoryRepo;

  setUp(() async {
    contactRepo = MockContactRepository();
    debtRepo = MockDebtRepository();
    ledgerRepo = MockLedgerRepository();
    walletRepo = MockWalletRepository();
    categoryRepo = MockCategoryRepository();

    when(contactRepo.getAll()).thenReturn(TaskEither.right([contactA]));
    when(debtRepo.getAll()).thenReturn(TaskEither.right([receivableDebt]));
    when(ledgerRepo.getAll()).thenReturn(TaskEither.right([ledger]));
    when(walletRepo.getAll()).thenReturn(TaskEither.right([cashWallet]));
    when(categoryRepo.getAll()).thenReturn(TaskEither.right([otherIncomeCategory]));

    if (getIt.isRegistered<LoansBloc>()) {
      await getIt.unregister<LoansBloc>();
    }
    getIt.registerFactory<LoansBloc>(() => LoansBloc(contactRepo, debtRepo, ledgerRepo, walletRepo, categoryRepo));
  });

  Future<void> pumpLoans(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        theme: light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: LoansView()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders summary KPIs, debt row, and toggles to By Contact view mode', (tester) async {
    await pumpLoans(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(LoansView)));

    expect(find.text(l10n.loans_summary_receivable), findsOneWidget);
    expect(find.text(l10n.loans_summary_payable), findsOneWidget);
    expect(find.text('Cho vay tiền nhà'), findsOneWidget);

    await tester.tap(find.byKey(Key(AppKeys.loans.viewModeByContact)));
    await tester.pumpAndSettle();

    final contactCard = find.byKey(Key(AppKeys.loans.contactGroupCard(contactA.id)));
    expect(contactCard, findsOneWidget);
    expect(find.descendant(of: contactCard, matching: find.text('Nguyễn Văn A')), findsOneWidget);
  });

  testWidgets('records a partial repayment with optional interest from the settlement dialog', (tester) async {
    final updatedDebt = receivableDebt.copyWith(remainingMinor: 1000000, status: DebtStatus.partial);
    when(
      debtRepo.recordSettlement(
        debtId: receivableDebt.id,
        principalMinor: 1000000,
        interestMinor: 50000,
        settledAt: anyNamed('settledAt'),
        note: null,
        recordTransaction: true,
        ledgerId: ledger.id,
        walletId: cashWallet.id,
        interestCategoryId: otherIncomeCategory.id,
        basePrincipalMinor: 1000000,
        baseInterestMinor: 50000,
      ),
    ).thenReturn(TaskEither.right(updatedDebt));

    await pumpLoans(tester);

    await tester.tap(find.byKey(Key(AppKeys.loans.settleDebtButton(receivableDebt.id))));
    await tester.pumpAndSettle();

    final recordSwitch = find.byKey(Key(AppKeys.loans.settlementRecordWalletSwitch));
    expect(tester.widget<SwitchListTile>(recordSwitch).value, isTrue);

    await tester.enterText(find.byKey(Key(AppKeys.loans.settlementPrincipalField)), '1000000');
    await tester.enterText(find.byKey(Key(AppKeys.loans.settlementInterestField)), '50000');
    await tester.tap(find.byKey(Key(AppKeys.loans.settlementSubmitButton)));
    await tester.pumpAndSettle();

    verify(
      debtRepo.recordSettlement(
        debtId: receivableDebt.id,
        principalMinor: 1000000,
        interestMinor: 50000,
        settledAt: anyNamed('settledAt'),
        note: null,
        recordTransaction: true,
        ledgerId: ledger.id,
        walletId: cashWallet.id,
        interestCategoryId: otherIncomeCategory.id,
        basePrincipalMinor: 1000000,
        baseInterestMinor: 50000,
      ),
    ).called(1);
    expect(find.text('1.000.000 ₫'), findsWidgets);
  });

  testWidgets('shows localized snackbar via BlocErrorListener when loading fails with network error', (tester) async {
    when(contactRepo.getAll()).thenReturn(TaskEither.left(const ContactDefaultFailure(type: FailureType.network)));

    await pumpLoans(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(LoansView)));

    expect(find.text(l10n.common_error_network), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('defaults payable settlement interest category to Trả nợ over Khác', (tester) async {
    final payableDebt = Debt(
      id: 'debt-payable',
      ownerId: 'uid-123',
      contactId: 'contact-a',
      direction: DebtDirection.payable,
      title: 'Vay mua xe',
      currencyCode: 'VND',
      principalMinor: 2000000,
      remainingMinor: 2000000,
      issuedAt: timestamp,
      status: DebtStatus.open,
      originTransactionId: 'tx-2',
      createdAt: timestamp,
      updatedAt: timestamp,
    );
    final otherExpenseCategory = Category(
      id: 'cat-other-expense',
      ledgerId: ledger.id,
      name: 'Khác',
      type: CategoryType.expense,
      sortOrder: 10,
      isSystem: true,
      isArchived: false,
      createdAt: timestamp,
      updatedAt: timestamp,
    );
    final repayExpenseCategory = Category(
      id: 'cat-repay-expense',
      ledgerId: ledger.id,
      name: 'Trả nợ',
      type: CategoryType.expense,
      sortOrder: 11,
      isSystem: false,
      isArchived: false,
      createdAt: timestamp,
      updatedAt: timestamp,
    );
    final updatedDebt = payableDebt.copyWith(remainingMinor: 1000000, status: DebtStatus.partial);

    when(debtRepo.getAll()).thenReturn(TaskEither.right([payableDebt]));
    when(categoryRepo.getAll()).thenReturn(TaskEither.right([otherExpenseCategory, repayExpenseCategory]));
    when(
      debtRepo.recordSettlement(
        debtId: payableDebt.id,
        principalMinor: 1000000,
        interestMinor: 50000,
        settledAt: anyNamed('settledAt'),
        note: null,
        recordTransaction: true,
        ledgerId: ledger.id,
        walletId: cashWallet.id,
        interestCategoryId: repayExpenseCategory.id,
        basePrincipalMinor: 1000000,
        baseInterestMinor: 50000,
      ),
    ).thenReturn(TaskEither.right(updatedDebt));

    await pumpLoans(tester);

    await tester.tap(find.byKey(Key(AppKeys.loans.settleDebtButton(payableDebt.id))));
    await tester.pumpAndSettle();

    expect(tester.widget<SwitchListTile>(find.byKey(Key(AppKeys.loans.settlementRecordWalletSwitch))).value, isTrue);

    await tester.enterText(find.byKey(Key(AppKeys.loans.settlementPrincipalField)), '1000000');
    await tester.enterText(find.byKey(Key(AppKeys.loans.settlementInterestField)), '50000');
    await tester.pumpAndSettle();

    final categoryDropdown = find.byKey(Key(AppKeys.loans.settlementInterestCategoryField));
    expect(find.descendant(of: categoryDropdown, matching: find.text('Trả nợ')), findsWidgets);

    await tester.tap(find.byKey(Key(AppKeys.loans.settlementSubmitButton)));
    await tester.pumpAndSettle();

    verify(
      debtRepo.recordSettlement(
        debtId: payableDebt.id,
        principalMinor: 1000000,
        interestMinor: 50000,
        settledAt: anyNamed('settledAt'),
        note: null,
        recordTransaction: true,
        ledgerId: ledger.id,
        walletId: cashWallet.id,
        interestCategoryId: repayExpenseCategory.id,
        basePrincipalMinor: 1000000,
        baseInterestMinor: 50000,
      ),
    ).called(1);
  });

  testWidgets('uses debt origin ledger, wallet, and recordTransaction flag as settlement defaults', (tester) async {
    final secondLedger = Ledger(
      id: 'ledger-2',
      ownerId: 'uid-123',
      name: 'Sổ kinh doanh',
      baseCurrencyCode: 'VND',
      createdAt: timestamp,
      updatedAt: timestamp,
    );
    final bankWallet = Wallet(
      id: 'wallet-2',
      ownerId: 'uid-123',
      name: 'Ngân hàng',
      type: WalletType.bank,
      currencyCode: 'VND',
      openingBalanceMinor: 0,
      currentBalanceMinor: 10000000,
      sortOrder: 2,
      isArchived: false,
      createdAt: timestamp,
      updatedAt: timestamp,
    );
    final secondLedgerRepayCategory = Category(
      id: 'cat-l2-repay',
      ledgerId: secondLedger.id,
      name: 'Trả nợ',
      type: CategoryType.expense,
      sortOrder: 11,
      isSystem: false,
      isArchived: false,
      createdAt: timestamp,
      updatedAt: timestamp,
    );
    final businessDebt = Debt(
      id: 'debt-biz',
      ownerId: 'uid-123',
      contactId: 'contact-a',
      direction: DebtDirection.payable,
      title: 'Vay nhập hàng',
      currencyCode: 'VND',
      principalMinor: 3000000,
      remainingMinor: 3000000,
      issuedAt: timestamp,
      status: DebtStatus.open,
      originTransactionId: 'tx-biz',
      originLedgerId: secondLedger.id,
      originWalletId: bankWallet.id,
      createdAt: timestamp,
      updatedAt: timestamp,
    );
    final legacyDebt = Debt(
      id: 'debt-legacy',
      ownerId: 'uid-123',
      contactId: 'contact-a',
      direction: DebtDirection.receivable,
      title: 'Nợ cũ',
      currencyCode: 'VND',
      principalMinor: 1000000,
      remainingMinor: 1000000,
      issuedAt: timestamp,
      status: DebtStatus.open,
      originTransactionId: null,
      createdAt: timestamp,
      updatedAt: timestamp,
    );
    final updatedBusinessDebt = businessDebt.copyWith(remainingMinor: 2000000, status: DebtStatus.partial);

    when(ledgerRepo.getAll()).thenReturn(TaskEither.right([ledger, secondLedger]));
    when(walletRepo.getAll()).thenReturn(TaskEither.right([cashWallet, bankWallet]));
    when(categoryRepo.getAll()).thenReturn(TaskEither.right([otherIncomeCategory, secondLedgerRepayCategory]));
    when(debtRepo.getAll()).thenReturn(TaskEither.right([businessDebt, legacyDebt]));
    when(
      debtRepo.recordSettlement(
        debtId: businessDebt.id,
        principalMinor: 1000000,
        interestMinor: 20000,
        settledAt: anyNamed('settledAt'),
        note: null,
        recordTransaction: true,
        ledgerId: secondLedger.id,
        walletId: bankWallet.id,
        interestCategoryId: secondLedgerRepayCategory.id,
        basePrincipalMinor: 1000000,
        baseInterestMinor: 20000,
      ),
    ).thenReturn(TaskEither.right(updatedBusinessDebt));

    await pumpLoans(tester);

    // Legacy debt defaults recordTransaction switch to false.
    await tester.tap(find.byKey(Key(AppKeys.loans.settleDebtButton(legacyDebt.id))));
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(find.byKey(Key(AppKeys.loans.settlementRecordWalletSwitch))).value, isFalse);
    await tester.tap(find.byKey(Key(AppKeys.loans.settlementCancelButton)));
    await tester.pumpAndSettle();

    // Origin-tracked debt defaults to origin ledger, origin wallet, and interest category from that ledger.
    await tester.tap(find.byKey(Key(AppKeys.loans.settleDebtButton(businessDebt.id))));
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(find.byKey(Key(AppKeys.loans.settlementRecordWalletSwitch))).value, isTrue);

    await tester.enterText(find.byKey(Key(AppKeys.loans.settlementPrincipalField)), '1000000');
    await tester.enterText(find.byKey(Key(AppKeys.loans.settlementInterestField)), '20000');
    await tester.tap(find.byKey(Key(AppKeys.loans.settlementSubmitButton)));
    await tester.pumpAndSettle();

    verify(
      debtRepo.recordSettlement(
        debtId: businessDebt.id,
        principalMinor: 1000000,
        interestMinor: 20000,
        settledAt: anyNamed('settledAt'),
        note: null,
        recordTransaction: true,
        ledgerId: secondLedger.id,
        walletId: bankWallet.id,
        interestCategoryId: secondLedgerRepayCategory.id,
        basePrincipalMinor: 1000000,
        baseInterestMinor: 20000,
      ),
    ).called(1);
  });

  testWidgets('displays total interest paid on debt cards with interest settlements', (tester) async {
    final debtWithInterest = Debt(
      id: 'debt-with-interest',
      ownerId: 'uid-123',
      contactId: 'contact-a',
      direction: DebtDirection.payable,
      title: 'Vay có lãi',
      currencyCode: 'VND',
      principalMinor: 2000000,
      remainingMinor: 1000000,
      issuedAt: timestamp,
      status: DebtStatus.partial,
      originTransactionId: 'tx-orig',
      settlements: [
        DebtSettlement(
          id: 'settle-1',
          debtId: 'debt-with-interest',
          principalMinor: 500000,
          interestMinor: 30000,
          settledAt: timestamp,
          createdAt: timestamp,
        ),
        DebtSettlement(
          id: 'settle-2',
          debtId: 'debt-with-interest',
          principalMinor: 500000,
          interestMinor: 25000,
          settledAt: timestamp,
          createdAt: timestamp,
        ),
      ],
      createdAt: timestamp,
      updatedAt: timestamp,
    );
    when(debtRepo.getAll()).thenReturn(TaskEither.right([debtWithInterest]));

    await pumpLoans(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(LoansView)));

    expect(find.text(l10n.loans_totalInterestPaid('55.000 ₫')), findsOneWidget);
  });
}
