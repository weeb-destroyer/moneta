import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';

import 'src/avoid_json_parser_lint.dart';
import 'src/avoid_use_case_dependencies_in_entities_lint.dart';
import 'src/default_color_palette_lint.dart';
import 'src/hardcoded_colors_lint.dart';
import 'src/hardcoded_numbers_lint.dart';
import 'src/hardcoded_strings_lint.dart';
import 'src/prefer_barrel_imports_lint.dart';
import 'src/require_safe_call_in_repository_lint.dart';
import 'src/require_repository_extends_base_lint.dart';
import 'src/required_json_parser_lint.dart';

final plugin = AppPlugin();

class AppPlugin extends Plugin {
  @override
  String get name => 'App plugin';

  @override
  void register(PluginRegistry registry) {
    registry.registerWarningRule(AvoidUsingHardcodedStringsInWidgets());
    registry.registerWarningRule(AvoidUsingHardcodedNumbersInWidgets());
    registry.registerWarningRule(AvoidUsingDefaultColorPalette());
    registry.registerWarningRule(AvoidUsingHardcodedColors());
    registry.registerWarningRule(RequireJsonParserForNonVoidRemoteCalls());
    registry.registerWarningRule(AvoidJsonParserForVoidRemoteCalls());
    registry.registerWarningRule(AvoidUseCaseDependenciesInEntities());
    registry.registerWarningRule(RequireRepositoryExtendsBase());
    registry.registerWarningRule(RequireSafeCallInRepository());
    registry.registerWarningRule(PreferBarrelImports());
  }
}
