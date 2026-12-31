import 'dart:async';

import 'package:app/constants/constants.dart';
import 'package:app/di/injection.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/layout/layout.dart';
import 'package:app/screens/home/bloc/home_bloc.dart';
import 'package:app/screens/home/home_screen.dart';
import 'package:app/screens/home/widgets/home_overview_view.dart';
import 'package:app/screens/home/widgets/home_sidebar.dart';
import 'package:app/screens/ledger/bloc/ledger_bloc.dart';
import 'package:app/screens/reports/bloc/reports_bloc.dart';
import 'package:app/screens/reports/reports_view.dart';
import 'package:app/screens/workspace_settings/bloc/workspace_settings_bloc.dart';
import 'package:app/screens/workspace_settings/workspace_settings_view.dart';
import 'package:app/widgets/widgets.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mockito/mockito.dart';

import '../../support/fake_settings_repository.dart';
import '../../support/mock_setup.dart';

void main() {
  setUpAll(setUpTestMocks);

  const activeSession = Session(userId: 'uid-123', email: 'alice@moneta.app', displayName: 'Alice Nguyen');
  final timestamp = DateTime.utc(2026, 12, 19);
  final sampleLedger = Ledger(
    id: 'ledger-1',
    ownerId: 'uid-123',
    name: 'Cá nhân',
    baseCurrencyCode: 'VND',
    createdAt: timestamp,
    updatedAt: timestamp,
    transactionCount: 12,
  );

  final includedWallet = Wallet(
    id: 'wallet-1',
    ownerId: 'uid-123',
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
  final excludedWallet = Wallet(
    id: 'wallet-2',
    ownerId: 'uid-123',
    name: 'Tiết kiệm cố định',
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

  WorkspaceSettingsBloc createSettingsBloc() {
    final ledgerRepo = MockLedgerRepository();
    final categoryRepo = MockCategoryRepository();
    final walletRepo = MockWalletRepository();
    when(ledgerRepo.getAll()).thenReturn(TaskEither.right([sampleLedger]));
    when(categoryRepo.getByLedgerId(sampleLedger.id)).thenReturn(TaskEither.right(const <Category>[]));
    when(walletRepo.getAll()).thenReturn(TaskEither.right([includedWallet, excludedWallet]));
    return WorkspaceSettingsBloc(ledgerRepo, categoryRepo, walletRepo);
  }

  LedgerBloc createLedgerBloc({List<Wallet>? wallets}) {
    final ledgerRepo = MockLedgerRepository();
    final categoryRepo = MockCategoryRepository();
    final walletRepo = MockWalletRepository();
    final transactionRepo = MockTransactionRepository();
    final contactRepo = MockContactRepository();
    final debtRepo = MockDebtRepository();
    when(ledgerRepo.getAll()).thenReturn(TaskEither.right([sampleLedger]));
    when(categoryRepo.getAll()).thenReturn(TaskEither.right(const <Category>[]));
    when(categoryRepo.getByLedgerId(sampleLedger.id)).thenReturn(TaskEither.right(const <Category>[]));
    when(walletRepo.getAll()).thenReturn(TaskEither.right(wallets ?? [includedWallet, excludedWallet]));
    when(contactRepo.getAll()).thenReturn(TaskEither.right(const <Contact>[]));
    when(
      transactionRepo.getAll(startAt: anyNamed('startAt'), endAt: anyNamed('endAt'), dateBasis: anyNamed('dateBasis')),
    ).thenReturn(TaskEither.right(const <Transaction>[]));
    when(
      transactionRepo.getByLedgerId(
        ledgerId: anyNamed('ledgerId'),
        startAt: anyNamed('startAt'),
        endAt: anyNamed('endAt'),
        dateBasis: anyNamed('dateBasis'),
      ),
    ).thenReturn(TaskEither.right(const <Transaction>[]));
    return LedgerBloc(ledgerRepo, categoryRepo, walletRepo, transactionRepo, contactRepo, debtRepo);
  }

  ReportsBloc createReportsBloc() {
    final walletRepo = MockWalletRepository();
    final transactionRepo = MockTransactionRepository();
    when(walletRepo.getAll()).thenReturn(TaskEither.right([includedWallet, excludedWallet]));
    when(
      transactionRepo.getAll(startAt: anyNamed('startAt'), endAt: anyNamed('endAt'), dateBasis: anyNamed('dateBasis')),
    ).thenReturn(TaskEither.right(const <Transaction>[]));
    return ReportsBloc(walletRepo, transactionRepo);
  }

  for (final locale in ['en', 'vi']) {
    testWidgets('renders sidebar account details, disabled currency selector, and overview total balance in $locale', (
      tester,
    ) async {
      await _setViewport(tester, const Size(1440, 900));
      final repository = MockSessionRepository();
      when(repository.getCurrent()).thenReturn(TaskEither.right(activeSession));
      when(repository.revoke()).thenReturn(TaskEither.right(unit));
      await _registerTestBlocs(
        homeFactory: () => HomeBloc(repository),
        settingsFactory: createSettingsBloc,
        ledgerFactory: createLedgerBloc,
        reportsFactory: createReportsBloc,
      );

      await pumpWithLanguage(
        tester,
        MaterialApp(
          locale: Locale(locale),
          theme: light(),
          darkTheme: dark(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HomeScreen(),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
      expect(find.text(l10n.home_nav_overview), findsNWidgets(2));
      expect(find.descendant(of: find.byType(HomeSidebar), matching: find.text(l10n.home_nav_ledger)), findsOneWidget);
      expect(find.text(l10n.home_nav_reports), findsOneWidget);
      expect(find.text(l10n.home_nav_loans), findsOneWidget);
      expect(find.text(l10n.home_nav_reminders), findsOneWidget);
      expect(find.text(l10n.home_nav_settings), findsOneWidget);
      expect(find.text('Alice Nguyen'), findsOneWidget);
      expect(find.text('alice@moneta.app'), findsOneWidget);
      expect(find.byType(HomeOverviewView), findsOneWidget);
      expect(find.byKey(Key(AppKeys.home.createTransactionButton)), findsOneWidget);

      // Total balance card sums only wallets with includeInTotal == true (2,500,000 ₫, excluding 5,000,000 ₫).
      final totalCard = find.byKey(Key(AppKeys.home.overviewTotalBalanceCard));
      expect(totalCard, findsOneWidget);
      expect(find.descendant(of: totalCard, matching: find.text(l10n.home_overview_totalBalanceTitle)), findsOneWidget);
      expect(find.descendant(of: totalCard, matching: find.text('2.500.000 ₫')), findsOneWidget);
      expect(
        find.descendant(of: totalCard, matching: find.text(l10n.home_overview_includedWalletCount(1))),
        findsOneWidget,
      );
      expect(
        find.descendant(of: totalCard, matching: find.text(l10n.home_overview_excludedWalletCount(1))),
        findsOneWidget,
      );

      // Both wallets appear in the breakdown list, with the excluded wallet clearly marked.
      expect(find.byKey(Key(AppKeys.home.overviewWalletRow(includedWallet.id))), findsOneWidget);
      final excludedRow = find.byKey(Key(AppKeys.home.overviewWalletRow(excludedWallet.id)));
      expect(excludedRow, findsOneWidget);
      expect(
        find.descendant(of: excludedRow, matching: find.text(l10n.settings_wallets_excludedFromTotalBadge)),
        findsOneWidget,
      );

      final currencyButton = tester.widget<OutlinedButton>(find.byKey(Key(AppKeys.home.currencySelector)));
      expect(currencyButton.onPressed, isNull);

      final signOutButton = tester.widget<IconButton>(find.byKey(Key(AppKeys.home.signOutButton)));
      expect(signOutButton.onPressed, isNotNull);
    });
  }

  testWidgets('navigates from overview to settings via manage accounts button and switches sidebar sections', (
    tester,
  ) async {
    await _setViewport(tester, const Size(1440, 900));
    final repository = MockSessionRepository();
    when(repository.getCurrent()).thenReturn(TaskEither.right(activeSession));
    await _registerTestBlocs(
      homeFactory: () => HomeBloc(repository),
      settingsFactory: createSettingsBloc,
      ledgerFactory: createLedgerBloc,
      reportsFactory: createReportsBloc,
    );

    await pumpWithLanguage(
      tester,
      MaterialApp(
        locale: const Locale('vi'),
        theme: light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const HomeScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(HomeOverviewView), findsOneWidget);

    await tester.tap(find.byKey(Key(AppKeys.home.overviewManageWalletsButton)));
    await tester.pumpAndSettle();

    expect(find.byType(WorkspaceSettingsView), findsOneWidget);

    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    await tester.tap(find.text(l10n.home_nav_reports));
    await tester.pumpAndSettle();

    expect(find.byType(WorkspaceSettingsView), findsNothing);
    expect(find.byType(HomeOverviewView), findsNothing);
    expect(find.byType(ReportsView), findsOneWidget);
    expect(find.descendant(of: find.byType(HomeSidebar), matching: find.text(l10n.home_nav_reports)), findsOneWidget);
  });

  testWidgets('disables sign-out icon button and displays progress indicator while signing out', (tester) async {
    await _setViewport(tester, const Size(1440, 900));
    final completer = Completer<Either<SessionFailure, Unit>>();
    final repository = MockSessionRepository();
    when(repository.getCurrent()).thenReturn(TaskEither.right(activeSession));
    when(repository.revoke()).thenReturn(TaskEither(() => completer.future));
    await _registerTestBlocs(
      homeFactory: () => HomeBloc(repository),
      settingsFactory: createSettingsBloc,
      ledgerFactory: createLedgerBloc,
    );

    await pumpWithLanguage(
      tester,
      MaterialApp(
        locale: const Locale('en'),
        theme: light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const HomeScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key(AppKeys.home.signOutButton)));
    await tester.pump();

    final loadingButton = tester.widget<IconButton>(find.byKey(Key(AppKeys.home.signOutButton)));
    expect(loadingButton.onPressed, isNull);
    expect(
      find.descendant(of: find.byKey(Key(AppKeys.home.signOutButton)), matching: find.byType(AppProgressIndicator)),
      findsOneWidget,
    );
    verify(repository.revoke()).called(1);

    completer.complete(right(unit));
    await tester.pumpAndSettle();

    final idleButton = tester.widget<IconButton>(find.byKey(Key(AppKeys.home.signOutButton)));
    expect(idleButton.onPressed, isNotNull);
  });

  for (final locale in ['en', 'vi']) {
    for (final failure in [const SessionDefaultFailure(type: FailureType.network), const SessionDefaultFailure()]) {
      testWidgets('shows one localized error on sign-out failure (${failure.type}) in $locale', (tester) async {
        await _setViewport(tester, const Size(1440, 900));
        final repository = MockSessionRepository();
        when(repository.getCurrent()).thenReturn(TaskEither.right(activeSession));
        when(repository.revoke()).thenReturn(TaskEither.left(failure));
        await _registerTestBlocs(
          homeFactory: () => HomeBloc(repository),
          settingsFactory: createSettingsBloc,
          ledgerFactory: createLedgerBloc,
        );

        await pumpWithLanguage(
          tester,
          MaterialApp(
            locale: Locale(locale),
            theme: light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const HomeScreen(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(Key(AppKeys.home.signOutButton)));
        await tester.pumpAndSettle();

        final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
        final message = failure.type == FailureType.network ? l10n.common_error_network : l10n.home_signOutError;
        expect(find.text(message), findsOneWidget);
        expect(find.byType(SnackBar), findsOneWidget);
      });
    }
  }

  testWidgets('overview reports default to all ledgers and filter independently when selecting a ledger', (
    tester,
  ) async {
    await _setViewport(tester, const Size(1440, 900));
    final now = DateTime.now();
    final ledger2 = Ledger(
      id: 'ledger-2',
      ownerId: 'uid-123',
      name: 'Công việc',
      baseCurrencyCode: 'VND',
      createdAt: timestamp,
      updatedAt: timestamp,
    );
    final catPersonal = Category(
      id: 'cat-personal',
      ledgerId: sampleLedger.id,
      name: 'Ăn uống',
      type: CategoryType.expense,
      sortOrder: 1,
      isSystem: false,
      isArchived: false,
      createdAt: timestamp,
      updatedAt: timestamp,
    );
    final catWork = Category(
      id: 'cat-work',
      ledgerId: ledger2.id,
      name: 'Đi lại',
      type: CategoryType.expense,
      sortOrder: 1,
      isSystem: false,
      isArchived: false,
      createdAt: timestamp,
      updatedAt: timestamp,
    );
    final txPersonal = Transaction(
      id: 'tx-personal',
      ledgerId: sampleLedger.id,
      type: TransactionType.expense,
      transactedAt: now,
      incurredAt: now,
      walletId: includedWallet.id,
      amountMinor: 100000,
      currencyCode: 'VND',
      exchangeRate: 1.0,
      baseAmountMinor: 100000,
      categoryId: catPersonal.id,
      createdBy: 'uid-123',
      createdAt: timestamp,
      updatedAt: timestamp,
    );
    final txWork = Transaction(
      id: 'tx-work',
      ledgerId: ledger2.id,
      type: TransactionType.expense,
      transactedAt: now,
      incurredAt: now,
      walletId: includedWallet.id,
      amountMinor: 250000,
      currencyCode: 'VND',
      exchangeRate: 1.0,
      baseAmountMinor: 250000,
      categoryId: catWork.id,
      createdBy: 'uid-123',
      createdAt: timestamp,
      updatedAt: timestamp,
    );

    final sessionRepo = MockSessionRepository();
    when(sessionRepo.getCurrent()).thenReturn(TaskEither.right(activeSession));
    when(sessionRepo.revoke()).thenReturn(TaskEither.right(unit));

    await _registerTestBlocs(
      homeFactory: () => HomeBloc(sessionRepo),
      settingsFactory: createSettingsBloc,
      ledgerFactory: () {
        final ledgerRepo = MockLedgerRepository();
        final categoryRepo = MockCategoryRepository();
        final walletRepo = MockWalletRepository();
        final transactionRepo = MockTransactionRepository();
        final contactRepo = MockContactRepository();
        final debtRepo = MockDebtRepository();
        when(ledgerRepo.getAll()).thenReturn(TaskEither.right([sampleLedger, ledger2]));
        when(categoryRepo.getAll()).thenReturn(TaskEither.right([catPersonal, catWork]));
        when(walletRepo.getAll()).thenReturn(TaskEither.right([includedWallet]));
        when(contactRepo.getAll()).thenReturn(TaskEither.right(const <Contact>[]));
        when(
          transactionRepo.getAll(
            startAt: anyNamed('startAt'),
            endAt: anyNamed('endAt'),
            dateBasis: anyNamed('dateBasis'),
          ),
        ).thenReturn(TaskEither.right([txPersonal, txWork]));
        return LedgerBloc(ledgerRepo, categoryRepo, walletRepo, transactionRepo, contactRepo, debtRepo);
      },
    );

    await pumpWithLanguage(
      tester,
      MaterialApp(
        locale: const Locale('vi'),
        theme: light(),
        darkTheme: dark(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const HomeScreen(),
      ),
    );
    await tester.pumpAndSettle();

    final expenseCard = find.byKey(Key(AppKeys.home.overviewExpenseChartCard));

    expect(find.byKey(Key(AppKeys.home.overviewExpenseLedgerSelector)), findsOneWidget);
    expect(find.descendant(of: expenseCard, matching: find.text('Ăn uống')), findsOneWidget);
    expect(find.descendant(of: expenseCard, matching: find.text('Đi lại')), findsOneWidget);

    final expenseDropdown = tester.widget<DropdownMenu<String?>>(
      find.descendant(
        of: find.byKey(Key(AppKeys.home.overviewExpenseLedgerSelector)),
        matching: find.byType(DropdownMenu<String?>),
      ),
    );
    expenseDropdown.onSelected?.call(ledger2.id);
    await tester.pumpAndSettle();

    expect(find.descendant(of: expenseCard, matching: find.text('Ăn uống')), findsNothing);
    expect(find.descendant(of: expenseCard, matching: find.text('Đi lại')), findsOneWidget);

    final updatedExpenseDropdown = tester.widget<DropdownMenu<String?>>(
      find.descendant(
        of: find.byKey(Key(AppKeys.home.overviewExpenseLedgerSelector)),
        matching: find.byType(DropdownMenu<String?>),
      ),
    );
    updatedExpenseDropdown.onSelected?.call(null);
    await tester.pumpAndSettle();

    expect(find.descendant(of: expenseCard, matching: find.text('Ăn uống')), findsOneWidget);
    expect(find.descendant(of: expenseCard, matching: find.text('Đi lại')), findsOneWidget);
  });
}

/// Configures the test viewport size and restores it after each test.
Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

/// Registers clean test BLoC factories and tears them down automatically.
Future<void> _registerTestBlocs({
  required HomeBloc Function() homeFactory,
  required WorkspaceSettingsBloc Function() settingsFactory,
  required LedgerBloc Function() ledgerFactory,
  ReportsBloc Function()? reportsFactory,
}) async {
  if (getIt.isRegistered<HomeBloc>()) {
    await getIt.unregister<HomeBloc>();
  }
  if (getIt.isRegistered<WorkspaceSettingsBloc>()) {
    await getIt.unregister<WorkspaceSettingsBloc>();
  }
  if (getIt.isRegistered<LedgerBloc>()) {
    await getIt.unregister<LedgerBloc>();
  }
  if (getIt.isRegistered<ReportsBloc>()) {
    await getIt.unregister<ReportsBloc>();
  }
  getIt
    ..registerFactory<HomeBloc>(homeFactory)
    ..registerFactory<WorkspaceSettingsBloc>(settingsFactory)
    ..registerFactory<LedgerBloc>(ledgerFactory);
  if (reportsFactory != null) {
    getIt.registerFactory<ReportsBloc>(reportsFactory);
  }
  addTearDown(() async {
    if (getIt.isRegistered<HomeBloc>()) {
      await getIt.unregister<HomeBloc>();
    }
    if (getIt.isRegistered<WorkspaceSettingsBloc>()) {
      await getIt.unregister<WorkspaceSettingsBloc>();
    }
    if (getIt.isRegistered<LedgerBloc>()) {
      await getIt.unregister<LedgerBloc>();
    }
    if (getIt.isRegistered<ReportsBloc>()) {
      await getIt.unregister<ReportsBloc>();
    }
  });
}
