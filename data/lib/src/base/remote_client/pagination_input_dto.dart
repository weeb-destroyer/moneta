/// Pagination fields shared by remote request DTOs.
mixin PaginationInputDto {
  /// The number of records skipped before collecting the result page.
  int get skipCount;

  /// The maximum number of records returned by the request.
  int get maxResultCount;
}
