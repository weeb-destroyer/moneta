import 'package:app/constants/constants.dart';
import 'package:app/di/injection.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/layout/layout.dart';
import 'package:app/screens/home/bloc/home_bloc.dart';
import 'package:app/screens/home/home_screen.dart';
import 'package:app/screens/home/widgets/home_sidebar.dart';
import 'package:app/screens/ledger/bloc/ledger_bloc.dart';
import 'package:app/screens/ledger/models/models.dart';
import 'package:app/screens/workspace_settings/bloc/workspace_settings_bloc.dart';
import 'package:app/widgets/widgets.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:intl/intl.dart';
import 'package:mockito/mockito.dart';

import '../../support/fake_settings_repository.dart';
import '../../support/mock_setup.dart';

void main() {
  setUpAll(setUpTestMocks);

  const activeSession = Session(userId: 'uid-1', email: 'alice@moneta.app', displayName: 'Alice Nguyen');
  final now = DateTime.now();
  final currentMonth = LedgerMonth.current(now);
  final prevMonth = currentMonth.previous;

  final ledger = Ledger(
    id: 'ledger-1',
    ownerId: 'uid-1',
    name: 'Sổ cá nhân',
    baseCurrencyCode: 'VND',
    createdAt: now,
    updatedAt: now,
  );
  final ledger2 = Ledger(
    id: 'ledger-2',
    ownerId: 'uid-1',
    name: 'Công việc',
    baseCurrencyCode: 'VND',
    createdAt: now,
    updatedAt: now,
  );
  final walletCash = Wallet(
    id: 'wallet-1',
    ownerId: 'uid-1',
    name: 'Tiền mặt',
    type: WalletType.cash,
    currencyCode: 'VND',
    openingBalanceMinor: 2000000,
    currentBalanceMinor: 1850000,
    sortOrder: 1,
    isArchived: false,
    createdAt: now,
    updatedAt: now,
  );
  final categoryFood = Category(
    id: 'cat-1',
    ledgerId: 'ledger-1',
    name: 'Ăn uống',
    type: CategoryType.expense,
    sortOrder: 1,
    isSystem: true,
    isArchived: false,
    createdAt: now,
    updatedAt: now,
  );
  final currentMonthTx = Transaction(
    id: 'tx-1',
    ledgerId: 'ledger-1',
    type: TransactionType.expense,
    transactedAt: DateTime(now.year, now.month, now.day, 10),
    incurredAt: DateTime(now.year, now.month, now.day, 10),
    walletId: 'wallet-1',
    amountMinor: 150000,
    currencyCode: 'VND',
    exchangeRate: 1.0,
    baseAmountMinor: 150000,
    categoryId: 'cat-1',
    note: 'Ăn trưa văn phòng',
    createdBy: 'uid-1',
    createdAt: now,
    updatedAt: now,
  );

  late MockSessionRepository sessionRepo;
  late MockLedgerRepository ledgerRepo;
  late MockCategoryRepository categoryRepo;
  late MockWalletRepository walletRepo;
  late MockTransactionRepository transactionRepo;
  late MockContactRepository contactRepo;

  final contactAn = Contact(
    id: 'contact-1',
    ownerId: 'uid-1',
    name: 'An',
    isArchived: false,
    createdAt: now,
    updatedAt: now,
  );
  final contactBinh = Contact(
    id: 'contact-2',
    ownerId: 'uid-1',
    name: 'Bình',
    isArchived: false,
    createdAt: now,
    updatedAt: now,
  );

  setUp(() {
    sessionRepo = MockSessionRepository();
    ledgerRepo = MockLedgerRepository();
    categoryRepo = MockCategoryRepository();
    walletRepo = MockWalletRepository();
    transactionRepo = MockTransactionRepository();
    contactRepo = MockContactRepository();

    when(sessionRepo.getCurrent()).thenReturn(TaskEither.right(activeSession));
    when(ledgerRepo.getAll()).thenReturn(TaskEither.right([ledger, ledger2]));
    when(categoryRepo.getAll()).thenReturn(TaskEither.right([categoryFood]));
    when(categoryRepo.getByLedgerId(ledger.id)).thenReturn(TaskEither.right([categoryFood]));
    when(walletRepo.getAll()).thenReturn(TaskEither.right([walletCash]));
    when(contactRepo.getAll()).thenReturn(TaskEither.right([contactAn, contactBinh]));
    when(
      transactionRepo.getAll(
        startAt: currentMonth.startAt,
        endAt: currentMonth.endAt,
        dateBasis: anyNamed('dateBasis'),
      ),
    ).thenReturn(TaskEither.right([currentMonthTx]));
    when(
      transactionRepo.getAll(startAt: prevMonth.startAt, endAt: prevMonth.endAt, dateBasis: anyNamed('dateBasis')),
    ).thenReturn(TaskEither.right(const <Transaction>[]));
    when(
      transactionRepo.getByLedgerId(
        ledgerId: ledger.id,
        startAt: currentMonth.startAt,
        endAt: currentMonth.endAt,
        dateBasis: anyNamed('dateBasis'),
      ),
    ).thenReturn(TaskEither.right([currentMonthTx]));
    when(
      transactionRepo.getByLedgerId(
        ledgerId: ledger.id,
        startAt: prevMonth.startAt,
        endAt: prevMonth.endAt,
        dateBasis: anyNamed('dateBasis'),
      ),
    ).thenReturn(TaskEither.right(const <Transaction>[]));
  });

  Future<void> registerTestBlocs() async {
    for (final unregister in [
      () => getIt.isRegistered<HomeBloc>() ? getIt.unregister<HomeBloc>() : Future<void>.value(),
      () => getIt.isRegistered<WorkspaceSettingsBloc>()
          ? getIt.unregister<WorkspaceSettingsBloc>()
          : Future<void>.value(),
      () => getIt.isRegistered<LedgerBloc>() ? getIt.unregister<LedgerBloc>() : Future<void>.value(),
    ]) {
      await unregister();
    }
    getIt
      ..registerFactory<HomeBloc>(() => HomeBloc(sessionRepo))
      ..registerFactory<WorkspaceSettingsBloc>(() => WorkspaceSettingsBloc(ledgerRepo, categoryRepo, walletRepo))
      ..registerFactory<LedgerBloc>(
        () => LedgerBloc(ledgerRepo, categoryRepo, walletRepo, transactionRepo, contactRepo, MockDebtRepository()),
      );
    addTearDown(() async {
      if (getIt.isRegistered<HomeBloc>()) await getIt.unregister<HomeBloc>();
      if (getIt.isRegistered<WorkspaceSettingsBloc>()) await getIt.unregister<WorkspaceSettingsBloc>();
      if (getIt.isRegistered<LedgerBloc>()) await getIt.unregister<LedgerBloc>();
    });
  }

  Future<void> pumpHome(WidgetTester tester, {Locale locale = const Locale('vi')}) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await registerTestBlocs();

    await pumpWithLanguage(
      tester,
      MaterialApp(
        locale: locale,
        theme: light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const HomeScreen(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('displays current-month transactions on ledger screen and switches months', (tester) async {
    await pumpHome(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));

    await tester.tap(find.descendant(of: find.byType(HomeSidebar), matching: find.text(l10n.home_nav_ledger)));
    await tester.pumpAndSettle();

    final currentMonthLabel = DateFormat(l10n.settings_monthYear).format(currentMonth.startAt);
    expect(find.text(currentMonthLabel), findsOneWidget);
    expect(find.byKey(Key(AppKeys.ledger.transactionRow(currentMonthTx.id))), findsOneWidget);
    expect(find.text('Ăn uống'), findsOneWidget);
    expect(find.text('Ăn trưa văn phòng'), findsOneWidget);

    await tester.tap(find.byKey(Key(AppKeys.ledger.previousMonthButton)));
    await tester.pumpAndSettle();

    final prevMonthLabel = DateFormat(l10n.settings_monthYear).format(prevMonth.startAt);
    expect(find.text(prevMonthLabel), findsOneWidget);
    expect(find.text(l10n.ledger_empty_title), findsOneWidget);
  });

  testWidgets('selects a year and month directly from the month picker dialog', (tester) async {
    final targetMonth = LedgerMonth(year: currentMonth.year - 1, month: DateTime.march);
    when(
      transactionRepo.getAll(
        startAt: targetMonth.startAt,
        endAt: targetMonth.endAt,
        dateBasis: TransactionDateBasis.incurredAt,
      ),
    ).thenReturn(TaskEither.right(const <Transaction>[]));

    await pumpHome(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));

    await tester.tap(find.descendant(of: find.byType(HomeSidebar), matching: find.text(l10n.home_nav_ledger)));
    await tester.pumpAndSettle();

    // Open month picker dialog.
    await tester.tap(find.byKey(Key(AppKeys.ledger.monthPickerButton)));
    await tester.pumpAndSettle();

    expect(find.text(l10n.common_selectMonth), findsOneWidget);
    expect(find.text('${currentMonth.year}'), findsOneWidget);

    // Navigate to previous year and select March.
    await tester.tap(find.byKey(Key(AppKeys.ledger.monthPickerPreviousYearButton)));
    await tester.pumpAndSettle();
    expect(find.text('${targetMonth.year}'), findsOneWidget);

    await tester.tap(find.byKey(Key(AppKeys.ledger.monthPickerOption(DateTime.march))));
    await tester.pumpAndSettle();

    final targetMonthLabel = DateFormat(l10n.settings_monthYear).format(targetMonth.startAt);
    expect(find.text(targetMonthLabel), findsOneWidget);
    expect(find.text(l10n.ledger_empty_title), findsOneWidget);
    verify(
      transactionRepo.getAll(
        startAt: targetMonth.startAt,
        endAt: targetMonth.endAt,
        dateBasis: TransactionDateBasis.incurredAt,
      ),
    ).called(1);

    // Reopen month picker and jump back to the current month.
    await tester.tap(find.byKey(Key(AppKeys.ledger.monthPickerButton)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(AppKeys.ledger.monthPickerCurrentMonthButton)));
    await tester.pumpAndSettle();

    final currentMonthLabel = DateFormat(l10n.settings_monthYear).format(currentMonth.startAt);
    expect(find.text(currentMonthLabel), findsOneWidget);
    expect(find.byKey(Key(AppKeys.ledger.transactionRow(currentMonthTx.id))), findsOneWidget);
  });

  testWidgets('canceling the month picker keeps the active month unchanged', (tester) async {
    await pumpHome(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));

    await tester.tap(find.descendant(of: find.byType(HomeSidebar), matching: find.text(l10n.home_nav_ledger)));
    await tester.pumpAndSettle();

    clearInteractions(transactionRepo);
    await tester.tap(find.byKey(Key(AppKeys.ledger.monthPickerButton)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(AppKeys.ledger.monthPickerCancelButton)));
    await tester.pumpAndSettle();

    final currentMonthLabel = DateFormat(l10n.settings_monthYear).format(currentMonth.startAt);
    expect(find.text(currentMonthLabel), findsOneWidget);
    verifyNever(
      transactionRepo.getAll(startAt: anyNamed('startAt'), endAt: anyNamed('endAt'), dateBasis: anyNamed('dateBasis')),
    );
  });

  testWidgets('defaults to all ledgers and allows switching to a single ledger and back', (tester) async {
    final workTx = Transaction(
      id: 'tx-work',
      ledgerId: ledger2.id,
      type: TransactionType.expense,
      transactedAt: DateTime(now.year, now.month, now.day, 15),
      incurredAt: DateTime(now.year, now.month, now.day, 15),
      walletId: walletCash.id,
      amountMinor: 200000,
      currencyCode: 'VND',
      exchangeRate: 1.0,
      baseAmountMinor: 200000,
      categoryId: categoryFood.id,
      description: 'Tiếp khách hàng',
      createdBy: 'uid-1',
      createdAt: now,
      updatedAt: now,
    );
    when(
      transactionRepo.getAll(
        startAt: currentMonth.startAt,
        endAt: currentMonth.endAt,
        dateBasis: TransactionDateBasis.incurredAt,
      ),
    ).thenReturn(TaskEither.right([workTx, currentMonthTx]));

    await pumpHome(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));

    await tester.tap(find.descendant(of: find.byType(HomeSidebar), matching: find.text(l10n.home_nav_ledger)));
    await tester.pumpAndSettle();

    expect(find.byKey(Key(AppKeys.ledger.transactionRow(workTx.id))), findsOneWidget);
    expect(find.byKey(Key(AppKeys.ledger.transactionRow(currentMonthTx.id))), findsOneWidget);
    expect(find.text('Tiếp khách hàng'), findsOneWidget);

    // Switch to a single ledger.
    await tester.tap(find.byKey(Key(AppKeys.ledger.ledgerSelector)));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, ledger.name).last);
    await tester.pumpAndSettle();

    expect(find.byKey(Key(AppKeys.ledger.transactionRow(workTx.id))), findsNothing);
    expect(find.byKey(Key(AppKeys.ledger.transactionRow(currentMonthTx.id))), findsOneWidget);

    // Switch back to all ledgers.
    await tester.tap(find.byKey(Key(AppKeys.ledger.ledgerSelector)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.ledger_allLedgers).last);
    await tester.pumpAndSettle();

    expect(find.byKey(Key(AppKeys.ledger.transactionRow(workTx.id))), findsOneWidget);
    expect(find.byKey(Key(AppKeys.ledger.transactionRow(currentMonthTx.id))), findsOneWidget);
    verify(
      transactionRepo.getAll(
        startAt: currentMonth.startAt,
        endAt: currentMonth.endAt,
        dateBasis: TransactionDateBasis.incurredAt,
      ),
    ).called(3);
  });

  testWidgets('creates a transaction from the appbar button and keeps all-ledgers mode active', (tester) async {
    final createdTx = Transaction(
      id: 'tx-new',
      ledgerId: ledger.id,
      type: TransactionType.expense,
      transactedAt: DateTime(now.year, now.month, now.day, 14),
      incurredAt: DateTime(now.year, now.month, now.day, 14),
      walletId: walletCash.id,
      amountMinor: 75000,
      currencyCode: 'VND',
      exchangeRate: 1.0,
      baseAmountMinor: 75000,
      categoryId: categoryFood.id,
      description: 'Mua cà phê văn phòng',
      note: 'Cà phê chiều',
      createdBy: 'uid-1',
      createdAt: now,
      updatedAt: now,
    );

    var created = false;
    when(
      transactionRepo.getAll(
        startAt: currentMonth.startAt,
        endAt: currentMonth.endAt,
        dateBasis: TransactionDateBasis.incurredAt,
      ),
    ).thenAnswer((_) => TaskEither.right(created ? [createdTx, currentMonthTx] : [currentMonthTx]));

    when(
      transactionRepo.create(
        ledgerId: ledger.id,
        type: TransactionType.expense,
        transactedAt: anyNamed('transactedAt'),
        incurredAt: anyNamed('incurredAt'),
        walletId: walletCash.id,
        amountMinor: 75000,
        currencyCode: 'VND',
        exchangeRate: 1.0,
        baseAmountMinor: 75000,
        categoryId: categoryFood.id,
        destinationWalletId: null,
        destinationAmountMinor: null,
        destinationCurrencyCode: null,
        description: 'Mua cà phê văn phòng',
        note: 'Cà phê chiều',
      ),
    ).thenAnswer((_) {
      created = true;
      return TaskEither.right(createdTx);
    });

    await pumpHome(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));

    await tester.tap(find.descendant(of: find.byType(HomeSidebar), matching: find.text(l10n.home_nav_ledger)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key(AppKeys.home.createTransactionButton)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(Key(AppKeys.ledger.formAmountField)), '75000');
    await tester.enterText(find.byKey(Key(AppKeys.ledger.formDescriptionField)), 'Mua cà phê văn phòng');
    await tester.enterText(find.byKey(Key(AppKeys.ledger.formNoteField)), 'Cà phê chiều');
    await tester.tap(find.byKey(Key(AppKeys.ledger.formSubmitButton)));
    await tester.pumpAndSettle();

    expect(find.byKey(Key(AppKeys.ledger.transactionRow(createdTx.id))), findsOneWidget);
    expect(find.text('Mua cà phê văn phòng'), findsOneWidget);
    expect(find.text('Cà phê chiều'), findsOneWidget);
  });

  testWidgets('shows localized network error via BlocErrorListener when creating a transaction fails', (tester) async {
    when(
      transactionRepo.create(
        ledgerId: anyNamed('ledgerId'),
        type: anyNamed('type'),
        transactedAt: anyNamed('transactedAt'),
        incurredAt: anyNamed('incurredAt'),
        walletId: anyNamed('walletId'),
        amountMinor: anyNamed('amountMinor'),
        currencyCode: anyNamed('currencyCode'),
        exchangeRate: anyNamed('exchangeRate'),
        baseAmountMinor: anyNamed('baseAmountMinor'),
        categoryId: anyNamed('categoryId'),
        destinationWalletId: anyNamed('destinationWalletId'),
        destinationAmountMinor: anyNamed('destinationAmountMinor'),
        destinationCurrencyCode: anyNamed('destinationCurrencyCode'),
        description: anyNamed('description'),
        note: anyNamed('note'),
      ),
    ).thenReturn(TaskEither.left(const TransactionDefaultFailure(type: FailureType.network)));

    await pumpHome(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));

    await tester.tap(find.descendant(of: find.byType(HomeSidebar), matching: find.text(l10n.home_nav_ledger)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key(AppKeys.home.createTransactionButton)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(Key(AppKeys.ledger.formAmountField)), '50000');
    await tester.tap(find.byKey(Key(AppKeys.ledger.formSubmitButton)));
    await tester.pumpAndSettle();

    expect(find.text(l10n.common_error_network), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('edits an existing transaction from its row action and refreshes the ledger list', (tester) async {
    final updatedTx = currentMonthTx.copyWith(
      amountMinor: 250000,
      baseAmountMinor: 250000,
      description: 'Ăn trưa đối tác',
      note: 'Có hóa đơn VAT',
    );

    var updated = false;
    when(
      transactionRepo.getAll(
        startAt: currentMonth.startAt,
        endAt: currentMonth.endAt,
        dateBasis: TransactionDateBasis.incurredAt,
      ),
    ).thenAnswer((_) => TaskEither.right(updated ? [updatedTx] : [currentMonthTx]));

    when(
      transactionRepo.update(
        id: currentMonthTx.id,
        type: TransactionType.expense,
        transactedAt: anyNamed('transactedAt'),
        incurredAt: anyNamed('incurredAt'),
        walletId: walletCash.id,
        amountMinor: 250000,
        currencyCode: 'VND',
        exchangeRate: 1.0,
        baseAmountMinor: 250000,
        categoryId: categoryFood.id,
        destinationWalletId: null,
        destinationAmountMinor: null,
        destinationCurrencyCode: null,
        description: 'Ăn trưa đối tác',
        note: 'Có hóa đơn VAT',
      ),
    ).thenAnswer((_) {
      updated = true;
      return TaskEither.right(updatedTx);
    });

    await pumpHome(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));

    await tester.tap(find.descendant(of: find.byType(HomeSidebar), matching: find.text(l10n.home_nav_ledger)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key(AppKeys.ledger.transactionActionsButton(currentMonthTx.id))));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(AppKeys.ledger.editTransactionButton(currentMonthTx.id))));
    await tester.pumpAndSettle();

    expect(find.text(l10n.ledger_editTitle), findsOneWidget);
    expect(find.text(l10n.ledger_form_ledgerLockedHint), findsOneWidget);

    await tester.enterText(find.byKey(Key(AppKeys.ledger.formAmountField)), '250000');
    await tester.enterText(find.byKey(Key(AppKeys.ledger.formDescriptionField)), 'Ăn trưa đối tác');
    await tester.enterText(find.byKey(Key(AppKeys.ledger.formNoteField)), 'Có hóa đơn VAT');
    await tester.tap(find.byKey(Key(AppKeys.ledger.formSubmitButton)));
    await tester.pumpAndSettle();

    expect(find.text('Ăn trưa đối tác'), findsOneWidget);
    expect(find.text('Có hóa đơn VAT'), findsOneWidget);
  });

  testWidgets('deletes an existing transaction after confirming in the delete dialog', (tester) async {
    var deleted = false;
    when(
      transactionRepo.getAll(
        startAt: currentMonth.startAt,
        endAt: currentMonth.endAt,
        dateBasis: TransactionDateBasis.incurredAt,
      ),
    ).thenAnswer((_) => TaskEither.right(deleted ? const <Transaction>[] : [currentMonthTx]));
    when(transactionRepo.delete(currentMonthTx.id)).thenAnswer((_) {
      deleted = true;
      return TaskEither.right(unit);
    });

    await pumpHome(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));

    await tester.tap(find.descendant(of: find.byType(HomeSidebar), matching: find.text(l10n.home_nav_ledger)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key(AppKeys.ledger.transactionActionsButton(currentMonthTx.id))));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(AppKeys.ledger.deleteTransactionButton(currentMonthTx.id))));
    await tester.pumpAndSettle();

    expect(find.text(l10n.ledger_deleteTitle), findsOneWidget);
    await tester.tap(find.byKey(Key(AppKeys.ledger.deleteConfirmButton)));
    await tester.pumpAndSettle();

    expect(find.byKey(Key(AppKeys.ledger.transactionRow(currentMonthTx.id))), findsNothing);
    expect(find.text(l10n.ledger_empty_title), findsOneWidget);
    verify(transactionRepo.delete(currentMonthTx.id)).called(1);
  });

  testWidgets('shows localized delete error via BlocErrorListener when deleting a transaction fails', (tester) async {
    when(
      transactionRepo.delete(currentMonthTx.id),
    ).thenReturn(TaskEither.left(const TransactionDefaultFailure(type: FailureType.unknown)));

    await pumpHome(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));

    await tester.tap(find.descendant(of: find.byType(HomeSidebar), matching: find.text(l10n.home_nav_ledger)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key(AppKeys.ledger.transactionActionsButton(currentMonthTx.id))));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(AppKeys.ledger.deleteTransactionButton(currentMonthTx.id))));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key(AppKeys.ledger.deleteConfirmButton)));
    await tester.pumpAndSettle();

    expect(find.text(l10n.ledger_deleteError), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('renders debt cash-flow transactions with locked edit and delete actions', (tester) async {
    final debtTx = currentMonthTx.copyWith(
      id: 'tx-lend-1',
      type: TransactionType.lend,
      categoryId: null,
      description: 'Cho vay tiền nhà',
    );
    when(
      transactionRepo.getAll(
        startAt: currentMonth.startAt,
        endAt: currentMonth.endAt,
        dateBasis: TransactionDateBasis.incurredAt,
      ),
    ).thenReturn(TaskEither.right([debtTx]));

    await pumpHome(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));

    await tester.tap(find.descendant(of: find.byType(HomeSidebar), matching: find.text(l10n.home_nav_ledger)));
    await tester.pumpAndSettle();

    expect(find.text('Cho vay tiền nhà'), findsOneWidget);
    final actionsButton = tester.widget<PopupMenuButton<dynamic>>(
      find.byKey(Key(AppKeys.ledger.transactionActionsButton(debtTx.id))),
    );
    expect(actionsButton.enabled, isFalse);
    expect(actionsButton.tooltip, l10n.ledger_debtTransactionLockedTooltip);
  });

  testWidgets('groups transactions by day and renders wallet in a separate column', (tester) async {
    final walletBank = Wallet(
      id: 'wallet-2',
      ownerId: 'uid-1',
      name: 'Vietcombank',
      type: WalletType.bank,
      currencyCode: 'VND',
      openingBalanceMinor: 5000000,
      currentBalanceMinor: 5000000,
      sortOrder: 2,
      isArchived: false,
      createdAt: now,
      updatedAt: now,
    );
    final day1 = DateTime(now.year, now.month, 2);
    final day2 = DateTime(now.year, now.month, 1);

    final txDay1Expense = currentMonthTx.copyWith(
      id: 'tx-day1-a',
      transactedAt: DateTime(day1.year, day1.month, day1.day, 18),
      incurredAt: DateTime(day1.year, day1.month, day1.day, 18),
      description: 'Bữa tối',
    );
    final txDay1Transfer = Transaction(
      id: 'tx-day1-b',
      ledgerId: ledger.id,
      type: TransactionType.transfer,
      transactedAt: DateTime(day1.year, day1.month, day1.day, 9),
      incurredAt: DateTime(day1.year, day1.month, day1.day, 9),
      walletId: walletCash.id,
      destinationWalletId: walletBank.id,
      amountMinor: 500000,
      currencyCode: 'VND',
      exchangeRate: 1.0,
      baseAmountMinor: 500000,
      destinationAmountMinor: 500000,
      destinationCurrencyCode: 'VND',
      createdBy: 'uid-1',
      createdAt: now,
      updatedAt: now,
    );
    final txDay2Expense = currentMonthTx.copyWith(
      id: 'tx-day2-a',
      walletId: walletBank.id,
      transactedAt: DateTime(day2.year, day2.month, day2.day, 12),
      incurredAt: DateTime(day2.year, day2.month, day2.day, 12),
      description: 'Cà phê sáng',
    );
    final txDay2Income = Transaction(
      id: 'tx-day2-b',
      ledgerId: ledger.id,
      type: TransactionType.income,
      transactedAt: DateTime(day2.year, day2.month, day2.day, 8),
      incurredAt: DateTime(day2.year, day2.month, day2.day, 8),
      walletId: walletBank.id,
      amountMinor: 25000000,
      currencyCode: 'VND',
      exchangeRate: 1.0,
      baseAmountMinor: 25000000,
      categoryId: categoryFood.id,
      description: 'Lương tháng',
      createdBy: 'uid-1',
      createdAt: now,
      updatedAt: now,
    );

    when(walletRepo.getAll()).thenReturn(TaskEither.right([walletCash, walletBank]));
    when(
      transactionRepo.getAll(
        startAt: currentMonth.startAt,
        endAt: currentMonth.endAt,
        dateBasis: TransactionDateBasis.incurredAt,
      ),
    ).thenReturn(TaskEither.right([txDay2Expense, txDay2Income, txDay1Transfer, txDay1Expense]));

    await pumpHome(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));

    await tester.tap(find.descendant(of: find.byType(HomeSidebar), matching: find.text(l10n.home_nav_ledger)));
    await tester.pumpAndSettle();

    final day1HeaderFinder = find.byKey(Key(AppKeys.ledger.dayGroupHeader(day1)));
    final day2HeaderFinder = find.byKey(Key(AppKeys.ledger.dayGroupHeader(day2)));
    expect(day1HeaderFinder, findsOneWidget);
    expect(day2HeaderFinder, findsOneWidget);

    // Newer day group appears above older day group.
    expect(tester.getTopLeft(day1HeaderFinder).dy, lessThan(tester.getTopLeft(day2HeaderFinder).dy));
    expect(
      find.descendant(of: day1HeaderFinder, matching: find.text(l10n.settings_transactionCount(2))),
      findsOneWidget,
    );
    expect(
      find.descendant(of: day2HeaderFinder, matching: find.text(l10n.settings_transactionCount(2))),
      findsOneWidget,
    );

    // Wallet is rendered inside its dedicated column for expense, income, and transfer rows, aligned vertically.
    final expenseWalletFinder = find.byKey(Key(AppKeys.ledger.transactionWalletColumn(txDay1Expense.id)));
    final transferWalletFinder = find.byKey(Key(AppKeys.ledger.transactionWalletColumn(txDay1Transfer.id)));
    final bankWalletFinder = find.byKey(Key(AppKeys.ledger.transactionWalletColumn(txDay2Expense.id)));
    final incomeWalletFinder = find.byKey(Key(AppKeys.ledger.transactionWalletColumn(txDay2Income.id)));
    expect(find.descendant(of: expenseWalletFinder, matching: find.text(walletCash.name)), findsOneWidget);
    expect(
      find.descendant(
        of: transferWalletFinder,
        matching: find.text(l10n.ledger_transfer_route(walletCash.name, walletBank.name)),
      ),
      findsOneWidget,
    );
    expect(find.descendant(of: bankWalletFinder, matching: find.text(walletBank.name)), findsOneWidget);
    expect(find.descendant(of: incomeWalletFinder, matching: find.text(walletBank.name)), findsOneWidget);
    expect(tester.getTopLeft(expenseWalletFinder).dx, equals(tester.getTopLeft(incomeWalletFinder).dx));
    expect(tester.getTopLeft(transferWalletFinder).dx, equals(tester.getTopLeft(bankWalletFinder).dx));
  });

  testWidgets('switches transaction list between transaction date and incurred date', (tester) async {
    final transactedDay = DateTime(now.year, now.month, 10);
    final incurredDay = DateTime(now.year, now.month, 4);
    final splitDateTx = currentMonthTx.copyWith(
      id: 'tx-split-date',
      transactedAt: DateTime(transactedDay.year, transactedDay.month, transactedDay.day, 14),
      incurredAt: DateTime(incurredDay.year, incurredDay.month, incurredDay.day, 19),
      description: 'Tiệc nhóm thanh toán sau',
    );

    when(
      transactionRepo.getAll(
        startAt: currentMonth.startAt,
        endAt: currentMonth.endAt,
        dateBasis: TransactionDateBasis.transactedAt,
      ),
    ).thenReturn(TaskEither.right([splitDateTx]));
    when(
      transactionRepo.getAll(
        startAt: currentMonth.startAt,
        endAt: currentMonth.endAt,
        dateBasis: TransactionDateBasis.incurredAt,
      ),
    ).thenReturn(TaskEither.right([splitDateTx]));

    await pumpHome(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));

    await tester.tap(find.descendant(of: find.byType(HomeSidebar), matching: find.text(l10n.home_nav_ledger)));
    await tester.pumpAndSettle();

    // Default view groups by incurredAt.
    expect(find.byKey(Key(AppKeys.ledger.dayGroupHeader(incurredDay))), findsOneWidget);
    expect(find.byKey(Key(AppKeys.ledger.dayGroupHeader(transactedDay))), findsNothing);

    // Switch to transactedAt view.
    final toggleFinder = find.byKey(Key(AppKeys.ledger.dateBasisToggle));
    await tester.tap(find.descendant(of: toggleFinder, matching: find.text(l10n.ledger_dateBasis_transacted)));
    await tester.pumpAndSettle();

    expect(find.byKey(Key(AppKeys.ledger.dayGroupHeader(transactedDay))), findsOneWidget);
    expect(find.byKey(Key(AppKeys.ledger.dayGroupHeader(incurredDay))), findsNothing);
    verify(
      transactionRepo.getAll(
        startAt: currentMonth.startAt,
        endAt: currentMonth.endAt,
        dateBasis: TransactionDateBasis.transactedAt,
      ),
    ).called(1);
  });

  testWidgets('creates a split-bill expense using equal split auto-fill', (tester) async {
    final splitAnchor = currentMonthTx.copyWith(
      id: 'tx-split-new',
      amountMinor: 100000,
      baseAmountMinor: 100000,
      description: 'Lẩu cuối tuần',
      groupId: 'grp-1',
    );
    when(
      transactionRepo.createSplitExpense(
        ledgerId: ledger.id,
        transactedAt: anyNamed('transactedAt'),
        incurredAt: anyNamed('incurredAt'),
        walletId: walletCash.id,
        categoryId: categoryFood.id,
        myAmountMinor: 100000,
        currencyCode: 'VND',
        exchangeRate: 1.0,
        baseMyAmountMinor: 100000,
        title: 'Lẩu cuối tuần',
        splits: anyNamed('splits'),
        description: 'Lẩu cuối tuần',
        note: null,
      ),
    ).thenReturn(TaskEither.right(splitAnchor));

    await pumpHome(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));

    await tester.tap(find.descendant(of: find.byType(HomeSidebar), matching: find.text(l10n.home_nav_ledger)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key(AppKeys.home.createTransactionButton)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(Key(AppKeys.ledger.formAmountField)), '300000');
    await tester.enterText(find.byKey(Key(AppKeys.ledger.formDescriptionField)), 'Lẩu cuối tuần');

    // Toggle split bill on and add a second participant.
    final splitToggle = find.byKey(Key(AppKeys.ledger.formSplitToggle));
    await tester.ensureVisible(splitToggle);
    await tester.tap(splitToggle);
    await tester.pumpAndSettle();

    final addPersonBtn = find.byKey(Key(AppKeys.ledger.formAddSplitParticipantButton));
    await tester.ensureVisible(addPersonBtn);
    await tester.tap(addPersonBtn);
    await tester.pumpAndSettle();

    // Auto-fill equal shares (300000 / 3 = 100000 each).
    final splitEvenBtn = find.byKey(Key(AppKeys.ledger.formSplitEvenButton));
    await tester.ensureVisible(splitEvenBtn);
    await tester.tap(splitEvenBtn);
    await tester.pumpAndSettle();

    expect(
      tester.widget<AppAmountField>(find.byKey(Key(AppKeys.ledger.formSplitParticipantAmountField(0)))).controller.text,
      '100.000',
    );
    expect(
      tester.widget<AppAmountField>(find.byKey(Key(AppKeys.ledger.formSplitParticipantAmountField(1)))).controller.text,
      '100.000',
    );

    // Submit the split bill.
    await tester.tap(find.byKey(Key(AppKeys.ledger.formSubmitButton)));
    await tester.pumpAndSettle();

    verify(
      transactionRepo.createSplitExpense(
        ledgerId: ledger.id,
        transactedAt: anyNamed('transactedAt'),
        incurredAt: anyNamed('incurredAt'),
        walletId: walletCash.id,
        categoryId: categoryFood.id,
        myAmountMinor: 100000,
        currencyCode: 'VND',
        exchangeRate: 1.0,
        baseMyAmountMinor: 100000,
        title: 'Lẩu cuối tuần',
        splits: [
          SplitExpenseShareInput(contactId: contactAn.id, amountMinor: 100000, baseAmountMinor: 100000),
          SplitExpenseShareInput(contactId: contactBinh.id, amountMinor: 100000, baseAmountMinor: 100000),
        ],
        description: 'Lẩu cuối tuần',
        note: null,
      ),
    ).called(1);
  });

  testWidgets('shows localized error snackbar when deleting a settled split bill fails', (tester) async {
    final settledSplitTx = currentMonthTx.copyWith(id: 'tx-settled', groupId: 'grp-settled');
    when(
      transactionRepo.getAll(
        startAt: currentMonth.startAt,
        endAt: currentMonth.endAt,
        dateBasis: anyNamed('dateBasis'),
      ),
    ).thenReturn(TaskEither.right([settledSplitTx]));
    when(transactionRepo.getSplitParticipants(settledSplitTx.id)).thenReturn(
      TaskEither.right(const [
        SplitExpenseParticipant(
          debtId: 'd-1',
          contactId: 'contact-1',
          contactName: 'An',
          transactionId: 'tx-lend-1',
          amountMinor: 100000,
          remainingMinor: 50000,
          hasSettlements: true,
        ),
      ]),
    );

    await pumpHome(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));

    await tester.tap(find.descendant(of: find.byType(HomeSidebar), matching: find.text(l10n.home_nav_ledger)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key(AppKeys.ledger.transactionActionsButton(settledSplitTx.id))));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(AppKeys.ledger.deleteTransactionButton(settledSplitTx.id))));
    await tester.pumpAndSettle();

    expect(find.text(l10n.ledger_deleteSplitSettledError), findsOneWidget);
    await tester.tap(find.byKey(Key(AppKeys.ledger.deleteCancelButton)));
    await tester.pumpAndSettle();
  });

  testWidgets('renders tagged contact chips on transaction row and submits selected contactIds', (tester) async {
    final taggedTx = currentMonthTx.copyWith(id: 'tx-tagged', contactIds: [contactAn.id, contactBinh.id]);
    when(
      transactionRepo.getAll(
        startAt: currentMonth.startAt,
        endAt: currentMonth.endAt,
        dateBasis: anyNamed('dateBasis'),
      ),
    ).thenReturn(TaskEither.right([taggedTx]));
    when(
      transactionRepo.create(
        ledgerId: ledger.id,
        type: TransactionType.expense,
        transactedAt: anyNamed('transactedAt'),
        incurredAt: anyNamed('incurredAt'),
        walletId: walletCash.id,
        amountMinor: 50000,
        currencyCode: 'VND',
        exchangeRate: 1.0,
        baseAmountMinor: 50000,
        categoryId: categoryFood.id,
        destinationWalletId: null,
        destinationAmountMinor: null,
        destinationCurrencyCode: null,
        description: null,
        note: null,
        contactIds: [contactAn.id],
      ),
    ).thenReturn(TaskEither.right(taggedTx));

    await pumpHome(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));

    await tester.tap(find.descendant(of: find.byType(HomeSidebar), matching: find.text(l10n.home_nav_ledger)));
    await tester.pumpAndSettle();

    expect(find.byKey(Key(AppKeys.ledger.transactionTagChip(taggedTx.id, contactAn.id))), findsOneWidget);
    expect(find.byKey(Key(AppKeys.ledger.transactionTagChip(taggedTx.id, contactBinh.id))), findsOneWidget);

    await tester.tap(find.byKey(Key(AppKeys.home.createTransactionButton)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(Key(AppKeys.ledger.formAmountField)), '50000');

    // Before selecting from dropdown, no tag chips are rendered in the form.
    expect(find.byKey(Key(AppKeys.ledger.formTagContactChip(contactAn.id))), findsNothing);

    final tagDropdown = find.byKey(Key(AppKeys.ledger.formTagContactDropdown));
    await tester.ensureVisible(tagDropdown);
    await tester.pumpAndSettle();

    final dropdownMenu = tester.widget<DropdownMenu<String>>(
      find.descendant(of: tagDropdown, matching: find.byType(DropdownMenu<String>)),
    );
    expect(dropdownMenu.dropdownMenuEntries.map((entry) => entry.value), [contactAn.id, contactBinh.id]);

    dropdownMenu.onSelected?.call(contactAn.id);
    await tester.pumpAndSettle();

    // After selecting, the contact appears as a removable chip.
    expect(find.byKey(Key(AppKeys.ledger.formTagContactChip(contactAn.id))), findsOneWidget);

    await tester.tap(find.byKey(Key(AppKeys.ledger.formSubmitButton)));
    await tester.pumpAndSettle();

    verify(
      transactionRepo.create(
        ledgerId: ledger.id,
        type: TransactionType.expense,
        transactedAt: anyNamed('transactedAt'),
        incurredAt: anyNamed('incurredAt'),
        walletId: walletCash.id,
        amountMinor: 50000,
        currencyCode: 'VND',
        exchangeRate: 1.0,
        baseAmountMinor: 50000,
        categoryId: categoryFood.id,
        destinationWalletId: null,
        destinationAmountMinor: null,
        destinationCurrencyCode: null,
        description: null,
        note: null,
        contactIds: [contactAn.id],
      ),
    ).called(1);
  });

  testWidgets('renders reminder chip on expense row and submits reminder when switch is enabled', (tester) async {
    final reminderDate = DateTime(now.year + 1, now.month, now.day);
    final txWithReminder = currentMonthTx.copyWith(
      id: 'tx-reminder',
      description: 'Netflix',
      reminderAt: reminderDate,
      reminderTitle: 'Netflix renewal',
      reminderStatus: ReminderStatus.pending,
    );

    when(
      transactionRepo.getAll(startAt: anyNamed('startAt'), endAt: anyNamed('endAt'), dateBasis: anyNamed('dateBasis')),
    ).thenReturn(TaskEither.right([txWithReminder]));
    when(
      transactionRepo.create(
        ledgerId: ledger.id,
        type: TransactionType.expense,
        transactedAt: anyNamed('transactedAt'),
        incurredAt: anyNamed('incurredAt'),
        walletId: walletCash.id,
        amountMinor: 260000,
        currencyCode: 'VND',
        exchangeRate: 1.0,
        baseAmountMinor: 260000,
        categoryId: categoryFood.id,
        destinationWalletId: null,
        destinationAmountMinor: null,
        destinationCurrencyCode: null,
        description: 'Netflix',
        note: null,
        contactIds: const <String>[],
        reminderAt: anyNamed('reminderAt'),
        reminderTitle: 'Gia hạn Netflix',
      ),
    ).thenReturn(TaskEither.right(txWithReminder));

    await pumpHome(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));

    await tester.tap(find.descendant(of: find.byType(HomeSidebar), matching: find.text(l10n.home_nav_ledger)));
    await tester.pumpAndSettle();

    expect(find.byKey(Key(AppKeys.ledger.transactionReminderChip(txWithReminder.id))), findsOneWidget);

    await tester.tap(find.byKey(Key(AppKeys.home.createTransactionButton)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(Key(AppKeys.ledger.formAmountField)), '260000');
    await tester.enterText(find.byKey(Key(AppKeys.ledger.formDescriptionField)), 'Netflix');

    final reminderSwitch = find.byKey(Key(AppKeys.ledger.formReminderToggle));
    await tester.ensureVisible(reminderSwitch);
    await tester.pumpAndSettle();
    await tester.tap(reminderSwitch);
    await tester.pumpAndSettle();

    final titleField = find.byKey(Key(AppKeys.ledger.formReminderTitleField));
    await tester.ensureVisible(titleField);
    await tester.pumpAndSettle();
    await tester.enterText(titleField, 'Gia hạn Netflix');

    await tester.tap(find.byKey(Key(AppKeys.ledger.formSubmitButton)));
    await tester.pumpAndSettle();

    verify(
      transactionRepo.create(
        ledgerId: ledger.id,
        type: TransactionType.expense,
        transactedAt: anyNamed('transactedAt'),
        incurredAt: anyNamed('incurredAt'),
        walletId: walletCash.id,
        amountMinor: 260000,
        currencyCode: 'VND',
        exchangeRate: 1.0,
        baseAmountMinor: 260000,
        categoryId: categoryFood.id,
        destinationWalletId: null,
        destinationAmountMinor: null,
        destinationCurrencyCode: null,
        description: 'Netflix',
        note: null,
        contactIds: const <String>[],
        reminderAt: anyNamed('reminderAt'),
        reminderTitle: 'Gia hạn Netflix',
      ),
    ).called(1);
  });

  testWidgets('transfer form keeps stable dialog width when amount suggestion chips disappear', (tester) async {
    final walletBank = Wallet(
      id: 'wallet-2',
      ownerId: 'uid-1',
      name: 'Bank',
      type: WalletType.bank,
      currencyCode: 'VND',
      openingBalanceMinor: 5000000,
      currentBalanceMinor: 5000000,
      sortOrder: 2,
      isArchived: false,
      createdAt: now,
      updatedAt: now,
    );
    when(walletRepo.getAll()).thenReturn(TaskEither.right([walletCash, walletBank]));

    await pumpHome(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));

    await tester.tap(find.byKey(Key(AppKeys.home.createTransactionButton)));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byKey(Key(AppKeys.ledger.formTypeField)),
        matching: find.text(l10n.transaction_type_transfer),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ActionChip), findsWidgets);
    final dialogFinder = find.byType(AlertDialog);
    final widthWithChips = tester.getSize(dialogFinder).width;

    await tester.enterText(find.byKey(Key(AppKeys.ledger.formAmountField)), '1500000');
    await tester.pumpAndSettle();

    expect(find.byType(ActionChip), findsNothing);
    final widthWithoutChips = tester.getSize(dialogFinder).width;
    expect(widthWithoutChips, widthWithChips);
  });

  testWidgets('searches monthly transactions by description or note and clears search filter', (tester) async {
    final matchingTx = currentMonthTx.copyWith(id: 'tx-coffee', description: 'Cà phê sáng', note: 'Highland');
    when(
      transactionRepo.getAll(
        startAt: currentMonth.startAt,
        endAt: currentMonth.endAt,
        dateBasis: TransactionDateBasis.incurredAt,
      ),
    ).thenReturn(TaskEither.right([currentMonthTx, matchingTx]));
    when(
      transactionRepo.getAll(
        startAt: currentMonth.startAt,
        endAt: currentMonth.endAt,
        dateBasis: TransactionDateBasis.incurredAt,
        searchQuery: 'ca phe',
      ),
    ).thenReturn(TaskEither.right([matchingTx]));
    when(
      transactionRepo.getAll(
        startAt: currentMonth.startAt,
        endAt: currentMonth.endAt,
        dateBasis: TransactionDateBasis.incurredAt,
        searchQuery: 'khong ton tai',
      ),
    ).thenReturn(TaskEither.right(const <Transaction>[]));

    await pumpHome(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));

    await tester.tap(find.descendant(of: find.byType(HomeSidebar), matching: find.text(l10n.home_nav_ledger)));
    await tester.pumpAndSettle();

    final searchField = find.byKey(Key(AppKeys.ledger.searchField));
    expect(searchField, findsOneWidget);

    await tester.enterText(searchField, 'ca phe');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.byKey(Key(AppKeys.ledger.transactionRow(matchingTx.id))), findsOneWidget);
    expect(find.byKey(Key(AppKeys.ledger.transactionRow(currentMonthTx.id))), findsNothing);

    await tester.enterText(searchField, 'khong ton tai');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.text(l10n.ledger_search_emptyTitle), findsOneWidget);
    expect(find.byKey(Key(AppKeys.ledger.searchEmptyClearButton)), findsOneWidget);

    await tester.tap(find.byKey(Key(AppKeys.ledger.searchEmptyClearButton)));
    await tester.pumpAndSettle();

    expect(find.byKey(Key(AppKeys.ledger.transactionRow(currentMonthTx.id))), findsOneWidget);
    expect(find.byKey(Key(AppKeys.ledger.transactionRow(matchingTx.id))), findsOneWidget);
  });

  testWidgets('filters monthly transactions by wallet and category dropdowns and clears filters', (tester) async {
    final filteredTx = currentMonthTx.copyWith(id: 'tx-filtered', description: 'Ăn trưa');
    when(
      transactionRepo.getAll(
        startAt: currentMonth.startAt,
        endAt: currentMonth.endAt,
        dateBasis: TransactionDateBasis.incurredAt,
      ),
    ).thenReturn(TaskEither.right([currentMonthTx, filteredTx]));
    when(
      transactionRepo.getAll(
        startAt: currentMonth.startAt,
        endAt: currentMonth.endAt,
        dateBasis: TransactionDateBasis.incurredAt,
        walletId: walletCash.id,
      ),
    ).thenReturn(TaskEither.right([filteredTx]));
    when(
      transactionRepo.getAll(
        startAt: currentMonth.startAt,
        endAt: currentMonth.endAt,
        dateBasis: TransactionDateBasis.incurredAt,
        walletId: walletCash.id,
        categoryIds: [categoryFood.id],
      ),
    ).thenReturn(TaskEither.right(const <Transaction>[]));

    await pumpHome(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));

    await tester.tap(find.descendant(of: find.byType(HomeSidebar), matching: find.text(l10n.home_nav_ledger)));
    await tester.pumpAndSettle();

    final walletDropdown = tester.widget<DropdownMenu<String?>>(
      find.descendant(of: find.byKey(Key(AppKeys.ledger.walletFilter)), matching: find.byType(DropdownMenu<String?>)),
    );
    walletDropdown.onSelected?.call(walletCash.id);
    await tester.pumpAndSettle();

    expect(find.byKey(Key(AppKeys.ledger.transactionRow(filteredTx.id))), findsOneWidget);
    expect(find.byKey(Key(AppKeys.ledger.transactionRow(currentMonthTx.id))), findsNothing);

    final categoryDropdown = tester.widget<DropdownMenu<String?>>(
      find.descendant(of: find.byKey(Key(AppKeys.ledger.categoryFilter)), matching: find.byType(DropdownMenu<String?>)),
    );
    categoryDropdown.onSelected?.call(categoryFood.id);
    await tester.pumpAndSettle();

    expect(find.text(l10n.ledger_search_emptyTitle), findsOneWidget);
    await tester.tap(find.byKey(Key(AppKeys.ledger.searchEmptyClearButton)));
    await tester.pumpAndSettle();

    expect(find.byKey(Key(AppKeys.ledger.transactionRow(currentMonthTx.id))), findsOneWidget);
    expect(find.byKey(Key(AppKeys.ledger.transactionRow(filteredTx.id))), findsOneWidget);
  });

  testWidgets('moves a transaction to the top of its day when tapping the move-to-top button', (tester) async {
    final latestTx = currentMonthTx.copyWith(
      id: 'tx-latest',
      description: 'Cà phê chiều',
      transactedAt: DateTime(now.year, now.month, now.day, 15, 0, 0),
      incurredAt: DateTime(now.year, now.month, now.day, 15, 0, 0),
    );
    final earlierTx = currentMonthTx.copyWith(
      id: 'tx-earlier',
      description: 'Ăn sáng',
      transactedAt: DateTime(now.year, now.month, now.day, 8, 0, 0),
      incurredAt: DateTime(now.year, now.month, now.day, 8, 0, 0),
    );
    final expectedTopTime = DateTime(now.year, now.month, now.day, 15, 0, 1);
    final movedTx = earlierTx.copyWith(transactedAt: expectedTopTime, incurredAt: expectedTopTime);

    var moved = false;
    when(
      transactionRepo.getAll(
        startAt: currentMonth.startAt,
        endAt: currentMonth.endAt,
        dateBasis: TransactionDateBasis.incurredAt,
      ),
    ).thenAnswer((_) => TaskEither.right(moved ? [movedTx, latestTx] : [latestTx, earlierTx]));
    when(
      transactionRepo.update(
        id: earlierTx.id,
        type: earlierTx.type,
        transactedAt: expectedTopTime,
        incurredAt: expectedTopTime,
        walletId: earlierTx.walletId,
        amountMinor: earlierTx.amountMinor,
        currencyCode: earlierTx.currencyCode,
        exchangeRate: earlierTx.exchangeRate,
        baseAmountMinor: earlierTx.baseAmountMinor,
        categoryId: earlierTx.categoryId,
        destinationWalletId: earlierTx.destinationWalletId,
        destinationAmountMinor: earlierTx.destinationAmountMinor,
        destinationCurrencyCode: earlierTx.destinationCurrencyCode,
        description: earlierTx.description,
        note: earlierTx.note,
        contactIds: earlierTx.contactIds,
        reminderAt: earlierTx.reminderAt,
        reminderTitle: earlierTx.reminderTitle,
      ),
    ).thenAnswer((_) {
      moved = true;
      return TaskEither.right(movedTx);
    });

    await pumpHome(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));

    await tester.tap(find.descendant(of: find.byType(HomeSidebar), matching: find.text(l10n.home_nav_ledger)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key(AppKeys.ledger.transactionActionsButton(latestTx.id))));
    await tester.pumpAndSettle();
    final latestMoveItem = tester.widget<PopupMenuItem<dynamic>>(
      find.byKey(Key(AppKeys.ledger.moveTransactionToTopButton(latestTx.id))),
    );
    expect(latestMoveItem.enabled, isFalse);
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key(AppKeys.ledger.transactionActionsButton(earlierTx.id))));
    await tester.pumpAndSettle();
    final earlierMoveItem = tester.widget<PopupMenuItem<dynamic>>(
      find.byKey(Key(AppKeys.ledger.moveTransactionToTopButton(earlierTx.id))),
    );
    expect(earlierMoveItem.enabled, isTrue);

    await tester.tap(find.byKey(Key(AppKeys.ledger.moveTransactionToTopButton(earlierTx.id))));
    await tester.pumpAndSettle();

    verify(
      transactionRepo.update(
        id: earlierTx.id,
        type: earlierTx.type,
        transactedAt: expectedTopTime,
        incurredAt: expectedTopTime,
        walletId: earlierTx.walletId,
        amountMinor: earlierTx.amountMinor,
        currencyCode: earlierTx.currencyCode,
        exchangeRate: earlierTx.exchangeRate,
        baseAmountMinor: earlierTx.baseAmountMinor,
        categoryId: earlierTx.categoryId,
        destinationWalletId: earlierTx.destinationWalletId,
        destinationAmountMinor: earlierTx.destinationAmountMinor,
        destinationCurrencyCode: earlierTx.destinationCurrencyCode,
        description: earlierTx.description,
        note: earlierTx.note,
        contactIds: earlierTx.contactIds,
        reminderAt: earlierTx.reminderAt,
        reminderTitle: earlierTx.reminderTitle,
      ),
    ).called(1);

    await tester.tap(find.byKey(Key(AppKeys.ledger.transactionActionsButton(earlierTx.id))));
    await tester.pumpAndSettle();
    final updatedEarlierItem = tester.widget<PopupMenuItem<dynamic>>(
      find.byKey(Key(AppKeys.ledger.moveTransactionToTopButton(earlierTx.id))),
    );
    expect(updatedEarlierItem.enabled, isFalse);
  });

  testWidgets('displays debt counterparty name chip on loan-linked transactions', (tester) async {
    final lendTx = Transaction(
      id: 'tx-lend-1',
      ledgerId: ledger.id,
      type: TransactionType.lend,
      transactedAt: DateTime(now.year, now.month, now.day, 14),
      incurredAt: DateTime(now.year, now.month, now.day, 14),
      walletId: walletCash.id,
      amountMinor: 500000,
      currencyCode: 'VND',
      exchangeRate: 1.0,
      baseAmountMinor: 500000,
      description: 'Cho vay tiền nhà',
      debtContactId: 'contact-archived',
      debtContactName: 'Minh Khôi',
      createdBy: 'uid-1',
      createdAt: now,
      updatedAt: now,
    );
    final repayTx = Transaction(
      id: 'tx-repay-1',
      ledgerId: ledger.id,
      type: TransactionType.repayIn,
      transactedAt: DateTime(now.year, now.month, now.day, 13),
      incurredAt: DateTime(now.year, now.month, now.day, 13),
      walletId: walletCash.id,
      amountMinor: 200000,
      currencyCode: 'VND',
      exchangeRate: 1.0,
      baseAmountMinor: 200000,
      description: 'Thu nợ đợt 1',
      debtContactId: contactAn.id,
      createdBy: 'uid-1',
      createdAt: now,
      updatedAt: now,
    );
    final interestTx = Transaction(
      id: 'tx-interest-1',
      ledgerId: ledger.id,
      type: TransactionType.income,
      transactedAt: DateTime(now.year, now.month, now.day, 12),
      incurredAt: DateTime(now.year, now.month, now.day, 12),
      walletId: walletCash.id,
      amountMinor: 25000,
      currencyCode: 'VND',
      exchangeRate: 1.0,
      baseAmountMinor: 25000,
      categoryId: categoryFood.id,
      description: 'Tiền lãi',
      contactIds: [contactAn.id, contactBinh.id],
      debtContactId: contactAn.id,
      debtContactName: contactAn.name,
      createdBy: 'uid-1',
      createdAt: now,
      updatedAt: now,
    );

    when(
      transactionRepo.getAll(
        startAt: currentMonth.startAt,
        endAt: currentMonth.endAt,
        dateBasis: anyNamed('dateBasis'),
      ),
    ).thenReturn(TaskEither.right([lendTx, repayTx, interestTx]));

    await pumpHome(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));

    await tester.tap(find.descendant(of: find.byType(HomeSidebar), matching: find.text(l10n.home_nav_ledger)));
    await tester.pumpAndSettle();

    final lendChipFinder = find.byKey(Key(AppKeys.ledger.transactionDebtContactChip(lendTx.id)));
    expect(lendChipFinder, findsOneWidget);
    expect(find.descendant(of: lendChipFinder, matching: find.text('Minh Khôi')), findsOneWidget);

    final repayChipFinder = find.byKey(Key(AppKeys.ledger.transactionDebtContactChip(repayTx.id)));
    expect(repayChipFinder, findsOneWidget);
    expect(find.descendant(of: repayChipFinder, matching: find.text(contactAn.name)), findsOneWidget);

    final interestDebtChipFinder = find.byKey(Key(AppKeys.ledger.transactionDebtContactChip(interestTx.id)));
    expect(interestDebtChipFinder, findsOneWidget);
    expect(find.descendant(of: interestDebtChipFinder, matching: find.text(contactAn.name)), findsOneWidget);
    // Contact already shown as debt counterparty is not duplicated as a regular tag chip.
    expect(find.byKey(Key(AppKeys.ledger.transactionTagChip(interestTx.id, contactAn.id))), findsNothing);
    expect(find.byKey(Key(AppKeys.ledger.transactionTagChip(interestTx.id, contactBinh.id))), findsOneWidget);
  });
}
