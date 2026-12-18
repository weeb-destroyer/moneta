/// Page coordinates and an optional filter supplied to a paginated operation.
class PaginationInput<Filter> {
  /// Creates page coordinates with a default first page containing 20 items.
  ///
  /// [pageNumber] must not be negative and [pageSize] must be greater than zero.
  const PaginationInput({this.pageNumber = 0, this.pageSize = 20, this.filter})
    : assert(pageNumber >= 0, 'pageNumber must not be negative'),
      assert(pageSize > 0, 'pageSize must be greater than zero');

  /// The zero-based page number to load.
  final int pageNumber;

  /// The maximum number of items requested for the page.
  final int pageSize;

  /// The number of items preceding the requested page.
  int get skipCount => pageNumber * pageSize;

  /// The optional criteria used to filter records before pagination.
  final Filter? filter;
}
