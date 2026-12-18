import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';

/// A rule requiring repository operations to return through safe wrappers.
///
/// Concrete overrides on classes derived from `BaseRepository` must directly
/// return through the wrapper associated with their result type. Libraries
/// defined by files ending in `_test.dart` are excluded.
class RequireSafeCallInRepository extends AnalysisRule {
  /// Creates a rule for validating concrete repository operations.
  RequireSafeCallInRepository()
    : super(
        name: 'require_safe_repository_call',
        description: 'Require repository operations to return through the appropriate safe wrapper.',
      );

  static const _code = LintCode(
    'require_safe_repository_call',
    'Repository operation must return through {0}.',
    correctionMessage: 'Return the operation result through {0}.',
  );

  @override
  LintCode get diagnosticCode => _code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    if (context.isInTestDirectory || context.definingUnit.file.path.toLowerCase().endsWith('_test.dart')) {
      return;
    }

    registry.addMethodDeclaration(this, _Visitor(this));
  }
}

final class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this._rule);

  static const _baseRepositoryLibraryUri = 'package:domain/src/entities/base/base_repository.dart';
  static const _baseRepositoryName = 'BaseRepository';
  static const _excludedMethodNames = {'provideDefaultFailure', 'safeCall', 'safeCallSync', 'safeStream'};

  final AnalysisRule _rule;

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    if (node.isAbstract ||
        node.isStatic ||
        node.name.lexeme.startsWith('_') ||
        _excludedMethodNames.contains(node.name.lexeme)) {
      return;
    }

    final method = node.declaredFragment?.element;
    final repository = method?.enclosingElement;
    if (method is! MethodElement ||
        repository is! InterfaceElement ||
        !_inheritsBaseRepository(repository) ||
        !_overridesInheritedMethod(repository, method)) {
      return;
    }

    final wrapperName = _wrapperFor(method.returnType);
    if (wrapperName == null || _allReturnsUseWrapper(node.body, wrapperName)) {
      return;
    }

    _rule.reportAtToken(node.name, arguments: [wrapperName]);
  }

  bool _inheritsBaseRepository(InterfaceElement repository) {
    return repository.allSupertypes.any((supertype) {
      final element = supertype.element;
      return element.name == _baseRepositoryName && element.library.uri.toString() == _baseRepositoryLibraryUri;
    });
  }

  bool _overridesInheritedMethod(InterfaceElement repository, MethodElement method) {
    return repository.allSupertypes.any(
      (supertype) => supertype.element.methods.any((candidate) => candidate.name == method.name),
    );
  }

  String? _wrapperFor(DartType returnType) {
    if (_isFpdartType(returnType, 'TaskEither')) {
      return 'safeCall';
    }
    if (_isFpdartType(returnType, 'Either')) {
      return 'safeCallSync';
    }
    if (returnType is InterfaceType &&
        returnType.element.name == 'Stream' &&
        returnType.element.library.uri.toString() == 'dart:async' &&
        returnType.typeArguments.length == 1 &&
        _isFpdartType(returnType.typeArguments.single, 'Either')) {
      return 'safeStream';
    }
    return null;
  }

  bool _isFpdartType(DartType type, String name) {
    return type is InterfaceType &&
        type.element.name == name &&
        type.element.library.uri.toString().startsWith('package:fpdart/');
  }

  bool _allReturnsUseWrapper(FunctionBody body, String wrapperName) {
    if (body case ExpressionFunctionBody(:final expression)) {
      return _isWrapperInvocation(expression, wrapperName);
    }
    if (body case BlockFunctionBody(:final block)) {
      final visitor = _ReturnVisitor((expression) => _isWrapperInvocation(expression, wrapperName));
      block.accept(visitor);
      return visitor.hasReturn && visitor.allReturnsMatch;
    }
    return false;
  }

  bool _isWrapperInvocation(Expression expression, String wrapperName) {
    final unwrapped = expression.unParenthesized;
    if (unwrapped is! MethodInvocation || unwrapped.methodName.name != wrapperName) {
      return false;
    }

    final method = unwrapped.methodName.element;
    final enclosingElement = method?.enclosingElement;
    return method is MethodElement &&
        enclosingElement is InterfaceElement &&
        enclosingElement.name == _baseRepositoryName &&
        method.library.uri.toString() == _baseRepositoryLibraryUri;
  }
}

final class _ReturnVisitor extends RecursiveAstVisitor<void> {
  _ReturnVisitor(this._matches);

  final bool Function(Expression expression) _matches;

  /// Whether at least one return statement was visited.
  bool hasReturn = false;

  /// Whether every visited return statement returns through the safe wrapper.
  bool allReturnsMatch = true;

  @override
  void visitFunctionExpression(FunctionExpression node) {}

  @override
  void visitReturnStatement(ReturnStatement node) {
    hasReturn = true;
    final expression = node.expression;
    if (expression == null || !_matches(expression)) {
      allReturnsMatch = false;
    }
  }
}
