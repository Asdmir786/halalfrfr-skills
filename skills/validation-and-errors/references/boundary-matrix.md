# Validation and recovery by boundary

| Boundary | Enforce and verify |
| --- | --- |
| Frontend form | Accessible labels and feedback, client checks for responsiveness, preserve input and focus on recoverable errors, reconcile server responses and permission states. |
| Internal operation | Validate state transitions and semantic invariants in the operation shared by transport and jobs. Use a transaction for atomicity when required. |
| Background worker | Verify incoming job shape, business invariants, idempotent effect and timeout. Distinguish transient, terminal, and manual-recovery cases. Avoid retry loops on bad input. |
| Configuration | Fail deterministically on missing or invalid required configuration. Redact secrets. Define environment-specific overrides and recovery for a failed deployment. |
| Database | Encode durable uniqueness, referential, nullability and invariant checks where supported. Map expected conflicts and retain diagnostics for unexpected failures. Test existing data, concurrent writes, and migration safety. |
| Public or private interface | Use stable, versioned semantics, request/correlation identity where useful, safe payloads and consumer contract tests. |
| Recovery | Preserve actionable alternatives, retry identity, fallback, or operator intervention. Never report an uncertain side effect as confirmed. |
