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
      'renders ledgers, categories, and wallets with disabled CRUD controls at ${size.width}x${size.height}',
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
        expect(createLedger.onPressed, isNull);
        expect(createCategory.onPressed, isNull);
        expect(createWallet.onPressed, isNull);

        for (final iconButton in tester.widgetList<IconButton>(find.byType(IconButton))) {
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
