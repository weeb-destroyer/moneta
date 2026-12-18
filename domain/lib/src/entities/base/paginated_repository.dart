import 'package:fpdart/fpdart.dart';

import 'base_failure.dart';
import 'paginated_result.dart';
import 'pagination_input.dart';

/// A repository contract for loading domain entities one page at a time.
abstract class PaginatedRepository<E, F extends BaseFailure, Filter> {
  /// Loads the page specified by the [input] parameters.
  ///
  /// Implementations return the entities in repository-defined order together
  /// with the total number of matching entities across all pages.
  TaskEither<F, PaginatedResult<E>> getPage(PaginationInput<Filter> input);
}
