# AI feature boundaries and budgets

Apply when a feature sends data to a model, allows model-driven actions, or incurs metered AI work. Map the caller, tenant, documents or records involved, model provider, permitted tools, and who bears the cost. Use project and provider constraints to set limits.

## Data and action boundaries

- Treat user content, retrieved material, tool results, and model output as untrusted data. Keep provider secrets and privileged credentials out of model context. Retrieve only records the initiating actor can access and send only the data needed for the task.
- Offer only the tools needed for the current workflow. On the server, validate each action and its arguments, resolve its resource and tenant against trusted identity, and enforce the same permissions and approval rules as the direct product action. Preserve those checks across retries and queued jobs. Give each integration only the access it needs.
- Validate generated structures at the consumer and encode generated text safely for its display context. Model instructions and output filters support these controls. The application enforces permissions regardless of the model response.

## Usage and spend

- Set limits appropriate to the feature for input and output tokens, request rate, concurrent work, elapsed time, retries, and tool steps. Apply limits at the service boundary with per-user, tenant, or service budgets as appropriate. Check quotas before dispatching billable work. Where multiple requests share a hard budget, reserve capacity atomically and reconcile it with actual usage.
- Propagate cancellation where supported and stop dispatching further work when time or budget is exhausted. Distinguish provider alerts from enforced caps. Record usage and denials with redacted logs and give the user an actionable limit or retry message.

## Evidence

Use local fixtures or provider stubs for representative checks. Verify an authorized task succeeds, inaccessible data stays out of model inputs, and a proposed action outside the caller's scope produces no side effect. Verify exhausted budgets stop further billable dispatch even with concurrent requests. Check retries, cancellation, and partial failures where the feature supports them.

See [OWASP prompt injection guidance](https://genai.owasp.org/llm2026/llm012026-prompt-injection/) and [OWASP unbounded consumption guidance](https://genai.owasp.org/llm2026/llm062026-unbounded-consumption/).
