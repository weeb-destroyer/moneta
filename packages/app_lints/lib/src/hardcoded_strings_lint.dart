import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';
import 'package:app_lints/src/utils/litteral_check.dart';

class AvoidUsingHardcodedStringsInWidgets extends AnalysisRule {
  AvoidUsingHardcodedStringsInWidgets()
    : super(
        name: 'avoid_hardcoded_strings_in_widgets',
        description: 'Avoid using hardcoded strings directly in widgets.',
      );

  static const _code = LintCode(
    'avoid_hardcoded_strings_in_widgets',
    'Avoid using hardcoded strings directly in widgets.',
    correctionMessage: 'Consider using localization or constants instead.',
  );

  @override
  LintCode get diagnosticCode => _code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    if (context.isInTestDirectory) return;

    final visitor = _Visitor(this);
    registry.addSimpleIdentifier(this, visitor);
    registry.addSimpleStringLiteral(this, visitor);
    registry.addStringInterpolation(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  final AnalysisRule rule;

  _Visitor(this.rule);

  /// Whether [node] is part of an autofill hint configuration.
  bool _isAutofillHint(AstNode node) {
    final namedExpression = node.thisOrAncestorOfType<NamedExpression>();
    return namedExpression?.name.label.name == 'autofillHints';
  }

  /// Whether [value] is empty, whitespace-only, or contains at most one non-whitespace character.
  bool _isTrivialString(String value) => value.trim().runes.length <= 1;

  /// Whether every literal text segment in [node] is trivial.
  bool _hasOnlyTrivialInterpolationSegments(StringInterpolation node) {
    return node.elements.whereType<InterpolationString>().every((segment) => _isTrivialString(segment.value));
  }

  @override
  void visitSimpleStringLiteral(StringLiteral node) {
    if (_isAutofillHint(node)) return;

    // Only check strings that are passed to widgets
    if (!LitteralCheck.isPassedToWidget(
      node,
      includeCallbacks: true,
      includeNested: true,
      includeWidgetLookalikes: true,
    )) {
      return;
    }

    // Skip empty, whitespace-only, and single-character strings
    final value = node.stringValue;
    if (value == null || _isTrivialString(value)) return;

    rule.reportAtNode(node);
  }

  @override
  void visitStringInterpolation(StringInterpolation node) {
    if (_isAutofillHint(node)) return;

    if (!LitteralCheck.isPassedToWidget(
      node,
      includeCallbacks: true,
      includeNested: true,
      includeWidgetLookalikes: true,
    )) {
      return;
    }

    if (_hasOnlyTrivialInterpolationSegments(node)) return;

    rule.reportAtNode(node);
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (_isAutofillHint(node)) return;

    if (!LitteralCheck.isPassedToWidget(
      node,
      includeCallbacks: true,
      includeNested: true,
      includeWidgetLookalikes: true,
    )) {
      return;
    }

    // The containing interpolation already receives one diagnostic.
    if (node.thisOrAncestorOfType<StringInterpolation>() != null) return;

    final element = node.element;
    final variable = switch (element) {
      VariableElement variable => variable,
      PropertyAccessorElement accessor when accessor.isOriginVariable => accessor.variable,
      _ => null,
    };
    if (variable == null || !variable.isConst || variable is FieldElement && variable.isStatic) return;

    final initializer = variable.constantInitializer;
    if (initializer != null &&
        LitteralCheck.isPassedToWidget(
          initializer,
          includeCallbacks: true,
          includeNested: true,
          includeWidgetLookalikes: true,
        )) {
      return;
    }

    if (variable.computeConstantValue()?.toStringValue() case final value? when !_isTrivialString(value)) {
      rule.reportAtNode(node);
    }
  }
}
