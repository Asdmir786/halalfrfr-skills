---
name: testing-release-quality
description: Verify release readiness, migration safety, test evidence, rollout and rollback for production changes.
metadata:
  family: halalfrfr
  version: "4.0.0"
---


# Testing and Release Quality

Testing exists to prove important behavior and protect future change, not to maximize test count.

Fullstack-qa owns cross-layer functional verification. Use this skill for release evidence and the deployment decision.

## Risk-Based Test Selection

### Unit tests

Use for pure calculations, validation helpers, state transitions, policies, formatters, and other deterministic logic.

### Integration tests

Use for database constraints, transactions, repositories, authorization, modules/services, queue behavior, provider adapters, and API behavior with real framework boundaries.

### Contract tests

Use for request/response schemas, generated clients, errors, webhooks, and compatibility between independently deployed frontend and backend.

### End-to-end tests

Use for critical user journeys and cross-layer behavior. Keep them focused on high-value flows rather than duplicating every unit case.

### Visual tests

Use rendered screenshots and visual regression for design-system components, key routes, and high-risk responsive layouts. Inspect ordinary laptop height, not only large desktop width.

## Mandatory Negative Tests

For protected SaaS behavior include cases such as:

- unauthenticated;
- unauthorized role;
- wrong tenant or branch;
- missing entitlement;
- invalid workflow transition;
- duplicate/replayed request;
- provider failure;
- partial data or network failure;
- expired session or link.

## Frontend State Matrix

Verify where relevant:

- default;
- loading/skeleton;
- empty;
- error and recovery;
- partial/stale;
- disabled/pending;
- permission denied;
- plan unavailable;
- long labels and content;
- large data;
- reduced motion;
- keyboard and visible focus;
- mobile, tablet, laptop, and desktop.

## Verification Order

Use repository commands. A normal order may be:

1. formatting/lint;
2. type checking/static analysis;
3. targeted unit/integration tests;
4. database/migration validation;
5. production build;
6. relevant end-to-end flows;
7. visual/accessibility/performance checks;
8. dependency/security checks.

Do not invent command names. Read package scripts, composer scripts, CI, and `AGENTS.md`.

## Test Data

Use factories/fixtures and realistic states. Do not copy production secrets or personal data into tests. Make time, randomness, and provider behavior controllable.

## Flaky Tests

Do not retry away uncertainty. Identify nondeterministic clocks, network dependencies, race conditions, shared state, and brittle selectors. Use stable user-visible selectors and deterministic fixtures.

## Release Readiness

When a release changes an authentication, authorization, tenant, token, input, or infrastructure trust boundary, verify the [applicable security controls](../application-security/references/security-checks.md) with actual code, configuration, or test evidence. Include the ordinary success path and denials relevant to the changed boundary. Record failed or unverified material controls in the release decision. Mark irrelevant technologies inapplicable.

For changes to hosting, networking, workload identity, or deployed data access, document the relevant [cloud and data boundary evidence](../application-security/references/cloud-and-data-boundaries.md).

For a public launch or material changes to tracking, collection, sales, or disclosures, record the evidence from the [public-site launch checks](../project-intake-and-docs/references/public-site-launch.md). When changing public indexable routes, include the [public-route checks](../frontend-ui-engineering/references/public-route-checks.md).

For releases that add model access or change its data access, tool permissions, or paid usage, verify the relevant [AI feature boundaries and budgets](../application-security/references/ai-feature-safety.md).

Before release verify:

- environment variables and secrets;
- migration and backfill order;
- frontend/backend compatibility window;
- queue workers/scheduler;
- health checks;
- logs and error monitoring;
- backups and restore expectations;
- smoke tests;
- rollback or forward-fix;
- known limitations.

## Evidence Report

Use the [verification evidence guide](../fullstack-qa/references/verification-evidence.md) to tie release claims to their source revision, build artifact, or deployment. Confirm that reused evidence still covers the inputs and environment relevant to the claim.

Report exactly:

- commands run;
- tests passed/failed/skipped;
- routes and viewports inspected;
- migration/security checks;
- remaining uncertainty.

Do not say `all good` when a required check was not available or did not run.
