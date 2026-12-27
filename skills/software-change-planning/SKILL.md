---
name: software-change-planning
description: Plan substantial software changes spanning domains, risky migrations, platform decisions, or rebuilds. Inspect evidence, compare options, sequence delivery, and define verification.
---

# Software Change Planning

Use for work with material cross-domain dependencies, uncertainty, compatibility impact, cost, production risk, or a requested plan. For a clear local task, use the specialist that owns its outcome.

1. Read applicable project instructions and the smallest set of source files, contracts, and deployment facts needed to understand the request. Identify affected users and workflows, behavioral invariants, project decisions, constraint owners, and relevant unknowns. Preserve existing contracts and choices within scope.
2. Define the outcome, what needs a decision, and how to prove it. Find existing capabilities and compare realistic alternatives, including reuse or a narrower change. Evaluate compatibility, maturity, support, security, workload, performance, operating burden, total cost, failure modes, and reversibility. Read [technology decisions](references/technology-decisions.md) when choosing a major technology.
3. Give each concern one owner. Read [ownership and sequencing](references/ownership-and-sequencing.md) for cross-domain work. Use a specialist for a concrete concern only. For a targeted rebuild, record protected behavior and extract mixed-in integration contracts before replacing presentation.
4. Plan safe increments and a verification path. Use native Plan Mode when available and helpful. An audit or planning-only request stops at findings and proposals. Use existing user authorization for work inside scope. Resolve a material decision when it changes the agreed result, external commitments, data ownership, or irreversible operations, and follow applicable project approval rules.
5. For authorized implementation, use the [verification evidence guide](../fullstack-qa/references/verification-evidence.md) to match material outcomes to checks. For high-uncertainty work, test the riskiest assumption early with a small, reversible slice. Verify critical paths, update only useful project records, and report evidence, residual risks, and unresolved checks. Put durable project architecture decisions in the owning project's docs or ADRs.

Use [design briefs and evidence](references/ownership-and-sequencing.md) for legacy rebuilds and undocumented systems. The [decision guide](../halalfrfr-master/references/decision-approval-boundaries.md) covers material scope, cost and operational decisions. Use teaching detail when requested. Explain the user-visible consequences of choices in plain language.
