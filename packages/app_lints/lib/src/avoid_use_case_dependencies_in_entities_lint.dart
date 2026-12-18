import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';

/// A rule preventing domain entities from depending on use cases.
///
/// Both imports and exports are checked after URI resolution, so relative and
/// package URIs receive the same treatment.
final class AvoidUseCaseDependenciesInEntities extends AnalysisRule {
  /// Creates a rule that validates the domain layer dependency direction.
  AvoidUseCaseDependenciesInEntities()
    : super(
        name: 'avoid_use_case_dependencies_in_entities',
        description: 'Prevent domain entities from importing or exporting use cases.',
      );

  /// Diagnostic emitted for a dependency from entities to use cases.
  static const _code = LintCode(
    'avoid_use_case_dependencies_in_entities',
    'Domain entities must not depend on use cases.',
    correctionMessage: 'Move the shared contract into entities or remove this directive.',
  );

  @override
  LintCode get diagnosticCode => _code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    final sourcePath = _normalizePath(context.definingUnit.file.path);
    if (!_isDomainEntitiesPath(sourcePath)) {
      return;
    }

    final visitor = _Visitor(this, context.libraryElement?.uri);
    registry.addImportDirective(this, visitor);
    registry.addExportDirective(this, visitor);
  }
}

final class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this._rule, this._sourceLibraryUri);

  final AnalysisRule _rule;
  final Uri? _sourceLibraryUri;

  @override
  void visitImportDirective(ImportDirective node) {
    if (_isUseCaseLibrary(node.libraryImport?.importedLibrary)) {
      _rule.reportAtNode(node.uri);
    }
  }

  @override
  void visitExportDirective(ExportDirective node) {
    if (_isUseCaseLibrary(node.libraryExport?.exportedLibrary)) {
      _rule.reportAtNode(node.uri);
    }
  }

  bool _isUseCaseLibrary(LibraryElement? library) {
    final sourcePackage = _packageName(_sourceLibraryUri);
    final targetUri = library?.uri;
    if (sourcePackage == null || targetUri == null || _packageName(targetUri) != sourcePackage) {
      return false;
    }

    final path = targetUri.pathSegments.skip(1).toList();
    return path.length >= 2 && path[0] == 'src' && path[1] == 'use_cases';
  }

  String? _packageName(Uri? uri) {
    return uri?.scheme == 'package' && uri!.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
  }
}

String _normalizePath(String path) => path.replaceAll('\\', '/').toLowerCase();

bool _isDomainEntitiesPath(String path) => path.contains('/domain/lib/src/entities/');
