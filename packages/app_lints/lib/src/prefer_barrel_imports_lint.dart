import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:analyzer/file_system/file_system.dart';

/// A rule that chooses imports according to the importing file's folder.
///
/// A barrel is recognized as `<folder>/<folder>.dart`. Imports from outside
/// that folder use the barrel, while files inside it import siblings directly.
final class PreferBarrelImports extends AnalysisRule {
  /// Creates a rule that validates imports within the current package.
  PreferBarrelImports()
    : super(
        name: 'prefer_barrel_imports',
        description: 'Prefer barrel imports across folders and direct imports within a folder.',
      );

  /// Diagnostic emitted for a direct import that bypasses a barrel.
  static const _code = LintCode('prefer_barrel_imports', '{0}', correctionMessage: '{1}');

  @override
  LintCode get diagnosticCode => _code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    registry.addImportDirective(this, _Visitor(this, context.definingUnit.file));
  }
}

/// Visits imports and reports direct access to libraries exported by a barrel.
final class _Visitor extends SimpleAstVisitor<void> {
  /// Creates a visitor for [sourceFile].
  _Visitor(this._rule, this._sourceFile);

  /// Rule used to report matching imports.
  final AnalysisRule _rule;

  /// File containing the imports currently being visited.
  final File _sourceFile;

  @override
  void visitImportDirective(ImportDirective node) {
    final importedLibrary = node.libraryImport?.importedLibrary;
    final importedSource = importedLibrary?.firstFragment.source;
    final importUri = node.uri.stringValue;
    if (importedLibrary == null || importedSource == null || importUri == null) {
      return;
    }

    final currentPackage = _packageName(node.thisOrAncestorOfType<CompilationUnit>());
    final importedPackage = _packageFromUri(importedLibrary.uri);
    if (importedPackage != null && currentPackage != null && importedPackage != currentPackage) {
      return;
    }

    final importedFile = _sourceFile.provider.getFile(importedSource.fullName);
    final folder = importedFile.parent;
    if (_sameFolder(_sourceFile.parent, folder)) {
      if (importedFile.shortName == '${folder.shortName}.dart' && importedFile.path != _sourceFile.path) {
        _rule.reportAtNode(
          node.uri,
          arguments: [
            'Import same-folder libraries directly instead of through the barrel.',
            'Replace the barrel import with imports for the required files.',
          ],
        );
      }
      return;
    }

    final barrelFile = folder.getChildAssumingFile('${folder.shortName}.dart');
    if (!barrelFile.exists || barrelFile.path == importedFile.path || !_exports(barrelFile, importedFile.shortName)) {
      return;
    }

    _rule.reportAtNode(
      node.uri,
      arguments: [
        'Import this library through its barrel file.',
        "Replace this import with '${_barrelUri(importUri, folder.shortName)}'.",
      ],
    );
  }

  /// Returns the package name encoded in [uri], when it is a package URI.
  String? _packageFromUri(Uri uri) =>
      uri.scheme == 'package' && uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;

  /// Returns the package name for the current unit when it can be inferred.
  String? _packageName(CompilationUnit? unit) {
    final libraryUri = unit?.declaredFragment?.element.uri;
    return libraryUri == null ? null : _packageFromUri(libraryUri);
  }

  /// Whether [barrelFile] directly exports [targetName].
  bool _exports(File barrelFile, String targetName) {
    final exports = RegExp(r'''export\s+['"]([^'"]+)['"]''').allMatches(barrelFile.readAsStringSync());
    return exports.any((match) {
      final exportedUri = Uri.tryParse(match.group(1) ?? '');
      return exportedUri != null &&
          exportedUri.pathSegments.length == 1 &&
          exportedUri.pathSegments.single == targetName;
    });
  }

  /// Whether [first] and [second] identify the same folder.
  bool _sameFolder(Folder first, Folder second) => first.path.toLowerCase() == second.path.toLowerCase();

  /// Replaces the imported filename in [importUri] with the barrel filename.
  String _barrelUri(String importUri, String folderName) {
    final uri = Uri.parse(importUri);
    final segments = [...uri.pathSegments]
      ..removeLast()
      ..add('$folderName.dart');
    return uri.replace(pathSegments: segments).toString();
  }
}
