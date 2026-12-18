# Data DTO mapping

## Ownership

Repositories own conversion between domain models and remote DTOs. They map domain pagination/filter inputs to request DTOs before calling a client, unwrap domain IDs to primitives, and map response DTOs back to domain results. Execute these conversions inside the existing `safeCall` so conversion exceptions follow the repository failure contract.

API clients (including `SupabaseClient`-backed `RemoteClient` subclasses such as `UserApiClient`) own remote transport details: table/RPC queries or HTTP paths and verbs, query/body serialization, multipart/Base64 encoding, and JSON decoding. Their methods accept request DTOs or primitive values and return response DTOs, primitive values, or void. Shared domain enums with explicit JSON converters are allowed. Domain entities, filters, pagination inputs, and ID value objects must not cross a client method boundary.

Pure `fromDomain`/`toDomain` helpers may remain beside DTOs, including Dart `part` files. Repositories initiate mapping; pure helpers may compose nested mappings, but client methods do not invoke them. A domain import in a client library is not by itself a violation because its DTO parts may need domain types for mapping helpers or enum converters. Review method signatures and executable bodies.

```dart
return safeCall(() async {
  final request = PaginationInputDtoX.fromDomain(pagination);
  final page = await _client.getPage(request);
  return page.toDomain((dto) => dto.toDomain());
});
```

Binary or media uploads follow the same boundary: the repository builds the transport DTO from domain inputs while the client handles transport encoding. Repositories also own fallback coordination and technical-exception-to-domain-failure conversion.

## Implementation and review procedure

1. Read [data/AGENTS.md](../data/AGENTS.md), identify all client methods for the feature, and trace repository callers and tests.
2. Keep mapping invocation in the repository without changing backend paths, keys, null handling, enum codes, or ID representation.
3. Keep mapping helpers pure. Avoid business validation or coordination in HTTP clients and avoid forwarding-only use cases.
4. Update client tests to supply DTOs/primitives. In repository tests, capture DTO arguments and assert concrete expected fields, pagination, and filters; also verify response mapping and failures. Avoid using the same mapper to calculate all expected values.
5. Regenerate affected mocks with `dart run build_runner build` from `data/`; never edit generated output manually.
6. Run `flutter test` from `data/` and `app/`, and `flutter analyze` from the root. Format changed Dart sources (`dart format --line-length 120`). Report actual results and any limitations.
7. Complete the checklist in [data/AGENTS.md](../data/AGENTS.md). Review findings must identify the file, impact, and concrete fix. Separate required fixes from optional recommendations and suggest improvements even when no defect is found.

Use [DEVELOPMENT.md](DEVELOPMENT.md) for workspace verification and [TESTING_MOCKS.md](TESTING_MOCKS.md) for mock conventions.
