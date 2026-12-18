import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';

class AvoidUsingHardcodedColors extends AnalysisRule {
  AvoidUsingHardcodedColors()
    : super(name: 'avoid_using_hardcoded_colors', description: 'Avoid constructing dart:ui Color values directly.');

  static const _code = LintCode(
    'avoid_using_hardcoded_colors',
    'Avoid constructing Color values directly.',
    correctionMessage: 'Use a theme-derived color or a static color-producing method instead.',
  );

  @override
  LintCode get diagnosticCode => _code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    if (context.isInTestDirectory) return;

    final visitor = _Visitor(this);
    registry.addInstanceCreationExpression(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  final AnalysisRule rule;

  _Visitor(this.rule);

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final staticType = node.staticType;
    if (staticType == null) return;

    final element = staticType.element;
    if (element is! ClassElement || element.name != 'Color') return;

    // Verify the library to avoid catching a local class named Color.
    final libraryUri = element.library.uri.toString();

    // Flutter's Color class lives in dart:ui.
    if (libraryUri == 'dart:ui') {
      rule.reportAtNode(node);
    }
  }
}
