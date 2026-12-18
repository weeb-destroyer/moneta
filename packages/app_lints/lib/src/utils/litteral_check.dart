import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';

class LitteralCheck {
  static const _widgetLibraryUri = 'package:flutter/src/widgets/framework.dart';

  static bool isPassedToWidget(
    AstNode node, {
    bool includeCallbacks = false,
    bool includeNested = false,
    bool includeWidgetLookalikes = false,
  }) {
    // Search every enclosing argument list so literals nested in expressions,
    // collections, and value objects still count as part of a widget argument.
    AstNode? walker = node.parent;
    while (walker != null) {
      if (!includeCallbacks && (walker is FunctionExpression || walker is FunctionBody)) {
        return false;
      }
      if (walker is ArgumentList) {
        final owner = walker.parent;
        if (owner is InstanceCreationExpression &&
            _isFlutterWidget(owner.staticType?.element, includeWidgetLookalikes: includeWidgetLookalikes)) {
          if (includeNested) {
            return true;
          }

          return walker.arguments.any(
            (argument) =>
                identical(argument, node) || argument is NamedExpression && identical(argument.expression, node),
          );
        }
      }
      walker = walker.parent;
    }

    return false;
  }

  static bool _isFlutterWidget(Element? element, {required bool includeWidgetLookalikes}) {
    if (element == null) return false;

    if (element is ClassElement) {
      return _extendsWidget(element, includeWidgetLookalikes: includeWidgetLookalikes);
    }

    return false;
  }

  static bool _extendsWidget(ClassElement element, {required bool includeWidgetLookalikes}) {
    return [element, ...element.allSupertypes.map((type) => type.element)].any(
      (candidate) =>
          candidate.name == 'Widget' &&
          (includeWidgetLookalikes || candidate.library.uri.toString() == _widgetLibraryUri),
    );
  }
}
