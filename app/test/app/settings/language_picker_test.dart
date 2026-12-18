import 'package:app/app/settings/settings.dart';
import 'package:app/base/base.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_settings_repository.dart';

void main() {
  testWidgets('changes locale immediately and shows one localized storage error', (tester) async {
    final repository = FakeSettingsRepository();
    final bloc = SettingsBloc(repository)..add(const SettingsEvent.loaded());
    addTearDown(bloc.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: BlocBuilder<SettingsBloc, SettingsState>(
          buildWhen: (previous, current) => previous.language != current.language,
          builder: (context, state) => MaterialApp(
            locale: Locale(state.language == Language.vietnamese ? 'vi' : 'en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: BlocErrorListener<SettingsBloc, SettingsState>(
                messageBuilder: (context, _, _) => AppLocalizations.of(context).settings_error,
                child: Builder(
                  builder: (context) => TextButton(
                    onPressed: () => showLanguagePicker(context),
                    child: Text(AppLocalizations.of(context).language_title),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tiếng Việt'));
    await tester.pumpAndSettle();
    expect(bloc.state.language, Language.vietnamese);
    expect(find.text('Ngôn ngữ'), findsOneWidget);
    repository.fail = true;
    await tester.tap(find.text('Ngôn ngữ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text(AppLocalizations.of(tester.element(find.byType(TextButton))).settings_error), findsOneWidget);
    expect(bloc.state.language, Language.vietnamese);
  });
}
