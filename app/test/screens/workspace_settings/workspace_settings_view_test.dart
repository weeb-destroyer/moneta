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
    ledgerId: 'ledger-1',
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
      'renders ledgers with enabled create/edit/duplicate controls while other CRUD stays disabled at ${size.width}x${size.height}',
      (tester) async {
        await _setViewport(tester, size);
        final ledgerRepo = MockLedgerRepository();
        final categoryRepo = MockCategoryRepository();
        final walletRepo = MockWalletRepository();
        when(ledgerRepo.getAll()).thenReturn(TaskEither.right([personalLedger]));
        when(
          categoryRepo.getByLedgerId(personalLedger.id),
        ).thenReturn(TaskEither.right([salaryCategory, bonusSubcategory, foodCategory]));
        when(walletRepo.getByLedgerId(personalLedger.id)).thenReturn(TaskEither.right([cashWallet]));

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

        expect(find.text('Cá nhân'), findsOneWidget);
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
        expect(createCategory.onPressed, isNull);
        expect(createWallet.onPressed, isNull);

        final editLedger = tester.widget<IconButton>(
          find.byKey(Key(AppKeys.workspaceSettings.editLedgerButton(personalLedger.id))),
        );
        final duplicateLedger = tester.widget<IconButton>(
          find.byKey(Key(AppKeys.workspaceSettings.duplicateLedgerButton(personalLedger.id))),
        );
        expect(editLedger.onPressed, isNotNull);
        expect(duplicateLedger.onPressed, isNotNull);

        // Other icon buttons (ledger delete, category/wallet edit/delete) remain disabled.
        final editKey = Key(AppKeys.workspaceSettings.editLedgerButton(personalLedger.id));
        final duplicateKey = Key(AppKeys.workspaceSettings.duplicateLedgerButton(personalLedger.id));
        for (final iconButton in tester.widgetList<IconButton>(find.byType(IconButton))) {
          if (iconButton.key == editKey || iconButton.key == duplicateKey) continue;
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
    when(walletRepo.getByLedgerId(personalLedger.id)).thenReturn(TaskEither.right([cashWallet]));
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
    expect(find.text('Du lịch'), findsOneWidget);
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
    when(walletRepo.getByLedgerId(personalLedger.id)).thenReturn(TaskEither.right([cashWallet]));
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
    expect(find.text('Cá nhân Mới'), findsOneWidget);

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
    when(walletRepo.getByLedgerId(personalLedger.id)).thenReturn(TaskEither.right([cashWallet]));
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
    expect(find.text('Cá nhân (Bản sao)'), findsOneWidget);
  });

  testWidgets('shows localized snackbar when base currency is locked error occurs', (tester) async {
    await _setViewport(tester, const Size(1440, 900));
    final ledgerRepo = MockLedgerRepository();
    final categoryRepo = MockCategoryRepository();
    final walletRepo = MockWalletRepository();
    when(ledgerRepo.getAll()).thenReturn(TaskEither.right([personalLedger]));
    when(categoryRepo.getByLedgerId(personalLedger.id)).thenReturn(TaskEither.right([foodCategory]));
    when(walletRepo.getByLedgerId(personalLedger.id)).thenReturn(TaskEither.right([cashWallet]));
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
    when(walletRepo.getByLedgerId(personalLedger.id)).thenReturn(TaskEither.right([cashWallet]));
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
    when(walletRepo.getByLedgerId(personalLedger.id)).thenReturn(TaskEither.right([cashWallet]));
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
    when(walletRepo.getByLedgerId(personalLedger.id)).thenReturn(TaskEither.right([cashWallet]));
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
