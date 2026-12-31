import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

export 'mock_setup.mocks.dart';

/// Registers fallback values used while Mockito matches unstubbed calls.
///
/// Call with `setUpAll(setUpTestMocks)`. Create fresh mock instances in each
/// test's `setUp` and explicitly stub the operations exercised by that test.
@GenerateNiceMocks([
  MockSpec<SessionRepository>(),
  MockSpec<UserRepository>(),
  MockSpec<LedgerRepository>(),
  MockSpec<CategoryRepository>(),
  MockSpec<WalletRepository>(),
  MockSpec<TransactionRepository>(),
  MockSpec<ContactRepository>(),
  MockSpec<DebtRepository>(),
  MockSpec<ReminderRepository>(),
])
void setUpTestMocks() {
  _registerTask<SessionFailure, Unit>(const SessionDefaultFailure());
  _registerTask<SessionFailure, Session>(const SessionDefaultFailure());
  _registerTask<SessionFailure, Session?>(const SessionDefaultFailure());
  _registerTask<UserFailure, User>(const UserUnknownFailure());
  _registerTask<LedgerFailure, String>(const LedgerDefaultFailure());
  _registerTask<LedgerFailure, Unit>(const LedgerDefaultFailure());
  _registerTask<LedgerFailure, Ledger>(const LedgerDefaultFailure());
  _registerTask<LedgerFailure, List<Ledger>>(const LedgerDefaultFailure());
  _registerTask<CategoryFailure, Unit>(const CategoryDefaultFailure());
  _registerTask<CategoryFailure, Category>(const CategoryDefaultFailure());
  _registerTask<CategoryFailure, List<Category>>(const CategoryDefaultFailure());
  _registerTask<WalletFailure, Unit>(const WalletDefaultFailure());
  _registerTask<WalletFailure, Wallet>(const WalletDefaultFailure());
  _registerTask<WalletFailure, List<Wallet>>(const WalletDefaultFailure());
  _registerTask<TransactionFailure, Unit>(const TransactionDefaultFailure());
  _registerTask<TransactionFailure, int>(const TransactionDefaultFailure());
  _registerTask<TransactionFailure, Transaction>(const TransactionDefaultFailure());
  _registerTask<TransactionFailure, List<Transaction>>(const TransactionDefaultFailure());
  _registerTask<TransactionFailure, List<SplitExpenseParticipant>>(const TransactionDefaultFailure());
  _registerTask<ContactFailure, Unit>(const ContactDefaultFailure());
  _registerTask<ContactFailure, Contact>(const ContactDefaultFailure());
  _registerTask<ContactFailure, List<Contact>>(const ContactDefaultFailure());
  _registerTask<DebtFailure, Unit>(const DebtDefaultFailure());
  _registerTask<DebtFailure, Debt>(const DebtDefaultFailure());
  _registerTask<DebtFailure, List<Debt>>(const DebtDefaultFailure());
  _registerTask<ReminderFailure, Unit>(const ReminderDefaultFailure());
  _registerTask<ReminderFailure, Reminder>(const ReminderDefaultFailure());
  _registerTask<ReminderFailure, List<Reminder>>(const ReminderDefaultFailure());
  provideDummyBuilder<Stream<Either<SessionFailure, SessionStatus>>>((_, _) => const Stream.empty());
}

/// Supplies a lazy failure only for Mockito's dummy return-value machinery.
void _registerTask<F extends BaseFailure, T>(F failure) {
  provideDummyBuilder<TaskEither<F, T>>((_, _) => TaskEither.left(failure));
}
