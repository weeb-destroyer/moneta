import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';

/// A rule requiring result decoders for value-returning remote calls.
///
/// Calls to `BaseClient.get<T>` and `BaseClient.post<T>` must pass a non-null
/// `jsonParser` unless `T` is exactly `void`. Dynamic and unresolved result
/// types are treated as requiring a mapper because their response shape cannot
/// be proven to be empty.
class RequireJsonParserForNonVoidRemoteCalls extends AnalysisRule {
  /// Creates a rule for validating `BaseClient` request calls.
  RequireJsonParserForNonVoidRemoteCalls()
    : super(
        name: 'require_json_parser_for_non_void_remote_calls',
        description: 'Require jsonParser when a BaseClient request returns a non-void value.',
      );

  static const _code = LintCode(
    'require_json_parser_for_non_void_remote_calls',
    'A non-void BaseClient request must provide jsonParser.',
    correctionMessage: 'Pass jsonParser to decode the response result.',
  );

  @override
  LintCode get diagnosticCode => _code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    if (context.isInTestDirectory) return;

    registry.addMethodInvocation(this, _Visitor(this));
  }
}

final class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this._rule);

  static const _baseClientLibraryUri = 'package:data/src/base/remote_client/base_client.dart';
  static const _requestMethodNames = {'get', 'post'};

  final AnalysisRule _rule;

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final method = node.methodName.element;
    if (method is! MethodElement || !_requestMethodNames.contains(method.name)) {
      return;
    }

    // The URI check excludes look-alike clients that happen to use the same
    // class and method names.
    final enclosingElement = method.enclosingElement;
    if (enclosingElement is! InterfaceElement || enclosingElement.name != 'BaseClient') {
      return;
    }
    if (method.library.uri.toString() != _baseClientLibraryUri) {
      return;
    }

    // Resolved type arguments include both explicit and context-inferred `T`.
    // Missing resolution deliberately falls through to the parser requirement.
    final typeArguments = node.typeArgumentTypes;
    if (typeArguments != null && typeArguments.length == 1 && typeArguments.single is VoidType) {
      return;
    }

    final mapperArgument = node.argumentList.arguments.whereType<NamedExpression>().where(
      (argument) => argument.name.label.name == 'jsonParser',
    );
    if (mapperArgument.isNotEmpty && mapperArgument.single.expression is! NullLiteral) {
      return;
    }

    _rule.reportAtNode(node.methodName);
  }
}
