import 'package:app/constants/constants.dart';
import 'package:app/di/injection.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/layout/layout.dart';
import 'package:app/screens/workspace_settings/bloc/workspace_settings_bloc.dart';
import 'package:app/screens/workspace_settings/workspace_settings_view.dart';
import 'package:app/widgets/widgets.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mockito/mockito.dart';

import '../../support/mock_setup.dart';

void main() {
  setUpAll(setUpTestMocks);

  final timestamp = DateTime.utc(2026, 12, 19);
  final personalLedger = Ledger(
    id: 'ledger-1',
    ownerId: 'uid-123',
    name: 'Cá nhân',
    baseCurrencyCode: 'VND',
    createdAt: timestamp,
    updatedAt: timestamp,
    transactionCount: 32,
  );
  final salaryCategory = Category(
    id: 'cat-income',
    ledgerId: 'ledger-1',
    name: 'Lương thưởng',
    type: CategoryType.income,
    sortOrder: 1,
    isSystem: false,
    isArchived: false,
    createdAt: timestamp,
    updatedAt: timestamp,
    transactionCount: 4,
  );
  final bonusSubcategory = Category(
    id: 'cat-income-sub',
    ledgerId: 'ledger-1',
    parentId: 'cat-income',
    name: 'Thưởng & Hoa hồng',
    type: CategoryType.income,
    sortOrder: 2,
    isSystem: false,
    isArchived: false,
    createdAt: timestamp,
    updatedAt: timestamp,
    transactionCount: 2,
  );
  final foodCategory = Category(
    id: 'cat-expense',
    ledgerId: 'ledger-1',
    name: 'Ăn uống',
    type: CategoryType.expense,
    sortOrder: 1,
    isSystem: true,
    isArchived: false,
    createdAt: timestamp,
    updatedAt: timestamp,
    transactionCount: 10,
  );
  final cashWallet = Wallet(
    id: 'wallet-1',
    ownerId: 'uid-123',
    name: 'Tiền mặt',
    type: WalletType.cash,
    currencyCode: 'VND',
    openingBalanceMinor: 0,
    currentBalanceMinor: 1500000,
    sortOrder: 1,
    isArchived: false,
    createdAt: timestamp,
    updatedAt: timestamp,
    icon: 'banknote',
  );

  for (final size in [const Size(390, 844), const Size(840, 900), const Size(1440, 900)]) {
    testWidgets(
      'renders ledgers, categories, and wallets with enabled controls across viewports at ${size.width}x${size.height}',
      (tester) async {
        await _setViewport(tester, size);
        final ledgerRepo = MockLedgerRepository();
        final categoryRepo = MockCategoryRepository();
        final walletRepo = MockWalletRepository();
        when(ledgerRepo.getAll()).thenReturn(TaskEither.right([personalLedger]));
        when(
          categoryRepo.getByLedgerId(personalLedger.id),
        ).thenReturn(TaskEither.right([salaryCategory, bonusSubcategory, foodCategory]));
        when(walletRepo.getAll()).thenReturn(TaskEither.right([cashWallet]));

        await _registerBlocFactory(() => WorkspaceSettingsBloc(ledgerRepo, categoryRepo, walletRepo));

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('vi'),
            theme: light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: WorkspaceSettingsView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Cá nhân'), findsNWidgets(2));
        expect(find.text('Lương thưởng'), findsOneWidget);
        expect(find.text('Thưởng & Hoa hồng'), findsOneWidget);
        expect(find.text('Ăn uống'), findsOneWidget);
        expect(find.text('1.500.000 ₫'), findsOneWidget);

        final createLedger = tester.widget<AppButton>(find.byKey(Key(AppKeys.workspaceSettings.createLedgerButton)));
        final createCategory = tester.widget<AppButton>(
          find.byKey(Key(AppKeys.workspaceSettings.createCategoryButton)),
        );
        final createWallet = tester.widget<AppButton>(find.byKey(Key(AppKeys.workspaceSettings.createWalletButton)));
        expect(createLedger.onPressed, isNotNull);
        expect(createCategory.onPressed, isNotNull);
        expect(createWallet.onPressed, isNotNull);

        final enabledKeys = <Key>{
          Key(AppKeys.workspaceSettings.editLedgerButton(personalLedger.id)),
          Key(AppKeys.workspaceSettings.duplicateLedgerButton(personalLedger.id)),
          Key(AppKeys.workspaceSettings.editCategoryButton(salaryCategory.id)),
          Key(AppKeys.workspaceSettings.editCategoryButton(bonusSubcategory.id)),
          Key(AppKeys.workspaceSettings.editCategoryButton(foodCategory.id)),
          Key(AppKeys.workspaceSettings.editWalletButton(cashWallet.id)),
          Key(AppKeys.workspaceSettings.deleteWalletButton(cashWallet.id)),
        };

        for (final key in enabledKeys) {
          expect(tester.widget<IconButton>(find.byKey(key)).onPressed, isNotNull);
        }

        // Other icon buttons (last ledger delete, categories with children/transactions) remain disabled.
        for (final iconButton in tester.widgetList<IconButton>(find.byType(IconButton))) {
          if (enabledKeys.contains(iconButton.key)) continue;
          expect(iconButton.onPressed, isNull);
        }

        // Filter categories to income only
        final incomeTab = find.byKey(Key(AppKeys.workspaceSettings.categoryFilterIncome));
        await tester.ensureVisible(incomeTab);
        await tester.tap(incomeTab);
        await tester.pumpAndSettle();

        expect(find.text('Lương thưởng'), findsOneWidget);
        expect(find.text('Ăn uống'), findsNothing);
      },
    );
  }

  testWidgets('creates a new ledger from the modal dialog', (tester) async {
    await _setViewport(tester, const Size(1440, 900));
    final ledgerRepo = MockLedgerRepository();
    final categoryRepo = MockCategoryRepository();
    final walletRepo = MockWalletRepository();
    final createdLedger = Ledger(
      id: 'ledger-2',
      ownerId: 'uid-123',
      name: 'Du lịch',
      baseCurrencyCode: 'VND',
      createdAt: timestamp,
      updatedAt: timestamp,
    );
    when(ledgerRepo.getAll()).thenReturn(TaskEither.right([personalLedger]));
    when(categoryRepo.getByLedgerId(personalLedger.id)).thenReturn(TaskEither.right([foodCategory]));
    when(walletRepo.getAll()).thenReturn(TaskEither.right([cashWallet]));
    when(ledgerRepo.create(name: 'Du lịch', baseCurrencyCode: 'VND')).thenReturn(TaskEither.right(createdLedger));

    await _registerBlocFactory(() => WorkspaceSettingsBloc(ledgerRepo, categoryRepo, walletRepo));

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        theme: light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: WorkspaceSettingsView()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.createLedgerButton)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(Key(AppKeys.workspaceSettings.ledgerNameField)), '  Du lịch  ');
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.ledgerFormSubmitButton)));
    await tester.pumpAndSettle();

    verify(ledgerRepo.create(name: 'Du lịch', baseCurrencyCode: 'VND')).called(1);
    expect(find.text('Du lịch'), findsNWidgets(2));
  });

  testWidgets('locks base currency when editing a ledger with transactions and allows editing when zero', (
    tester,
  ) async {
    await _setViewport(tester, const Size(1440, 900));
    final ledgerRepo = MockLedgerRepository();
    final categoryRepo = MockCategoryRepository();
    final walletRepo = MockWalletRepository();
    final emptyLedger = Ledger(
      id: 'ledger-empty',
      ownerId: 'uid-123',
      name: 'Trống',
      baseCurrencyCode: 'VND',
      createdAt: timestamp,
      updatedAt: timestamp,
      transactionCount: 0,
    );
    final updatedPersonal = personalLedger.copyWith(name: 'Cá nhân Mới');
    when(ledgerRepo.getAll()).thenReturn(TaskEither.right([personalLedger, emptyLedger]));
    when(categoryRepo.getByLedgerId(personalLedger.id)).thenReturn(TaskEither.right([foodCategory]));
    when(walletRepo.getAll()).thenReturn(TaskEither.right([cashWallet]));
    when(
      ledgerRepo.update(id: personalLedger.id, name: 'Cá nhân Mới', baseCurrencyCode: 'VND'),
    ).thenReturn(TaskEither.right(updatedPersonal));

    await _registerBlocFactory(() => WorkspaceSettingsBloc(ledgerRepo, categoryRepo, walletRepo));

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        theme: light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: WorkspaceSettingsView()),
      ),
    );
    await tester.pumpAndSettle();

    // Edit ledger with transactions -> currency locked
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.editLedgerButton(personalLedger.id))));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(WorkspaceSettingsView)));
    expect(find.text(l10n.settings_ledgers_currencyLockedHint), findsOneWidget);

    await tester.enterText(find.byKey(Key(AppKeys.workspaceSettings.ledgerNameField)), 'Cá nhân Mới');
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.ledgerFormSubmitButton)));
    await tester.pumpAndSettle();

    verify(ledgerRepo.update(id: personalLedger.id, name: 'Cá nhân Mới', baseCurrencyCode: 'VND')).called(1);
    expect(find.text('Cá nhân Mới'), findsNWidgets(2));

    // Edit ledger with zero transactions -> currency unlocked (no locked hint)
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.editLedgerButton(emptyLedger.id))));
    await tester.pumpAndSettle();

    expect(find.text(l10n.settings_ledgers_currencyLockedHint), findsNothing);
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.ledgerFormCancelButton)));
    await tester.pumpAndSettle();
  });

  testWidgets('duplicates a ledger with prefilled copy name', (tester) async {
    await _setViewport(tester, const Size(1440, 900));
    final ledgerRepo = MockLedgerRepository();
    final categoryRepo = MockCategoryRepository();
    final walletRepo = MockWalletRepository();
    final copiedLedger = Ledger(
      id: 'ledger-copy',
      ownerId: 'uid-123',
      name: 'Cá nhân (Bản sao)',
      baseCurrencyCode: 'VND',
      createdAt: timestamp,
      updatedAt: timestamp,
    );
    when(ledgerRepo.getAll()).thenReturn(TaskEither.right([personalLedger]));
    when(categoryRepo.getByLedgerId(personalLedger.id)).thenReturn(TaskEither.right([foodCategory]));
    when(walletRepo.getAll()).thenReturn(TaskEither.right([cashWallet]));
    when(
      ledgerRepo.duplicate(sourceLedgerId: personalLedger.id, name: 'Cá nhân (Bản sao)', baseCurrencyCode: 'VND'),
    ).thenReturn(TaskEither.right(copiedLedger));

    await _registerBlocFactory(() => WorkspaceSettingsBloc(ledgerRepo, categoryRepo, walletRepo));

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        theme: light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: WorkspaceSettingsView()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.duplicateLedgerButton(personalLedger.id))));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(WorkspaceSettingsView)));
    expect(find.text(l10n.settings_ledgers_duplicateDescription), findsOneWidget);
    final nameField = tester.widget<TextField>(find.byKey(Key(AppKeys.workspaceSettings.ledgerNameField)));
    expect(nameField.controller?.text, 'Cá nhân (Bản sao)');

    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.ledgerFormSubmitButton)));
    await tester.pumpAndSettle();

    verify(
      ledgerRepo.duplicate(sourceLedgerId: personalLedger.id, name: 'Cá nhân (Bản sao)', baseCurrencyCode: 'VND'),
    ).called(1);
    expect(find.text('Cá nhân (Bản sao)'), findsNWidgets(2));
  });

  testWidgets('shows localized snackbar when base currency is locked error occurs', (tester) async {
    await _setViewport(tester, const Size(1440, 900));
    final ledgerRepo = MockLedgerRepository();
    final categoryRepo = MockCategoryRepository();
    final walletRepo = MockWalletRepository();
    when(ledgerRepo.getAll()).thenReturn(TaskEither.right([personalLedger]));
    when(categoryRepo.getByLedgerId(personalLedger.id)).thenReturn(TaskEither.right([foodCategory]));
    when(walletRepo.getAll()).thenReturn(TaskEither.right([cashWallet]));
    when(
      ledgerRepo.update(id: personalLedger.id, name: 'Cá nhân', baseCurrencyCode: 'VND'),
    ).thenReturn(TaskEither.left(const LedgerBaseCurrencyLockedFailure()));

    await _registerBlocFactory(() => WorkspaceSettingsBloc(ledgerRepo, categoryRepo, walletRepo));

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        theme: light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: WorkspaceSettingsView()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.editLedgerButton(personalLedger.id))));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.ledgerFormSubmitButton)));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(WorkspaceSettingsView)));
    expect(find.text(l10n.settings_ledgers_error_currencyLocked), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('shows localized save error snackbar on generic ledger save failure', (tester) async {
    await _setViewport(tester, const Size(1440, 900));
    final ledgerRepo = MockLedgerRepository();
    final categoryRepo = MockCategoryRepository();
    final walletRepo = MockWalletRepository();
    when(ledgerRepo.getAll()).thenReturn(TaskEither.right([personalLedger]));
    when(categoryRepo.getByLedgerId(personalLedger.id)).thenReturn(TaskEither.right([foodCategory]));
    when(walletRepo.getAll()).thenReturn(TaskEither.right([cashWallet]));
    when(
      ledgerRepo.create(name: 'Du lịch', baseCurrencyCode: 'VND'),
    ).thenReturn(TaskEither.left(const LedgerDefaultFailure()));

    await _registerBlocFactory(() => WorkspaceSettingsBloc(ledgerRepo, categoryRepo, walletRepo));

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        theme: light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: WorkspaceSettingsView()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.createLedgerButton)));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(Key(AppKeys.workspaceSettings.ledgerNameField)), 'Du lịch');
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.ledgerFormSubmitButton)));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(WorkspaceSettingsView)));
    expect(find.text(l10n.settings_ledgers_saveError), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('disables delete when only 1 ledger remains and deletes after confirmation when 2+ exist', (
    tester,
  ) async {
    await _setViewport(tester, const Size(1440, 900));
    final ledgerRepo = MockLedgerRepository();
    final categoryRepo = MockCategoryRepository();
    final walletRepo = MockWalletRepository();
    final secondLedger = Ledger(
      id: 'ledger-2',
      ownerId: 'uid-123',
      name: 'Công việc',
      baseCurrencyCode: 'USD',
      createdAt: timestamp,
      updatedAt: timestamp,
    );
    when(ledgerRepo.getAll()).thenReturn(TaskEither.right([personalLedger, secondLedger]));
    when(categoryRepo.getByLedgerId(personalLedger.id)).thenReturn(TaskEither.right([foodCategory]));
    when(walletRepo.getAll()).thenReturn(TaskEither.right([cashWallet]));
    when(ledgerRepo.delete(secondLedger.id)).thenReturn(TaskEither.right(unit));

    await _registerBlocFactory(() => WorkspaceSettingsBloc(ledgerRepo, categoryRepo, walletRepo));

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        theme: light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: WorkspaceSettingsView()),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(WorkspaceSettingsView)));

    // Both ledgers have delete enabled when 2 ledgers exist
    final deleteSecondButton = find.byKey(Key(AppKeys.workspaceSettings.deleteLedgerButton(secondLedger.id)));
    expect(tester.widget<IconButton>(deleteSecondButton).onPressed, isNotNull);

    // Open confirmation dialog and cancel first
    await tester.tap(deleteSecondButton);
    await tester.pumpAndSettle();
    expect(find.text(l10n.settings_ledgers_deleteTitle), findsOneWidget);
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.deleteLedgerCancelButton)));
    await tester.pumpAndSettle();
    verifyNever(ledgerRepo.delete(secondLedger.id));

    // Confirm deletion
    await tester.tap(deleteSecondButton);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.deleteLedgerConfirmButton)));
    await tester.pumpAndSettle();

    verify(ledgerRepo.delete(secondLedger.id)).called(1);
    expect(find.text('Công việc'), findsNothing);

    // Only 1 ledger remains -> delete button is now disabled with localized tooltip
    final deleteRemaining = tester.widget<IconButton>(
      find.byKey(Key(AppKeys.workspaceSettings.deleteLedgerButton(personalLedger.id))),
    );
    expect(deleteRemaining.onPressed, isNull);
    expect(deleteRemaining.tooltip, l10n.settings_ledgers_cannotDeleteLastTooltip);
  });

  testWidgets('shows localized snackbar when deleting last remaining ledger fails on server', (tester) async {
    await _setViewport(tester, const Size(1440, 900));
    final ledgerRepo = MockLedgerRepository();
    final categoryRepo = MockCategoryRepository();
    final walletRepo = MockWalletRepository();
    final secondLedger = Ledger(
      id: 'ledger-2',
      ownerId: 'uid-123',
      name: 'Công việc',
      baseCurrencyCode: 'USD',
      createdAt: timestamp,
      updatedAt: timestamp,
    );
    when(ledgerRepo.getAll()).thenReturn(TaskEither.right([personalLedger, secondLedger]));
    when(categoryRepo.getByLedgerId(personalLedger.id)).thenReturn(TaskEither.right([foodCategory]));
    when(walletRepo.getAll()).thenReturn(TaskEither.right([cashWallet]));
    when(ledgerRepo.delete(secondLedger.id)).thenReturn(TaskEither.left(const LedgerLastRemainingFailure()));

    await _registerBlocFactory(() => WorkspaceSettingsBloc(ledgerRepo, categoryRepo, walletRepo));

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        theme: light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: WorkspaceSettingsView()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.deleteLedgerButton(secondLedger.id))));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.deleteLedgerConfirmButton)));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(WorkspaceSettingsView)));
    expect(find.text(l10n.settings_ledgers_error_lastRemaining), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('shows localized network error snackbar on load failure', (tester) async {
    await _setViewport(tester, const Size(1440, 900));
    final ledgerRepo = MockLedgerRepository();
    final categoryRepo = MockCategoryRepository();
    final walletRepo = MockWalletRepository();
    when(ledgerRepo.getAll()).thenReturn(TaskEither.left(const LedgerDefaultFailure(type: FailureType.network)));

    await _registerBlocFactory(() => WorkspaceSettingsBloc(ledgerRepo, categoryRepo, walletRepo));

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        theme: light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: WorkspaceSettingsView()),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(WorkspaceSettingsView)));
    expect(find.text(l10n.common_error_network), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('creates a new root category and subcategory from the modal dialog', (tester) async {
    await _setViewport(tester, const Size(1440, 900));
    final ledgerRepo = MockLedgerRepository();
    final categoryRepo = MockCategoryRepository();
    final walletRepo = MockWalletRepository();
    final createdRoot = Category(
      id: 'cat-travel',
      ledgerId: personalLedger.id,
      name: 'Du lịch',
      type: CategoryType.expense,
      sortOrder: 2,
      isSystem: false,
      isArchived: false,
      createdAt: timestamp,
      updatedAt: timestamp,
      color: '#0284C7',
    );
    final createdSub = Category(
      id: 'cat-cafe',
      ledgerId: personalLedger.id,
      parentId: foodCategory.id,
      name: 'Cà phê',
      type: CategoryType.expense,
      sortOrder: 3,
      isSystem: false,
      isArchived: false,
      createdAt: timestamp,
      updatedAt: timestamp,
    );
    when(ledgerRepo.getAll()).thenReturn(TaskEither.right([personalLedger]));
    when(categoryRepo.getByLedgerId(personalLedger.id)).thenReturn(TaskEither.right([foodCategory]));
    when(walletRepo.getAll()).thenReturn(TaskEither.right([cashWallet]));
    when(
      categoryRepo.create(
        ledgerId: personalLedger.id,
        name: 'Du lịch',
        type: CategoryType.expense,
        parentId: null,
        color: '#0284C7',
        sortOrder: 2,
      ),
    ).thenReturn(TaskEither.right(createdRoot));
    when(
      categoryRepo.create(
        ledgerId: personalLedger.id,
        name: 'Cà phê',
        type: CategoryType.expense,
        parentId: foodCategory.id,
        color: null,
        sortOrder: 3,
      ),
    ).thenReturn(TaskEither.right(createdSub));

    await _registerBlocFactory(() => WorkspaceSettingsBloc(ledgerRepo, categoryRepo, walletRepo));

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        theme: light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: WorkspaceSettingsView()),
      ),
    );
    await tester.pumpAndSettle();

    // Create root category with custom color
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.createCategoryButton)));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(Key(AppKeys.workspaceSettings.categoryNameField)), '  Du lịch  ');
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.categoryColorOption('#0284C7'))));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.categoryFormSubmitButton)));
    await tester.pumpAndSettle();

    verify(
      categoryRepo.create(
        ledgerId: personalLedger.id,
        name: 'Du lịch',
        type: CategoryType.expense,
        parentId: null,
        color: '#0284C7',
        sortOrder: 2,
      ),
    ).called(1);
    expect(find.text('Du lịch'), findsOneWidget);

    // Create subcategory under existing root
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.createCategoryButton)));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(Key(AppKeys.workspaceSettings.categoryNameField)), 'Cà phê');
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.categoryParentField)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ăn uống').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.categoryFormSubmitButton)));
    await tester.pumpAndSettle();

    verify(
      categoryRepo.create(
        ledgerId: personalLedger.id,
        name: 'Cà phê',
        type: CategoryType.expense,
        parentId: foodCategory.id,
        color: null,
        sortOrder: 3,
      ),
    ).called(1);
    expect(find.text('Cà phê'), findsOneWidget);
  });

  testWidgets('locks type and parent when editing a category with children and allows editing unused category', (
    tester,
  ) async {
    await _setViewport(tester, const Size(1440, 900));
    final ledgerRepo = MockLedgerRepository();
    final categoryRepo = MockCategoryRepository();
    final walletRepo = MockWalletRepository();
    final unusedCategory = Category(
      id: 'cat-unused',
      ledgerId: personalLedger.id,
      name: 'Khác',
      type: CategoryType.expense,
      sortOrder: 3,
      isSystem: false,
      isArchived: false,
      createdAt: timestamp,
      updatedAt: timestamp,
      transactionCount: 0,
    );
    final updatedUnused = unusedCategory.copyWith(name: 'Mua sắm');
    when(ledgerRepo.getAll()).thenReturn(TaskEither.right([personalLedger]));
    when(
      categoryRepo.getByLedgerId(personalLedger.id),
    ).thenReturn(TaskEither.right([salaryCategory, bonusSubcategory, unusedCategory]));
    when(walletRepo.getAll()).thenReturn(TaskEither.right([cashWallet]));
    when(
      categoryRepo.update(
        id: unusedCategory.id,
        name: 'Mua sắm',
        type: CategoryType.expense,
        parentId: null,
        color: null,
      ),
    ).thenReturn(TaskEither.right(updatedUnused));

    await _registerBlocFactory(() => WorkspaceSettingsBloc(ledgerRepo, categoryRepo, walletRepo));

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        theme: light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: WorkspaceSettingsView()),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(WorkspaceSettingsView)));

    // Edit parent category with children -> ledger, type, and parent locked hints shown
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.editCategoryButton(salaryCategory.id))));
    await tester.pumpAndSettle();
    expect(find.text(l10n.settings_categories_ledgerLockedHint), findsOneWidget);
    expect(find.text(l10n.settings_categories_typeLockedHint), findsOneWidget);
    expect(find.text(l10n.settings_categories_parentLockedHint), findsOneWidget);
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.categoryFormCancelButton)));
    await tester.pumpAndSettle();

    // Edit unused category -> no locked hints, save updates row
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.editCategoryButton(unusedCategory.id))));
    await tester.pumpAndSettle();
    expect(find.text(l10n.settings_categories_typeLockedHint), findsNothing);
    expect(find.text(l10n.settings_categories_parentLockedHint), findsNothing);
    await tester.enterText(find.byKey(Key(AppKeys.workspaceSettings.categoryNameField)), 'Mua sắm');
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.categoryFormSubmitButton)));
    await tester.pumpAndSettle();

    verify(
      categoryRepo.update(
        id: unusedCategory.id,
        name: 'Mua sắm',
        type: CategoryType.expense,
        parentId: null,
        color: null,
      ),
    ).called(1);
    expect(find.text('Mua sắm'), findsOneWidget);
  });

  testWidgets('disables delete for categories with children or transactions and deletes unused category', (
    tester,
  ) async {
    await _setViewport(tester, const Size(1440, 900));
    final ledgerRepo = MockLedgerRepository();
    final categoryRepo = MockCategoryRepository();
    final walletRepo = MockWalletRepository();
    final unusedCategory = Category(
      id: 'cat-unused',
      ledgerId: personalLedger.id,
      name: 'Danh mục tạm',
      type: CategoryType.expense,
      sortOrder: 3,
      isSystem: false,
      isArchived: false,
      createdAt: timestamp,
      updatedAt: timestamp,
      transactionCount: 0,
    );
    when(ledgerRepo.getAll()).thenReturn(TaskEither.right([personalLedger]));
    when(
      categoryRepo.getByLedgerId(personalLedger.id),
    ).thenReturn(TaskEither.right([salaryCategory, bonusSubcategory, unusedCategory]));
    when(walletRepo.getAll()).thenReturn(TaskEither.right([cashWallet]));
    when(categoryRepo.delete(unusedCategory.id)).thenReturn(TaskEither.right(unit));

    await _registerBlocFactory(() => WorkspaceSettingsBloc(ledgerRepo, categoryRepo, walletRepo));

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        theme: light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: WorkspaceSettingsView()),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(WorkspaceSettingsView)));

    final deleteParent = tester.widget<IconButton>(
      find.byKey(Key(AppKeys.workspaceSettings.deleteCategoryButton(salaryCategory.id))),
    );
    expect(deleteParent.onPressed, isNull);
    expect(deleteParent.tooltip, l10n.settings_categories_cannotDeleteHasChildrenTooltip);

    final deleteInUseSub = tester.widget<IconButton>(
      find.byKey(Key(AppKeys.workspaceSettings.deleteCategoryButton(bonusSubcategory.id))),
    );
    expect(deleteInUseSub.onPressed, isNull);
    expect(deleteInUseSub.tooltip, l10n.settings_categories_cannotDeleteInUseTooltip);

    final deleteUnusedButton = find.byKey(Key(AppKeys.workspaceSettings.deleteCategoryButton(unusedCategory.id)));
    expect(tester.widget<IconButton>(deleteUnusedButton).onPressed, isNotNull);

    // Cancel first
    await tester.tap(deleteUnusedButton);
    await tester.pumpAndSettle();
    expect(find.text(l10n.settings_categories_deleteTitle), findsOneWidget);
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.deleteCategoryCancelButton)));
    await tester.pumpAndSettle();
    verifyNever(categoryRepo.delete(unusedCategory.id));

    // Confirm deletion
    await tester.tap(deleteUnusedButton);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.deleteCategoryConfirmButton)));
    await tester.pumpAndSettle();

    verify(categoryRepo.delete(unusedCategory.id)).called(1);
    expect(find.text('Danh mục tạm'), findsNothing);
  });

  testWidgets('allows editing and deleting unused default (isSystem) root and subcategories', (tester) async {
    await _setViewport(tester, const Size(1440, 900));
    final ledgerRepo = MockLedgerRepository();
    final categoryRepo = MockCategoryRepository();
    final walletRepo = MockWalletRepository();
    final defaultRoot = Category(
      id: 'cat-default-root',
      ledgerId: personalLedger.id,
      name: 'Giải trí',
      type: CategoryType.expense,
      sortOrder: 1,
      isSystem: true,
      isArchived: false,
      createdAt: timestamp,
      updatedAt: timestamp,
      transactionCount: 0,
    );
    final defaultSub = Category(
      id: 'cat-default-sub',
      ledgerId: personalLedger.id,
      parentId: defaultRoot.id,
      name: 'Xem phim',
      type: CategoryType.expense,
      sortOrder: 2,
      isSystem: true,
      isArchived: false,
      createdAt: timestamp,
      updatedAt: timestamp,
      transactionCount: 0,
    );
    final updatedDefaultRoot = defaultRoot.copyWith(name: 'Giải trí & Thư giãn');
    when(ledgerRepo.getAll()).thenReturn(TaskEither.right([personalLedger]));
    when(categoryRepo.getByLedgerId(personalLedger.id)).thenReturn(TaskEither.right([defaultRoot, defaultSub]));
    when(walletRepo.getAll()).thenReturn(TaskEither.right([cashWallet]));
    when(
      categoryRepo.update(
        id: defaultRoot.id,
        name: 'Giải trí & Thư giãn',
        type: CategoryType.expense,
        parentId: null,
        color: null,
      ),
    ).thenReturn(TaskEither.right(updatedDefaultRoot));
    when(categoryRepo.delete(defaultSub.id)).thenReturn(TaskEither.right(unit));
    when(categoryRepo.delete(defaultRoot.id)).thenReturn(TaskEither.right(unit));

    await _registerBlocFactory(() => WorkspaceSettingsBloc(ledgerRepo, categoryRepo, walletRepo));

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        theme: light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: WorkspaceSettingsView()),
      ),
    );
    await tester.pumpAndSettle();

    // Edit default root category
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.editCategoryButton(defaultRoot.id))));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(Key(AppKeys.workspaceSettings.categoryNameField)), 'Giải trí & Thư giãn');
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.categoryFormSubmitButton)));
    await tester.pumpAndSettle();

    verify(
      categoryRepo.update(
        id: defaultRoot.id,
        name: 'Giải trí & Thư giãn',
        type: CategoryType.expense,
        parentId: null,
        color: null,
      ),
    ).called(1);
    expect(find.text('Giải trí & Thư giãn'), findsOneWidget);

    // Default root with subcategory shows disabled delete button
    final deleteRootButton = find.byKey(Key(AppKeys.workspaceSettings.deleteCategoryButton(defaultRoot.id)));
    expect(tester.widget<IconButton>(deleteRootButton).onPressed, isNull);

    // Delete default subcategory first
    final deleteSubButton = find.byKey(Key(AppKeys.workspaceSettings.deleteCategoryButton(defaultSub.id)));
    expect(tester.widget<IconButton>(deleteSubButton).onPressed, isNotNull);
    await tester.tap(deleteSubButton);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.deleteCategoryConfirmButton)));
    await tester.pumpAndSettle();

    verify(categoryRepo.delete(defaultSub.id)).called(1);
    expect(find.text('Xem phim'), findsNothing);

    // Default root can now be deleted
    expect(tester.widget<IconButton>(deleteRootButton).onPressed, isNotNull);
    await tester.tap(deleteRootButton);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.deleteCategoryConfirmButton)));
    await tester.pumpAndSettle();

    verify(categoryRepo.delete(defaultRoot.id)).called(1);
    expect(find.text('Giải trí & Thư giãn'), findsNothing);
  });

  testWidgets('shows localized snackbar when category operation fails with in-use error', (tester) async {
    await _setViewport(tester, const Size(1440, 900));
    final ledgerRepo = MockLedgerRepository();
    final categoryRepo = MockCategoryRepository();
    final walletRepo = MockWalletRepository();
    final unusedCategory = Category(
      id: 'cat-unused',
      ledgerId: personalLedger.id,
      name: 'Danh mục tạm',
      type: CategoryType.expense,
      sortOrder: 3,
      isSystem: false,
      isArchived: false,
      createdAt: timestamp,
      updatedAt: timestamp,
      transactionCount: 0,
    );
    when(ledgerRepo.getAll()).thenReturn(TaskEither.right([personalLedger]));
    when(categoryRepo.getByLedgerId(personalLedger.id)).thenReturn(TaskEither.right([unusedCategory]));
    when(walletRepo.getAll()).thenReturn(TaskEither.right([cashWallet]));
    when(categoryRepo.delete(unusedCategory.id)).thenReturn(TaskEither.left(const CategoryInUseFailure()));

    await _registerBlocFactory(() => WorkspaceSettingsBloc(ledgerRepo, categoryRepo, walletRepo));

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        theme: light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: WorkspaceSettingsView()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.deleteCategoryButton(unusedCategory.id))));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.deleteCategoryConfirmButton)));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(WorkspaceSettingsView)));
    expect(find.text(l10n.settings_categories_error_inUse), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('allows selecting another ledger when creating a category and loads its parent options', (tester) async {
    await _setViewport(tester, const Size(1440, 900));
    final ledgerRepo = MockLedgerRepository();
    final categoryRepo = MockCategoryRepository();
    final walletRepo = MockWalletRepository();
    final workLedger = Ledger(
      id: 'ledger-2',
      ownerId: 'uid-123',
      name: 'Công việc',
      baseCurrencyCode: 'USD',
      createdAt: timestamp,
      updatedAt: timestamp,
    );
    final workRootCategory = Category(
      id: 'cat-work-ops',
      ledgerId: workLedger.id,
      name: 'Vận hành',
      type: CategoryType.expense,
      sortOrder: 1,
      isSystem: false,
      isArchived: false,
      createdAt: timestamp,
      updatedAt: timestamp,
    );
    final createdWorkSub = Category(
      id: 'cat-work-hosting',
      ledgerId: workLedger.id,
      parentId: workRootCategory.id,
      name: 'Máy chủ',
      type: CategoryType.expense,
      sortOrder: 2,
      isSystem: false,
      isArchived: false,
      createdAt: timestamp,
      updatedAt: timestamp,
    );
    when(ledgerRepo.getAll()).thenReturn(TaskEither.right([personalLedger, workLedger]));
    when(categoryRepo.getByLedgerId(personalLedger.id)).thenReturn(TaskEither.right([foodCategory]));
    when(walletRepo.getAll()).thenReturn(TaskEither.right([cashWallet]));
    when(categoryRepo.getByLedgerId(workLedger.id)).thenReturn(TaskEither.right([workRootCategory]));
    when(
      categoryRepo.create(
        ledgerId: workLedger.id,
        name: 'Máy chủ',
        type: CategoryType.expense,
        parentId: workRootCategory.id,
        color: null,
        sortOrder: 2,
      ),
    ).thenReturn(TaskEither.right(createdWorkSub));

    await _registerBlocFactory(() => WorkspaceSettingsBloc(ledgerRepo, categoryRepo, walletRepo));

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        theme: light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: WorkspaceSettingsView()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.createCategoryButton)));
    await tester.pumpAndSettle();

    // Switch ledger to Công việc inside the dialog
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.categoryLedgerField)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Công việc').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(Key(AppKeys.workspaceSettings.categoryNameField)), 'Máy chủ');
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.categoryParentField)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vận hành').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.categoryFormSubmitButton)));
    await tester.pumpAndSettle();

    verify(
      categoryRepo.create(
        ledgerId: workLedger.id,
        name: 'Máy chủ',
        type: CategoryType.expense,
        parentId: workRootCategory.id,
        color: null,
        sortOrder: 2,
      ),
    ).called(1);
    expect(find.text('Máy chủ'), findsOneWidget);
  });

  testWidgets('switches active ledger categories via ledger pills and displays category counts', (tester) async {
    await _setViewport(tester, const Size(1440, 900));
    final ledgerRepo = MockLedgerRepository();
    final categoryRepo = MockCategoryRepository();
    final walletRepo = MockWalletRepository();
    final personalWithCount = personalLedger.copyWith(categoryCount: 15);
    final loveLedger = Ledger(
      id: 'ledger-love',
      ownerId: 'uid-123',
      name: 'Yêu đương',
      baseCurrencyCode: 'VND',
      createdAt: timestamp,
      updatedAt: timestamp,
      categoryCount: 12,
    );
    final loveCategory = Category(
      id: 'cat-love-date',
      ledgerId: loveLedger.id,
      name: 'Hẹn hò',
      type: CategoryType.expense,
      sortOrder: 1,
      isSystem: false,
      isArchived: false,
      createdAt: timestamp,
      updatedAt: timestamp,
    );
    when(ledgerRepo.getAll()).thenReturn(TaskEither.right([personalWithCount, loveLedger]));
    when(categoryRepo.getByLedgerId(personalWithCount.id)).thenReturn(TaskEither.right([foodCategory]));
    when(walletRepo.getAll()).thenReturn(TaskEither.right([cashWallet]));
    when(categoryRepo.getByLedgerId(loveLedger.id)).thenReturn(TaskEither.right([loveCategory]));

    await _registerBlocFactory(() => WorkspaceSettingsBloc(ledgerRepo, categoryRepo, walletRepo));

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        theme: light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: WorkspaceSettingsView()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('15 danh mục'), findsOneWidget);
    expect(find.text('12 danh mục'), findsOneWidget);
    expect(find.text('(15)'), findsOneWidget);
    expect(find.text('(12)'), findsOneWidget);
    expect(find.text('Ăn uống'), findsOneWidget);
    expect(find.text('Hẹn hò'), findsNothing);

    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.categoryLedgerTab(loveLedger.id))));
    await tester.pumpAndSettle();

    verify(categoryRepo.getByLedgerId(loveLedger.id)).called(1);
    expect(find.text('Hẹn hò'), findsOneWidget);
    expect(find.text('Ăn uống'), findsNothing);
  });

  testWidgets('creates, edits, and deletes a wallet from SettingsWalletsCard dialogs', (tester) async {
    await _setViewport(tester, const Size(1440, 900));
    final ledgerRepo = MockLedgerRepository();
    final categoryRepo = MockCategoryRepository();
    final walletRepo = MockWalletRepository();
    final createdWallet = Wallet(
      id: 'wallet-2',
      ownerId: 'uid-123',
      name: 'Vietcombank',
      type: WalletType.cash,
      currencyCode: 'VND',
      openingBalanceMinor: 2500000,
      currentBalanceMinor: 2500000,
      sortOrder: 2,
      isArchived: false,
      createdAt: timestamp,
      updatedAt: timestamp,
      icon: 'banknote',
    );
    final updatedWallet = createdWallet.copyWith(
      name: 'VCB Chính',
      openingBalanceMinor: 3000000,
      currentBalanceMinor: 3000000,
    );

    when(ledgerRepo.getAll()).thenReturn(TaskEither.right([personalLedger]));
    when(categoryRepo.getByLedgerId(personalLedger.id)).thenReturn(TaskEither.right([foodCategory]));
    when(walletRepo.getAll()).thenReturn(TaskEither.right([cashWallet]));
    when(
      walletRepo.create(
        name: 'Vietcombank',
        type: WalletType.cash,
        currencyCode: 'VND',
        openingBalanceMinor: 2500000,
        icon: 'banknote',
        sortOrder: 2,
      ),
    ).thenReturn(TaskEither.right(createdWallet));
    when(
      walletRepo.update(
        id: createdWallet.id,
        name: 'VCB Chính',
        type: WalletType.cash,
        currencyCode: 'VND',
        openingBalanceMinor: 3000000,
        icon: 'banknote',
      ),
    ).thenReturn(TaskEither.right(updatedWallet));
    when(walletRepo.delete(createdWallet.id)).thenReturn(TaskEither.right(unit));

    await _registerBlocFactory(() => WorkspaceSettingsBloc(ledgerRepo, categoryRepo, walletRepo));

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        theme: light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: WorkspaceSettingsView()),
      ),
    );
    await tester.pumpAndSettle();

    // Create wallet
    final createButton = find.byKey(Key(AppKeys.workspaceSettings.createWalletButton));
    await tester.ensureVisible(createButton);
    await tester.tap(createButton);
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(Key(AppKeys.workspaceSettings.walletNameField)), 'Vietcombank');
    await tester.enterText(find.byKey(Key(AppKeys.workspaceSettings.walletOpeningBalanceField)), '2.500.000');
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.walletFormSubmitButton)));
    await tester.pumpAndSettle();

    expect(find.text('Vietcombank'), findsOneWidget);
    expect(find.text('2.500.000 ₫'), findsOneWidget);

    // Edit wallet
    final editButton = find.byKey(Key(AppKeys.workspaceSettings.editWalletButton(createdWallet.id)));
    await tester.ensureVisible(editButton);
    await tester.tap(editButton);
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(Key(AppKeys.workspaceSettings.walletNameField)), 'VCB Chính');
    await tester.enterText(find.byKey(Key(AppKeys.workspaceSettings.walletOpeningBalanceField)), '3000000');
    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.walletFormSubmitButton)));
    await tester.pumpAndSettle();

    expect(find.text('VCB Chính'), findsOneWidget);
    expect(find.text('3.000.000 ₫'), findsOneWidget);

    // Delete wallet
    final deleteButton = find.byKey(Key(AppKeys.workspaceSettings.deleteWalletButton(createdWallet.id)));
    await tester.ensureVisible(deleteButton);
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key(AppKeys.workspaceSettings.deleteWalletConfirmButton)));
    await tester.pumpAndSettle();

    verify(walletRepo.delete(createdWallet.id)).called(1);
    expect(find.text('VCB Chính'), findsNothing);
  });

  testWidgets('disables wallet deletion and locks currency when wallet has transactions', (tester) async {
    await _setViewport(tester, const Size(1440, 900));
    final ledgerRepo = MockLedgerRepository();
    final categoryRepo = MockCategoryRepository();
    final walletRepo = MockWalletRepository();
    final usedWallet = cashWallet.copyWith(transactionCount: 5);

    when(ledgerRepo.getAll()).thenReturn(TaskEither.right([personalLedger]));
    when(categoryRepo.getByLedgerId(personalLedger.id)).thenReturn(TaskEither.right([foodCategory]));
    when(walletRepo.getAll()).thenReturn(TaskEither.right([usedWallet]));

    await _registerBlocFactory(() => WorkspaceSettingsBloc(ledgerRepo, categoryRepo, walletRepo));

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        theme: light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: WorkspaceSettingsView()),
      ),
    );
    await tester.pumpAndSettle();

    final deleteButton = tester.widget<IconButton>(
      find.byKey(Key(AppKeys.workspaceSettings.deleteWalletButton(usedWallet.id))),
    );
    expect(deleteButton.onPressed, isNull);

    final editButton = find.byKey(Key(AppKeys.workspaceSettings.editWalletButton(usedWallet.id)));
    await tester.ensureVisible(editButton);
    await tester.tap(editButton);
    await tester.pumpAndSettle();

    expect(find.text('Không thể đổi đơn vị tiền tệ sau khi ví đã có giao dịch.'), findsOneWidget);
  });
}

Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Future<void> _registerBlocFactory(WorkspaceSettingsBloc Function() factory) async {
  if (getIt.isRegistered<WorkspaceSettingsBloc>()) {
    await getIt.unregister<WorkspaceSettingsBloc>();
  }
  getIt.registerFactory<WorkspaceSettingsBloc>(factory);
  addTearDown(() async {
    if (getIt.isRegistered<WorkspaceSettingsBloc>()) {
      await getIt.unregister<WorkspaceSettingsBloc>();
    }
  });
}
