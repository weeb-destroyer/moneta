# Data Layer Guidelines

## API Client Boundaries

- API clients accept request DTOs and return response DTOs. Primitive parameters such as `int` and `String`, and `void` responses, are allowed when no structured payload is needed.
- Do not accept or return domain entities, domain pagination inputs, domain filters, or domain ID value objects in API client methods.
- Repository implementations convert domain inputs to request DTOs before calling clients and convert response DTOs to domain results afterward. Mapping helpers may live beside DTOs, but clients must not call `fromDomain` or `toDomain`.
- Request DTO identifiers use primitive types. Preserve the backend's JSON representation explicitly in serialization; do not rely on a domain value object's `toString()`.
- Shared domain enums with explicit JSON converters may be reused in DTOs. Do not pass an entire domain model merely to reuse its fields.
- Keep remote transport details (Supabase table/RPC queries, HTTP paths, query parameters, JSON encoding, and response decoding) in API clients. Keep business validation and coordination out of clients.
- Keep technical-exception-to-domain-failure mapping at the repository boundary using the existing safe-call mechanism.
- When changing these boundaries, update callers and regenerate affected mocks. Verify request JSON and repository mapping with focused tests. Never edit generated files manually.

## Agent workflow and review checklist

Follow [the DTO mapping guide](../docs/DATA_MAPPING.md) when implementing or reviewing data changes.

- [ ] Inspect every changed client method and its repository callers.
- [ ] Clients accept DTOs or primitives and return DTOs, primitives, or void; shared enums with explicit converters are allowed.
- [ ] Repositories initiate domain-to-DTO and DTO-to-domain mapping for remote operations inside `safeCall`; pure helpers may compose nested mappings.
- [ ] Domain ID values are unwrapped in repositories; DTO identifier fields remain primitive.
- [ ] Clients only serialize/deserialize transport data; no `fromDomain` or `toDomain` calls occur in client methods.
- [ ] Mapping preserves filters, pagination, null omission, enum codes, dates, nested lists, and backend ID representations.
- [ ] Repository tests assert captured DTO fields and response/failure mapping; client tests assert HTTP payloads.
- [ ] Regenerate affected mocks and run data tests, app tests, and analysis; report any blocked verification.
- [ ] Report required fixes separately from optional improvements, with actionable suggestions for each reviewed file.
