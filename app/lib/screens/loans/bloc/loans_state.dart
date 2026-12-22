part of 'loans_bloc.dart';

/// Asynchronous operation currently executing in [LoansBloc].
enum LoansOperation {
  /// Initial loading of contacts, debts, ledgers, wallets, and categories.
  load,

  /// Creating a new counterparty contact inline.
  createContact,

  /// Creating a new debt (and optional originating cash-flow transaction).
  createDebt,

  /// Updating editable debt metadata.
  updateDebt,

  /// Deleting a debt and reversing linked transactions.
  deleteDebt,

  /// Recording a settlement repayment or collection (with optional interest).
  recordSettlement,

  /// Deleting a settlement and reversing its balance and transaction impact.
  deleteSettlement,
}

/// Immutable state for the Loans & Debts screen.
@freezed
abstract class LoansState with _$LoansState, AppStatusMixin {
  const LoansState._();

  /// Creates the loans screen state.
  const factory LoansState({
    /// Current lifecycle status for asynchronous operations.
    @Default(AppStatus.initial) AppStatus status,

    /// Most recent asynchronous operation executed by [LoansBloc].
    LoansOperation? activeOperation,

    /// Presentation error mapped from the most recent failed operation.
    AppError? error,

    /// Active counterparty contacts owned by the user.
    @Default(<Contact>[]) List<Contact> contacts,

    /// All tracked debts owned by the user with nested settlements.
    @Default(<Debt>[]) List<Debt> debts,

    /// Ledgers owned by the user (used when recording wallet cash-flow transactions).
    @Default(<Ledger>[]) List<Ledger> ledgers,

    /// Active wallets owned by the user.
    @Default(<Wallet>[]) List<Wallet> wallets,

    /// Active categories across all ledgers (used when choosing an interest category).
    @Default(<Category>[]) List<Category> categories,

    /// Active view mode switching between flat debt rows and contact grouping.
    @Default(LoansViewMode.byDebt) LoansViewMode viewMode,

    /// Active direction/status filter tab.
    @Default(LoansFilter.all) LoansFilter filter,

    /// Optional contact identifier filtering visible debts.
    String? selectedContactId,
  }) = _LoansState;

  /// Active contacts indexed by ID.
  Map<String, Contact> get contactById => {for (final contact in contacts) contact.id: contact};

  /// All debts that are not yet fully settled.
  List<Debt> get openDebts => debts.where((debt) => debt.status != DebtStatus.settled).toList(growable: false);

  /// Distinct currency codes among currently open debts.
  Set<String> get openCurrencyCodes => {for (final debt in openDebts) debt.currencyCode.toUpperCase()};

  /// Whether open debts span more than one currency (hiding combined KPI totals).
  bool get hasMixedCurrencies => openCurrencyCodes.length > 1;

  /// Shared currency code for the KPI summary strip, or `null` when open debts mix currencies.
  String? get summaryCurrencyCode {
    if (openCurrencyCodes.isEmpty) {
      return ledgers.isNotEmpty ? ledgers.first.baseCurrencyCode.toUpperCase() : 'VND';
    }
    if (openCurrencyCodes.length == 1) {
      return openCurrencyCodes.first;
    }
    return null;
  }

  /// Sum of remaining receivable principal across open debts (valid when [summaryCurrencyCode] != `null`).
  int get totalReceivableMinor => openDebts
      .where((debt) => debt.direction == DebtDirection.receivable)
      .fold(0, (total, debt) => total + debt.remainingMinor);

  /// Sum of remaining payable principal across open debts (valid when [summaryCurrencyCode] != `null`).
  int get totalPayableMinor => openDebts
      .where((debt) => debt.direction == DebtDirection.payable)
      .fold(0, (total, debt) => total + debt.remainingMinor);

  /// Net balance (`receivable - payable`) across open debts.
  int get netMinor => totalReceivableMinor - totalPayableMinor;

  /// Debts matching [filter] and [selectedContactId], sorted with overdue/upcoming open items first.
  List<Debt> get filteredDebts {
    final items = debts.where((debt) {
      if (selectedContactId != null && debt.contactId != selectedContactId) {
        return false;
      }
      return switch (filter) {
        LoansFilter.all => true,
        LoansFilter.receivable => debt.direction == DebtDirection.receivable && debt.status != DebtStatus.settled,
        LoansFilter.payable => debt.direction == DebtDirection.payable && debt.status != DebtStatus.settled,
        LoansFilter.settled => debt.status == DebtStatus.settled,
      };
    }).toList();

    items.sort((a, b) {
      final aSettled = a.status == DebtStatus.settled ? 1 : 0;
      final bSettled = b.status == DebtStatus.settled ? 1 : 0;
      if (aSettled != bSettled) return aSettled.compareTo(bSettled);

      final aDue = a.dueAt;
      final bDue = b.dueAt;
      if (aDue != null && bDue != null) {
        final dueCompare = aDue.compareTo(bDue);
        if (dueCompare != 0) return dueCompare;
      } else if (aDue != null) {
        return -1;
      } else if (bDue != null) {
        return 1;
      }

      final issuedCompare = b.issuedAt.compareTo(a.issuedAt);
      if (issuedCompare != 0) return issuedCompare;
      return b.id.compareTo(a.id);
    });

    return items;
  }

  /// Filtered debts grouped by contact with per-currency open receivable/payable/net totals.
  List<ContactDebtSummaryViewModel> get contactSummaries {
    final map = <String, List<Debt>>{};
    for (final debt in filteredDebts) {
      (map[debt.contactId] ??= <Debt>[]).add(debt);
    }

    final contactsLookup = contactById;
    final summaries = <ContactDebtSummaryViewModel>[];

    for (final entry in map.entries) {
      final contactDebts = entry.value;
      final receivableByCurrency = <String, int>{};
      final payableByCurrency = <String, int>{};
      var openCount = 0;

      for (final debt in contactDebts) {
        if (debt.status == DebtStatus.settled) continue;
        openCount++;
        final currency = debt.currencyCode.toUpperCase();
        if (debt.direction == DebtDirection.receivable) {
          receivableByCurrency[currency] = (receivableByCurrency[currency] ?? 0) + debt.remainingMinor;
        } else {
          payableByCurrency[currency] = (payableByCurrency[currency] ?? 0) + debt.remainingMinor;
        }
      }

      final currencies = <String>{...receivableByCurrency.keys, ...payableByCurrency.keys}.toList()..sort();
      final balances = [
        for (final currency in currencies)
          ContactCurrencyBalance(
            currencyCode: currency,
            receivableMinor: receivableByCurrency[currency] ?? 0,
            payableMinor: payableByCurrency[currency] ?? 0,
          ),
      ];

      summaries.add(
        ContactDebtSummaryViewModel(
          contactId: entry.key,
          contactName: contactsLookup[entry.key]?.name ?? '',
          debts: contactDebts,
          openCount: openCount,
          balancesByCurrency: balances,
        ),
      );
    }

    summaries.sort((a, b) {
      if (a.openCount > 0 && b.openCount == 0) return -1;
      if (a.openCount == 0 && b.openCount > 0) return 1;
      return a.contactName.toLowerCase().compareTo(b.contactName.toLowerCase());
    });

    return summaries;
  }
}
