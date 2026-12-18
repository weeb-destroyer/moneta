import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:app_lints/src/utils/litteral_check.dart';

class AvoidUsingHardcodedNumbersInWidgets extends AnalysisRule {
  AvoidUsingHardcodedNumbersInWidgets()
    : super(name: 'avoid_using_hardcoded_numbers', description: 'Avoid using hardcoded numbers in widgets.');

  static const _code = LintCode(
    'avoid_using_hardcoded_numbers',
    'Avoid using hardcoded numbers in widgets.',
    correctionMessage: 'Define them as constants.',
  );

  @override
  LintCode get diagnosticCode => _code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    if (context.isInTestDirectory) return;

    final visitor = _Visitor(this);
    registry.addIntegerLiteral(this, visitor);
    registry.addDoubleLiteral(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  final AnalysisRule rule;

  _Visitor(this.rule);

  @override
  void visitDoubleLiteral(DoubleLiteral node) {
    // Only check numbers that are passed to widgets
    if (!LitteralCheck.isPassedToWidget(node, includeNested: true)) return;

    rule.reportAtNode(node);
  }

  static const _allowedIntegers = {0, 1};

  static const _comparisonOperators = {
    TokenType.EQ_EQ,
    TokenType.BANG_EQ,
    TokenType.LT,
    TokenType.LT_EQ,
    TokenType.GT,
    TokenType.GT_EQ,
  };

  @override
  void visitIntegerLiteral(IntegerLiteral node) {
    // Only check numbers that are passed to widgets
    if (!LitteralCheck.isPassedToWidget(node, includeNested: true)) return;

    // Ignore hex literals (e.g., color values)
    if (node.literal.lexeme.startsWith('0x') || node.literal.lexeme.startsWith('0X')) {
      return;
    }

    // Allow common non-magic integer literals (0, 1, and -1 via unary minus).
    if (_allowedIntegers.contains(node.value)) {
      return;
    }

    // Ignore integers used in loop headers, control-flow conditions, or comparisons.
    if (_isInControlFlowOrComparison(node)) {
      return;
    }

    rule.reportAtNode(node);
  }

  bool _isInControlFlowOrComparison(AstNode node) {
    AstNode? current = node;
    AstNode? parent = node.parent;
    while (parent != null) {
      if (parent is ForLoopParts) return true;
      if (parent is IfElement && identical(parent.expression, current)) return true;
      if (parent is ConditionalExpression && identical(parent.condition, current)) return true;
      if (parent is BinaryExpression && _comparisonOperators.contains(parent.operator.type)) {
        return true;
      }
      if (parent is ArgumentList) return false;
      current = parent;
      parent = parent.parent;
    }
    return false;
  }
}
