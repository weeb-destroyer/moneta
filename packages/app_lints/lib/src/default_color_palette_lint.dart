import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';

class AvoidUsingDefaultColorPalette extends AnalysisRule {
  AvoidUsingDefaultColorPalette()
    : super(name: 'avoid_using_default_color_palette', description: 'Avoid using the default Flutter color palettes.');

  static const _code = LintCode(
    'avoid_using_default_color_palette',
    'Avoid using the default Flutter color palettes.',
    correctionMessage: 'Use Theme.of or CupertinoTheme.of to obtain the local app theme.',
  );

  @override
  LintCode get diagnosticCode => _code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    if (context.isInTestDirectory) return;

    final visitor = _Visitor(this);
    registry.addSimpleIdentifier(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  static const _paletteLibraryUris = {
    'Colors': 'package:flutter/src/material/colors.dart',
    'CupertinoColors': 'package:flutter/src/cupertino/colors.dart',
  };

  final AnalysisRule rule;

  _Visitor(this.rule);

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    final expectedLibraryUri = _paletteLibraryUris[node.name];
    if (expectedLibraryUri == null) {
      return;
    }

    // Resolve the declaration so unrelated identifiers with palette-like names
    // are not mistaken for Flutter's built-in palettes.
    final element = node.element;
    if (element is! InterfaceElement || element.library.uri.toString() != expectedLibraryUri) {
      return;
    }

    rule.reportAtNode(node);
  }
}
