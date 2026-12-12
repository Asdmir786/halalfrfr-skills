---
name: validation-and-errors
description: Design validation, stable failures and recovery in forms, internal business logic, workers, configuration, data constraints and public or private interfaces.
---

# Validation and Errors

1. Identify each relevant entry point and failure effect. Separate data shape, normalization, product invariants, authorization, concurrency conflicts and dependency failure. Validate at the authoritative boundary and preserve access policy independently of validation.
2. Place parsing at callers entering a trust boundary, reusable invariants in domain operations, persistent consistency in database constraints, and user-friendly feedback in the UI. Check all execution paths, including private calls, workers and data imports. Verify existing data before new constraints.
3. Use stable error semantics across affected callers. Separate actionable validation, conflicts, unauthorized or unavailable actions, expected transient errors, and unexpected failures. Preserve safe diagnostic context and avoid exposing server details. Public and private boundary contracts belong to fullstack-contracts.
4. Define recovery before implementation. For forms, preserve input, associate feedback with fields and handle error, retry, timeout and permission states. For workers, validate job shape at ingress and consumption, retry transient failures only where effects are idempotent, and give terminal failures an observable recovery path. For configuration, validate startup settings, relationships and required secrets without printing secret values. Fail early when continuing would be unsafe.
5. Test success, invalid combinations, forbidden requests, conflict/retry, recovery, and backfill or migration behavior as relevant.

Open the [boundary decision table](references/boundary-matrix.md) for cross-layer changes. Existing [validation boundaries](references/validation-boundaries.md), [error contracts](references/error-contracts.md), and [form recovery](references/form-recovery.md) cover their respective tasks.
