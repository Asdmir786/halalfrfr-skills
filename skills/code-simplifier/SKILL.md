---
name: code-simplifier
description: Simplify recent changes or user-selected code for readability while preserving observable behavior. Use for focused code cleanup and clarity refactors.
---

# Code Simplifier for Codex

Use the [unmodified Anthropic Code Simplifier agent](references/upstream/agents/code-simplifier.md) for its simplification workflow. Apply that workflow within the function and file scope the user authorized.

- Use the current Codex session and applicable project instructions, including `AGENTS.md` where present. Establish style from the language, neighboring code, and repository checks. Apply the upstream JavaScript and React conventions only where they fit the project.
- Check relevant callers and tests when equivalence is uncertain. Treat error paths, ordering, side effects, authorization, transactions, retries, and concurrency as behavior when applicable.
- Run the closest relevant checks and report meaningful verification gaps. Route a structural change that needs characterization or migration planning to [refactor-existing-codebase](../refactor-existing-codebase/SKILL.md).
