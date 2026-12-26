import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/l10n.dart';
import '../../../layout/layout.dart';
import '../../ledger/bloc/ledger_bloc.dart';

/// Compact ledger selector embedded inside Overview report cards, defaulting to all ledgers (`null`).
class OverviewLedgerDropdown extends StatelessWidget {
  /// Creates an overview ledger dropdown.
  const OverviewLedgerDropdown({required this.selectorKey, super.key});

  /// Stable key attached to the dropdown subtree for testing.
  final Key selectorKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocSelector<
      LedgerBloc,
      LedgerState,
      ({List<Ledger> ledgers, String? overviewLedgerId, bool isLoading})
    >(
      selector: (state) => (
        ledgers: state.ledgers,
        overviewLedgerId: state.overviewLedgerId,
        isLoading: state.isLoading,
      ),
      builder: (context, view) {
        if (view.ledgers.isEmpty) return const SizedBox.shrink();

        return KeyedSubtree(
          key: selectorKey,
          child: DropdownMenu<String?>(
            key: ValueKey((view.overviewLedgerId, view.ledgers.length)),
            initialSelection: view.overviewLedgerId,
            menuHeight: AppSize.dropdownMenuMaxHeight,
            requestFocusOnTap: false,
            enableFilter: false,
            enableSearch: false,
            enabled: !view.isLoading,
            label: Text(l10n.ledger_form_ledgerLabel),
            inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
            dropdownMenuEntries: [
              DropdownMenuEntry<String?>(value: null, label: l10n.ledger_allLedgers),
              for (final ledger in view.ledgers) DropdownMenuEntry<String?>(value: ledger.id, label: ledger.name),
            ],
            onSelected: (value) {
              if (value == view.overviewLedgerId) return;
              context.read<LedgerBloc>().add(LedgerEvent.overviewLedgerSelected(value));
            },
          ),
        );
      },
    );
  }
}
