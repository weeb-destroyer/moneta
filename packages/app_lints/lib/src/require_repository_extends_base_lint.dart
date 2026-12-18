import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';

/// A rule requiring domain repository contracts to inherit `BaseRepository`.
///
/// Repository declarations below `domain/lib/src/entities/base` are reusable
/// base contracts and are therefore excluded from this requirement.
final class RequireRepositoryExtendsBase extends AnalysisRule {
  /// Creates a rule that validates repository contract inheritance.
  RequireRepositoryExtendsBase()
    : super(
        name: 'require_repository_extends_base',
        description: 'Require domain repository contracts to inherit BaseRepository.',
      );

  /// Diagnostic emitted for a repository contract without the required base.
  static const _code = LintCode(
    'require_repository_extends_base',
    'Repository contract must inherit BaseRepository.',
    correctionMessage: 'Extend BaseRepository directly or through another repository base contract.',
  );

  @override
  LintCode get diagnosticCode => _code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    final sourcePath = _normalizePath(context.definingUnit.file.path);
    if (context.isInTestDirectory ||
        sourcePath.endsWith('_test.dart') ||
        !_isDomainEntitiesPath(sourcePath) ||
        _isDomainEntitiesBasePath(sourcePath)) {
      return;
    }

    registry.addClassDeclaration(this, _Visitor(this));
  }
}

final class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this._rule);

  static const _baseRepositoryLibraryUri = 'package:domain/src/entities/base/base_repository.dart';
  static const _baseRepositoryName = 'BaseRepository';

  final AnalysisRule _rule;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final name = node.namePart.typeName;
    if (!name.lexeme.endsWith('Repository')) {
      return;
    }

    final repository = node.declaredFragment?.element as InterfaceElement?;
    if (repository == null || _inheritsBaseRepository(repository)) {
      return;
    }

    _rule.reportAtToken(name);
  }

  bool _inheritsBaseRepository(InterfaceElement repository) {
    return repository.allSupertypes.any((supertype) {
      final element = supertype.element;
      return element.displayName == _baseRepositoryName && element.library.uri.toString() == _baseRepositoryLibraryUri;
    });
  }
}

String _normalizePath(String path) => path.replaceAll('\\', '/').toLowerCase();

bool _isDomainEntitiesPath(String path) => path.contains('/domain/lib/src/entities/');

bool _isDomainEntitiesBasePath(String path) => path.contains('/domain/lib/src/entities/base/');
