import 'package:app/constants/constants.dart';
import 'package:app/di/injection.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/layout/layout.dart';
import 'package:app/screens/reminders/bloc/reminders_bloc.dart';
import 'package:app/screens/reminders/reminders_view.dart';
import 'package:domain/domain.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mockito/mockito.dart';

import '../../support/mock_setup.dart';

void main() {
  setUpAll(setUpTestMocks);

  late MockReminderRepository reminderRepo;

  setUp(() async {
    await getIt.reset();
    reminderRepo = MockReminderRepository();
    getIt.registerFactory<RemindersBloc>(() => RemindersBloc(reminderRepo));
  });

  tearDown(() async {
    await getIt.reset();
  });

  Widget buildApp() {
    return MaterialApp(
      theme: light(),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: RemindersView()),
    );
  }

  testWidgets('renders grouped reminders and toggles completion status', (tester) async {
    final now = DateTime.now();
    final upcoming = Reminder(
      id: 'rem-1',
      ownerId: 'uid-1',
      transactionId: 'tx-1',
      title: 'Netflix subscription',
      remindAt: now.add(const Duration(days: 3)),
      status: ReminderStatus.pending,
      createdAt: now,
      updatedAt: now,
      transactionAmountMinor: 260000,
      transactionCurrencyCode: 'VND',
    );

    when(reminderRepo.getAll()).thenReturn(TaskEither.right([upcoming]));
    when(
      reminderRepo.setStatus(id: upcoming.id, status: ReminderStatus.completed),
    ).thenReturn(TaskEither.right(upcoming.copyWith(status: ReminderStatus.completed, completedAt: now)));

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.byKey(Key(AppKeys.reminders.reminderRow(upcoming.id))), findsOneWidget);
    expect(find.text('Netflix subscription'), findsOneWidget);

    await tester.tap(find.byKey(Key(AppKeys.reminders.toggleCompleteButton(upcoming.id))));
    await tester.pumpAndSettle();

    verify(reminderRepo.setStatus(id: upcoming.id, status: ReminderStatus.completed)).called(1);
    expect(find.byKey(Key(AppKeys.reminders.reminderRow(upcoming.id))), findsNothing);

    await tester.tap(find.byKey(Key(AppKeys.reminders.filterCompleted)));
    await tester.pumpAndSettle();

    expect(find.byKey(Key(AppKeys.reminders.reminderRow(upcoming.id))), findsOneWidget);
  });

  testWidgets('shows shared localized network error snackbar via BlocErrorListener', (tester) async {
    when(reminderRepo.getAll()).thenReturn(TaskEither.left(const ReminderDefaultFailure(type: FailureType.network)));

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(RemindersView)));
    expect(find.text(l10n.common_error_network), findsOneWidget);
  });
}
