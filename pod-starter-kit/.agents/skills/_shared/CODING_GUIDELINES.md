# NirmanPod Engineering & Security Guidelines

All developer (`pod-backend`, `pod-frontend`) and QA (`pod-qa`) subagents MUST follow these standards:

1. **No Duplication (DRY):** Never duplicate business logic, validation, or API clients. Extract shared helpers/services when two blocks share structure.
2. **Small, Single-Purpose Functions:** Keep functions focused with shallow nesting and early returns.
3. **Contract-First & Strict Typing:** Match `docs/pod/API_CONTRACT.yaml` schemas, status codes, and field names exactly. Use strict types (Pydantic/TypeScript/Dart).
4. **Security by Default:**
   - Never hardcode secrets, tokens, or connection strings; read from environment variables and document keys in `.env.example`.
   - Enforce authentication and RBAC checks on every protected route.
   - Use parameterized queries/ORM; validate and sanitize all external inputs.
5. **Observability & Error Handling:** Return structured JSON errors (`400`, `401`, `403`, `404`, `422`) and avoid silent `except` / empty `catch` blocks.
6. **Test Coverage:** Every feature must include unit + integration/widget tests covering happy paths (`200`/`201`), auth/RBAC denials (`401`/`403`), and validation failures (`422`).
