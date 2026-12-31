import 'package:app/constants/constants.dart';
import 'package:app/di/injection.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/layout/layout.dart';
import 'package:app/screens/ledger/models/models.dart';
import 'package:app/screens/reports/bloc/reports_bloc.dart';
import 'package:app/screens/reports/reports_view.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mockito/mockito.dart';

import '../../support/mock_setup.dart';

void main() {
  setUpAll(setUpTestMocks);

  final timestamp = DateTime.utc(2026, 12, 1);
  final currentMonth = LedgerMonth.current();

  final cashWallet = Wallet(
    id: 'wallet-cash',
    ownerId: 'uid-1',
    name: 'Tiền mặt',
    type: WalletType.cash,
    currencyCode: 'VND',
    openingBalanceMinor: 2000000,
    currentBalanceMinor: 2500000,
    sortOrder: 1,
    isArchived: false,
    includeInTotal: true,
    createdAt: timestamp,
    updatedAt: timestamp,
  );

  final savingsWallet = Wallet(
    id: 'wallet-savings',
    ownerId: 'uid-1',
    name: 'Tiết kiệm',
    type: WalletType.savings,
    currencyCode: 'VND',
    openingBalanceMinor: 5000000,
    currentBalanceMinor: 5000000,
    sortOrder: 2,
    isArchived: false,
    includeInTotal: false,
    createdAt: timestamp,
    updatedAt: timestamp,
  );

  final currentMonthIncome = Transaction(
    id: 'tx-income',
    ledgerId: 'ledger-1',
    type: TransactionType.income,
    transactedAt: currentMonth.startAt.add(const Duration(days: 1)),
    incurredAt: currentMonth.startAt.add(const Duration(days: 1)),
    walletId: cashWallet.id,
    amountMinor: 500000,
    currencyCode: 'VND',
    exchangeRate: 1.0,
    baseAmountMinor: 500000,
    createdBy: 'uid-1',
    createdAt: timestamp,
    updatedAt: timestamp,
  );

  Future<void> registerReportsBloc(ReportsBloc Function() factory) async {
    if (getIt.isRegistered<ReportsBloc>()) {
      await getIt.unregister<ReportsBloc>();
    }
    getIt.registerFactory<ReportsBloc>(factory);
    addTearDown(() async {
      if (getIt.isRegistered<ReportsBloc>()) {
        await getIt.unregister<ReportsBloc>();
      }
    });
  }

  for (final locale in ['en', 'vi']) {
    testWidgets('renders total assets, per-wallet opening/closing balances, and toggles wallet inclusion in $locale', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final walletRepo = MockWalletRepository();
      final txRepo = MockTransactionRepository();
      when(walletRepo.getAll()).thenReturn(TaskEither.right([cashWallet, savingsWallet]));
      when(
        txRepo.getAll(startAt: anyNamed('startAt'), endAt: anyNamed('endAt'), dateBasis: anyNamed('dateBasis')),
      ).thenReturn(TaskEither.right([currentMonthIncome]));

      await registerReportsBloc(() => ReportsBloc(walletRepo, txRepo));

      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(locale),
          theme: light(),
          darkTheme: dark(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: ReportsView()),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(tester.element(find.byType(ReportsView)));
      final totalCard = find.byKey(Key(AppKeys.reports.totalAssetsCard));

      // Default: cashWallet included (opening 2.000.000, closing 2.500.000), savingsWallet excluded.
      expect(find.descendant(of: totalCard, matching: find.text(l10n.reports_totalAssetsTitle)), findsOneWidget);
      expect(find.descendant(of: totalCard, matching: find.text('2.500.000 ₫')), findsNWidgets(2));
      expect(find.descendant(of: totalCard, matching: find.text('2.000.000 ₫')), findsOneWidget);
      expect(find.descendant(of: totalCard, matching: find.text('+500.000 ₫')), findsOneWidget);
      expect(find.descendant(of: totalCard, matching: find.text(l10n.reports_includedWalletCount(1))), findsOneWidget);
      expect(find.descendant(of: totalCard, matching: find.text(l10n.reports_excludedWalletCount(1))), findsOneWidget);
      expect(find.byKey(Key(AppKeys.reports.resetWalletSelectionButton)), findsNothing);

      // Both wallets appear with their opening and closing balances.
      final cashRow = find.byKey(Key(AppKeys.reports.walletRow(cashWallet.id)));
      expect(find.descendant(of: cashRow, matching: find.text('2.000.000 ₫')), findsOneWidget);
      expect(find.descendant(of: cashRow, matching: find.text('2.500.000 ₫')), findsOneWidget);

      // Toggle savingsWallet ON for this report -> Total assets becomes 7.500.000 ₫ (opening 7.000.000 ₫).
      await tester.tap(find.byKey(Key(AppKeys.reports.walletIncludeSwitch(savingsWallet.id))));
      await tester.pumpAndSettle();

      expect(find.descendant(of: totalCard, matching: find.text('7.500.000 ₫')), findsNWidgets(2));
      expect(find.descendant(of: totalCard, matching: find.text('7.000.000 ₫')), findsOneWidget);
      expect(find.descendant(of: totalCard, matching: find.text(l10n.reports_includedWalletCount(2))), findsOneWidget);
      expect(find.byKey(Key(AppKeys.reports.resetWalletSelectionButton)), findsOneWidget);

      // Reset defaults restores 2.500.000 ₫ and hides the reset button.
      await tester.tap(find.byKey(Key(AppKeys.reports.resetWalletSelectionButton)));
      await tester.pumpAndSettle();

      expect(find.descendant(of: totalCard, matching: find.text('2.500.000 ₫')), findsNWidgets(2));
      expect(find.byKey(Key(AppKeys.reports.resetWalletSelectionButton)), findsNothing);
    });
  }

  for (final locale in ['en', 'vi']) {
    for (final failure in [const WalletDefaultFailure(type: FailureType.network), const WalletDefaultFailure()]) {
      testWidgets('shows one localized error via BlocErrorListener (${failure.type}) in $locale', (tester) async {
        final walletRepo = MockWalletRepository();
        final txRepo = MockTransactionRepository();
        when(walletRepo.getAll()).thenReturn(TaskEither.left(failure));
        when(
          txRepo.getAll(startAt: anyNamed('startAt'), endAt: anyNamed('endAt'), dateBasis: anyNamed('dateBasis')),
        ).thenReturn(TaskEither.right(const <Transaction>[]));

        await registerReportsBloc(() => ReportsBloc(walletRepo, txRepo));

        await tester.pumpWidget(
          MaterialApp(
            locale: Locale(locale),
            theme: light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: ReportsView()),
          ),
        );
        await tester.pumpAndSettle();

        final l10n = AppLocalizations.of(tester.element(find.byType(ReportsView)));
        final expectedMessage = failure.type == FailureType.network
            ? l10n.common_error_network
            : l10n.reports_loadError;
        expect(find.byType(SnackBar), findsOneWidget);
        expect(find.descendant(of: find.byType(SnackBar), matching: find.text(expectedMessage)), findsOneWidget);
      });
    }
  }
}
