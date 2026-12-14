---
name: frontend-master
description: Route ambiguous or cross-cutting frontend requests after inspecting the existing UI, evidence, and project conventions.
---

# Frontend Master

1. Identify the requested outcome and inspect only relevant project instructions, observed UI, existing components and tokens, behavior, target viewports, and any supplied reference. Honor the project's current frontend instructions and the user's scope. Preserve working behavior and contracts unless the request changes them.
2. Choose the one primary specialist that owns the outcome using the [routing table](references/routing-table.md). Load supporting specialists only for a distinct requirement or material risk. For projects that require this router for every edit, use the fast path for a clear small change by opening the one applicable specialist and verifying the result.
3. Start meaningful UI implementation with the [initial quality check](../ai-slop-guard/references/implementation-quality.md). Use the full AI Slop Guard for a focused generic-UI review or when broad template artifacts need remediation. Keep baseline accessible markup, keyboard behavior and state handling during implementation.
4. Reuse compatible components and primitives, preserve the design target, and verify current APIs when relevant. A plain visual target, design-tool workflow and new creative concept have different owners. Use the matching workflow. Advanced motion, GSAP, 3D and new dependencies need a task-specific reason or detected project use.
5. Run relevant project checks and use visual QA for meaningful rendered changes when available. Check responsive layout, important states and impact on working behaviors. Report genuine gaps in evidence.

For an app-wide SaaS review, route to [SaaS Dashboard UX](../saas-dashboard-ux/SKILL.md) and reconcile the requested coverage against the application's own routes and roles.

Use [workflow examples](references/workflow-recipes.md) or [conflict resolution](references/conflict-resolution.md) for a decision the routing table does not settle.
