import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';

/// A rule rejecting unnecessary result decoders on void remote calls.
///
/// Calls to `BaseClient.get<void>` and `BaseClient.post<void>` must omit
/// `jsonParser` because a void result is never decoded. An explicitly null
/// parser is treated as omitted.
class AvoidJsonParserForVoidRemoteCalls extends AnalysisRule {
  /// Creates a rule for validating void `BaseClient` request calls.
  AvoidJsonParserForVoidRemoteCalls()
    : super(
        name: 'avoid_json_parser_for_void_remote_calls',
        description: 'Avoid jsonParser when a BaseClient request returns void.',
      );

  static const _code = LintCode(
    'avoid_json_parser_for_void_remote_calls',
    'A void BaseClient request must not provide jsonParser.',
    correctionMessage: 'Remove jsonParser because a void result is not decoded.',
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

    final enclosingElement = method.enclosingElement;
    if (enclosingElement is! InterfaceElement ||
        enclosingElement.name != 'BaseClient' ||
        method.library.uri.toString() != _baseClientLibraryUri) {
      return;
    }

    final typeArguments = node.typeArgumentTypes;
    if (typeArguments == null || typeArguments.length != 1 || typeArguments.single is! VoidType) {
      return;
    }

    final parserArgument = node.argumentList.arguments.whereType<NamedExpression>().where(
      (argument) => argument.name.label.name == 'jsonParser',
    );
    if (parserArgument.isEmpty || parserArgument.single.expression is NullLiteral) {
      return;
    }

    _rule.reportAtNode(parserArgument.single);
  }
}
