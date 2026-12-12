# Ownership and sequencing

| Decision | Owner |
| --- | --- |
| Product intent, actor rules, acceptance | product-specification |
| Topology, system boundaries, preservation strategy | solution-architecture |
| Backend lifecycle, integration seams and durable work | backend-architecture |
| Conceptual data, lifecycle and invariants | data-architecture |
| Database engine, workload, access layer and provider investigation | database-master |
| Public or private action, RPC, event and API semantics | fullstack-contracts |
| Validation boundaries and failure recovery | validation-and-errors |
| Identity, resource permissions and tenancy | auth-and-authorization |
| Defensive threat modeling and scoped hardening | application-security |
| Ambiguous UI changes and specialist selection | frontend-master |
| Cross-layer critical behavior | fullstack-qa |
| Deployment readiness and rollback evidence | testing-release-quality |
| Production telemetry, incident and recovery operations | observability-operations |

Preserve precedence of user intent, applicable instructions, approved project evidence and contracts. Use supplied references and established architecture to resolve design and engineering details. Vendor docs describe their technology. They do not choose the user's stack.

For a new or undocumented project, request only consequential information unavailable from evidence. Document the minimum that reduces ambiguity. Establish a design proof when the UI direction is material and a thin end-to-end slice before multiplying features. For a legacy or partial system, trace critical journeys, distinguish preservation, refactor, replacement and migration, and add characterization evidence where meaningful. For a frontend replacement, identify side effects, auth, recovery and public/private integration behavior mixed into the old UI, checkpoint these contracts, then reconnect and verify each affected flow.

For an authorized substantial change, record inputs, assumptions, risk, phases, verification, and the user decisions still needed. For local reversible work, proceed within scope. Use project-intake-and-docs for documentation gaps only. Avoid redundant documents and follow the repository's existing sources of truth.
