import 'package:domain/domain.dart';

/// Per-currency open balance totals aggregated for a single contact.
class ContactCurrencyBalance {
  /// Creates a per-currency balance aggregate.
  const ContactCurrencyBalance({required this.currencyCode, required this.receivableMinor, required this.payableMinor});

  /// Three-letter ISO 4217 currency code.
  final String currencyCode;

  /// Sum of remaining principal for open/partial receivable debts in this currency.
  final int receivableMinor;

  /// Sum of remaining principal for open/partial payable debts in this currency.
  final int payableMinor;

  /// Net balance (`receivable - payable`): positive means they owe the owner.
  int get netMinor => receivableMinor - payableMinor;
}

/// Presentation model grouping a contact's debts with per-currency open balance totals.
class ContactDebtSummaryViewModel {
  /// Creates a contact debt summary view model.
  const ContactDebtSummaryViewModel({
    required this.contactId,
    required this.contactName,
    required this.debts,
    required this.openCount,
    required this.balancesByCurrency,
  });

  /// Unique contact identifier (UUID).
  final String contactId;

  /// Display name of the contact.
  final String contactName;

  /// Debts associated with this contact matching the active filters.
  final List<Debt> debts;

  /// Number of open or partially settled debts in [debts].
  final int openCount;

  /// Per-currency open totals ordered by currency code.
  final List<ContactCurrencyBalance> balancesByCurrency;
}
