import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../l10n/l10n.dart';
import '../bloc/settings_bloc.dart';

/// Offers preferences without replacing the current route or form.
Future<void> showLanguagePicker(BuildContext context) async {
  final bloc = context.read<SettingsBloc>();
  final language = await showDialog<Language>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(context.l10n.language_title),
      children: [
        for (final value in Language.values)
          SimpleDialogOption(
            onPressed: () => Navigator.of(context).pop(value),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.l10n.languageLabel(value)),
              trailing: value == bloc.state.language ? const Icon(LucideIcons.check) : null,
            ),
          ),
      ],
    ),
  );
  if (language != null && !bloc.isClosed) bloc.add(SettingsEvent.languageChanged(language));
}
