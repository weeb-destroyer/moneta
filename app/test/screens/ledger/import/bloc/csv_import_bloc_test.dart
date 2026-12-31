import 'package:app/base/base.dart';
import 'package:app/screens/ledger/import/bloc/csv_import_bloc.dart';
import 'package:app/screens/ledger/import/models/models.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mockito/mockito.dart';

import '../../../../support/mock_setup.dart';

void main() {
  setUpAll(setUpTestMocks);

  late MockLedgerRepository ledgerRepo;
  late MockWalletRepository walletRepo;
  late MockCategoryRepository categoryRepo;
  late MockContactRepository contactRepo;
  late MockTransactionRepository transactionRepo;

  final timestamp = DateTime.utc(2026, 12, 20, 9);

  final ledgerPersonal = Ledger(
    id: 'ledger-1',
    ownerId: 'uid-1',
    name: 'Sổ cá nhân',
    baseCurrencyCode: 'VND',
    createdAt: timestamp,
    updatedAt: timestamp,
  );
  final walletCash = Wallet(
    id: 'wallet-1',
    ownerId: 'uid-1',
    name: 'Tiền mặt',
    type: WalletType.cash,
    currencyCode: 'VND',
    openingBalanceMinor: 0,
    currentBalanceMinor: 0,
    sortOrder: 1,
    isArchived: false,
    createdAt: timestamp,
    updatedAt: timestamp,
  );
  final catFood = Category(
    id: 'cat-food',
    ledgerId: 'ledger-1',
    name: 'Ăn uống',
    type: CategoryType.expense,
    sortOrder: 1,
    isSystem: false,
    isArchived: false,
    createdAt: timestamp,
    updatedAt: timestamp,
  );
  final catOtherExpense = Category(
    id: 'cat-other-exp',
    ledgerId: 'ledger-1',
    name: 'Khác',
    type: CategoryType.expense,
    sortOrder: 99,
    isSystem: true,
    isArchived: false,
    createdAt: timestamp,
    updatedAt: timestamp,
  );
  final contactAn = Contact(
    id: 'contact-1',
    ownerId: 'uid-1',
    name: 'An',
    isArchived: false,
    createdAt: timestamp,
    updatedAt: timestamp,
  );

  CsvImportBloc buildBloc() => CsvImportBloc(ledgerRepo, walletRepo, categoryRepo, contactRepo, transactionRepo);

  setUp(() {
    ledgerRepo = MockLedgerRepository();
    walletRepo = MockWalletRepository();
    categoryRepo = MockCategoryRepository();
    contactRepo = MockContactRepository();
    transactionRepo = MockTransactionRepository();
  });

  group('CsvImportBloc', () {
    blocTest<CsvImportBloc, CsvImportState>(
      'moves directly to preview when all CSV entities match existing Moneta records and imports cleanly',
      setUp: () {
        when(transactionRepo.importTransactions(any)).thenAnswer((_) => TaskEither.right(1));
      },
      build: buildBloc,
      act: (bloc) async {
        bloc
          ..add(
            CsvImportEvent.started(
              ledgers: [ledgerPersonal],
              wallets: [walletCash],
              categories: [catFood, catOtherExpense],
              contacts: [contactAn],
              defaultLedgerId: ledgerPersonal.id,
            ),
          )
          ..add(
            const CsvImportEvent.fileLoaded(
              fileName: 'dec.csv',
              content:
                  'ngày,số tiền,nội dung,danh mục,danh mục con,sổ cái,người gắn kèm,ví,ghi chú\n'
                  '31/12/2026,-150000,Ăn trưa,Ăn uống,,Sổ cá nhân,An,Tiền mặt,Ghi chú\n',
            ),
          )
          ..add(const CsvImportEvent.importConfirmed());
      },
      verify: (bloc) {
        expect(bloc.state.status, AppStatus.success);
        expect(bloc.state.step, CsvImportStep.completed);
        expect(bloc.state.importedCount, 1);
        expect(bloc.state.createdEntitiesCount, 0);
        verify(transactionRepo.importTransactions(any)).called(1);
      },
    );

    blocTest<CsvImportBloc, CsvImportState>(
      'creates new entities when user keeps createNew and maps existing when user chooses mapExisting',
      setUp: () {
        when(
          walletRepo.create(name: 'Ví MoMo', type: WalletType.cash, currencyCode: 'VND', openingBalanceMinor: 0),
        ).thenAnswer(
          (_) => TaskEither.right(
            Wallet(
              id: 'wallet-momo',
              ownerId: 'uid-1',
              name: 'Ví MoMo',
              type: WalletType.cash,
              currencyCode: 'VND',
              openingBalanceMinor: 0,
              currentBalanceMinor: 0,
              sortOrder: 2,
              isArchived: false,
              createdAt: timestamp,
              updatedAt: timestamp,
            ),
          ),
        );
        when(transactionRepo.importTransactions(any)).thenAnswer((_) => TaskEither.right(1));
      },
      build: buildBloc,
      act: (bloc) async {
        bloc
          ..add(
            CsvImportEvent.started(
              ledgers: [ledgerPersonal],
              wallets: [walletCash],
              categories: [catFood, catOtherExpense],
              contacts: [contactAn],
              defaultLedgerId: ledgerPersonal.id,
            ),
          )
          ..add(
            const CsvImportEvent.fileLoaded(
              fileName: 'mixed.csv',
              content:
                  'ngày,số tiền,nội dung,danh mục,danh mục con,sổ cái,người gắn kèm,ví,ghi chú\n'
                  '31/12/2026,-50000,Trà sữa,Đồ uống,,Sổ cá nhân,,Ví MoMo,\n',
            ),
          )
          ..add(
            const CsvImportEvent.categoryResolutionChanged(
              key: 'ledger-1|expense|đồ uống',
              resolution: CsvEntityResolution(mode: CsvEntityResolutionMode.mapExisting, existingId: 'cat-food'),
            ),
          )
          ..add(const CsvImportEvent.stepChanged(CsvImportStep.preview))
          ..add(const CsvImportEvent.importConfirmed());
      },
      verify: (bloc) {
        expect(bloc.state.status, AppStatus.success);
        expect(bloc.state.step, CsvImportStep.completed);
        expect(bloc.state.createdEntitiesCount, 1);
        final captured =
            verify(transactionRepo.importTransactions(captureAny)).captured.single as List<TransactionImportItem>;
        expect(captured, hasLength(1));
        expect(captured.first.walletId, 'wallet-momo');
        expect(captured.first.categoryId, 'cat-food');
      },
    );

    blocTest<CsvImportBloc, CsvImportState>(
      'emits failure with mapped AppError when bulk import RPC fails and clears stale error on retry',
      setUp: () {
        var attempt = 0;
        when(transactionRepo.importTransactions(any)).thenAnswer((_) {
          attempt++;
          if (attempt == 1) {
            return TaskEither.left(const TransactionDefaultFailure(type: FailureType.network));
          }
          return TaskEither.right(1);
        });
      },
      build: buildBloc,
      act: (bloc) async {
        bloc
          ..add(
            CsvImportEvent.started(
              ledgers: [ledgerPersonal],
              wallets: [walletCash],
              categories: [catFood, catOtherExpense],
              contacts: [contactAn],
              defaultLedgerId: ledgerPersonal.id,
            ),
          )
          ..add(
            const CsvImportEvent.fileLoaded(
              fileName: 'retry.csv',
              content:
                  'ngày,số tiền,nội dung,danh mục,danh mục con,sổ cái,người gắn kèm,ví,ghi chú\n'
                  '31/12/2026,-50000,Cà phê,Ăn uống,,Sổ cá nhân,,Tiền mặt,\n',
            ),
          )
          ..add(const CsvImportEvent.importConfirmed())
          ..add(const CsvImportEvent.importConfirmed());
      },
      verify: (bloc) {
        expect(bloc.state.status, AppStatus.success);
        expect(bloc.state.error, isNull);
        expect(bloc.state.importedCount, 1);
        verify(transactionRepo.importTransactions(any)).called(2);
      },
    );

    blocTest<CsvImportBloc, CsvImportState>(
      'resolvePreviewRows reflects mapped entities, new badges, skipped contacts/subcategories, and defaults',
      build: buildBloc,
      act: (bloc) {
        bloc
          ..add(
            CsvImportEvent.started(
              ledgers: [ledgerPersonal],
              wallets: [walletCash],
              categories: [catFood, catOtherExpense],
              contacts: [contactAn],
              defaultLedgerId: ledgerPersonal.id,
            ),
          )
          ..add(
            const CsvImportEvent.fileLoaded(
              fileName: 'preview.csv',
              content:
                  'ngày,số tiền,nội dung,danh mục,danh mục con,sổ cái,người gắn kèm,ví,ghi chú\n'
                  '26/02/2026;-30000;Mỳ xào;Sinh hoạt;Ăn ngoài;Cá nhân;Bình;Momo;\n'
                  '26/02/2026;-10000;Mua nước;;;;;;\n',
            ),
          )
          ..add(
            const CsvImportEvent.ledgerResolutionChanged(
              key: 'cá nhân',
              resolution: CsvEntityResolution(mode: CsvEntityResolutionMode.mapExisting, existingId: 'ledger-1'),
            ),
          )
          ..add(
            const CsvImportEvent.categoryResolutionChanged(
              key: 'ledger-1|expense|sinh hoạt',
              resolution: CsvEntityResolution(mode: CsvEntityResolutionMode.mapExisting, existingId: 'cat-food'),
            ),
          )
          ..add(
            const CsvImportEvent.subcategoryResolutionChanged(
              key: 'ledger-1|expense|sinh hoạt|ăn ngoài',
              resolution: CsvEntityResolution(mode: CsvEntityResolutionMode.skip),
            ),
          )
          ..add(
            const CsvImportEvent.contactResolutionChanged(
              key: 'bình',
              resolution: CsvEntityResolution(mode: CsvEntityResolutionMode.skip),
            ),
          );
      },
      verify: (bloc) {
        final preview = bloc.state.resolvePreviewRows(limit: 50, fallbackCategoryLabel: 'Khác');
        expect(preview, hasLength(2));

        final row1 = preview[0];
        expect(row1.ledgerName, 'Sổ cá nhân');
        expect(row1.isNewLedger, isFalse);
        expect(row1.walletName, 'Momo');
        expect(row1.isNewWallet, isTrue);
        expect(row1.categoryName, 'Ăn uống');
        expect(row1.isNewCategory, isFalse);
        expect(row1.subcategoryName, isNull);
        expect(row1.contacts, isEmpty);

        final row2 = preview[1];
        expect(row2.ledgerName, 'Sổ cá nhân');
        expect(row2.walletName, 'Tiền mặt');
        expect(row2.categoryName, 'Khác');
      },
    );
  });
}
