# Verification Evidence

Scale the work to the request and the risk. Keep the evidence in the project's existing test plan, change record, or final summary.

## Establish the check

- For a bug fix, capture the observed failure with the smallest repeatable test or reproduction. Keep the route or entry point, input, and expected behavior stable when rerunning it after the fix. If you cannot reproduce the original failure, report what you observed and what the later check actually proves.
- For a feature or substantial change, pair each material acceptance outcome with an observable result. Exercise the normal entry point and the important error or denial paths. Identify a critical invariant for risky logic, such as a repeated request creating one invoice, and check it across the relevant boundary.
- For a meaningful UI change, record what you clicked or entered and the resulting state. Use [visual QA](../../visual-qa/SKILL.md) for rendering, responsive checks, and screenshots. A screenshot supports visual claims. A browser interaction with a checked outcome supports behavioral claims.

## Match the strength of the check to the claim

For critical calculations or state transitions, state the invariant with concrete inputs, allowed transitions, expected results, and refusal cases. Use the project's existing property-based or model-checking tools when ordinary examples leave a material gap. Record whether the check covered examples, generated samples, or every reachable state of a defined model. Include relevant bounds and assumptions. For sampled checks, record the seed when available.

When it is unclear whether a critical check catches the intended failure, run it against one known-bad case, such as a fixture that violates the invariant or a confirmed reproducible defect. Verify that the expected assertion fails and that setup succeeds. Run the same check against the corrected behavior, then check the closest behavior the change could affect. For invoice idempotency, verify that replaying a key creates one invoice and that distinct keys can still create distinct invoices.

When the strength of a critical test is uncertain and the project already supports mutation testing, use a targeted run in an isolated copy. Record surviving mutations and timeouts separately. A timeout alone provides no evidence that an assertion caught the defect.

## Review and close

When an independent review is requested or useful for a material decision and delegation is authorized, give the reviewer the acceptance criteria, the exact revision or artifact, the relevant diff, and evidence. State which committed, staged, unstaged, and untracked changes the review covers. Provide the actual diff and necessary new files for uncommitted work. Ask for concrete findings with file, behavior, or artifact pointers. Record the disposition of material findings and rerun the affected checks after fixes. If only the implementing agent reviewed the work, report self-review. Record independent review as pending when it was required and could not run.

For each material claim, record the check or command, fixture or conditions that matter, observed result, and available evidence. Mark it passed, failed, unverified, or inapplicable with the reason where needed. For a small change, one or two lines may be enough. For example:

| Claim | Check and conditions | Observed result | Evidence |
| --- | --- | --- | --- |
| Repeating an invoice request creates one invoice | Send the same request twice through the API using one idempotency key | Before the fix, two records. After the fix, both responses refer to the same record. | Integration test and run output |

Bind release evidence to the tested revision, artifact, or deployment when it matters. If relevant code, configuration, dependencies, or environment changes, rerun the affected check or explain why the existing evidence still applies. Keep local tests, CI, and live verification distinct.

If substantial work must resume later, use the project's existing handoff notes to record verified outcomes, open checks, and the next action.
