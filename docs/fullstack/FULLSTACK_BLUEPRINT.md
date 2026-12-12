# Full-Stack Blueprint v1

## Goal
Let a coding agent build new full-stack web applications or materially improve existing ones while behaving like a coordinated product engineer, frontend engineer, backend engineer, data engineer, architect, and reviewer.

## Required behavior
- understand product intent before architecture;
- audit existing apps before destructive change;
- create only documentation that reduces rediscovery;
- keep frontend/backend/data consistent through explicit contracts;
- resolve consequential decisions and follow applicable authorization before destructive or out-of-scope actions;
- use the detected language, framework and infrastructure;
- use language- and framework-specific guidance when relevant;
- reuse the existing frontend skill system;
- explain/teach in context when requested.

## Architecture

`software-change-planning`
- `product-specification`
- `solution-architecture`
- `fullstack-contracts`
- `auth-and-authorization`
- `validation-and-errors`
- `backend-architecture`
- `data-architecture`
- `database-master`
- `postgres-operations`
- `framework-integration`
- `fullstack-qa`
- `frontend-master` for ambiguous UI work, direct specialists for focused requests

## Lanes

### Fast lane
Small, local, low-risk work may proceed directly with verification.

### Planning lane
New apps, major features, rebuilds, migrations, auth changes, destructive data changes, and large refactors use inspection, minimal documentation, a plan, confirmation for material unapproved decisions, implementation, and verification.

## Design objective
Autonomous inside approved boundaries; explicit approval before crossing consequential product, backend, data, contract, or destructive boundaries.
