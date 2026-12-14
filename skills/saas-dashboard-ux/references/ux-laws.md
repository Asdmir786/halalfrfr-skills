# UX laws in product workflows

Start with the user's task, the decisions it requires, and the mistakes that would matter. Select the principles that solve a visible problem. Verify the result in the rendered workflow with realistic content, permissions, and screen sizes.

## Attention, grouping, and choice

| Principle | When it helps | Example and review check |
| --- | --- | --- |
| Von Restorff effect | A primary action, selection, or urgent exception competes with neighboring elements. | Give the current invoice action stronger emphasis than secondary actions. Use a label or another cue alongside status color. Check that the next valid action and any urgent exception remain identifiable on mobile. Reserve badges for useful distinctions. |
| Occam's Razor | Several flows can accomplish the same task with the same safeguards. | Remove a duplicate navigation layer or an unnecessary confirmation for a reversible action. Verify that the simpler flow preserves permissions, important details, and recovery. |
| Hick's Law | Operators face too many similar choices at once. | Surface common sort options beside the results. Group rare filters under a labelled control, retain keyboard access, and show resulting scope when the control is closed. |
| Law of Proximity | The relationship between neighboring items matters. | Keep a field, its label, and its error together. Keep a row action near the affected record. Verify that visual grouping and programmatic reading order agree. |
| Law of Common Region | Related information needs a stronger boundary than spacing alone. | Use a labelled fieldset for shipping details or a discrete section for payment terms. Use a surface or border when it adds meaning. Check that the groups survive narrow layouts without nested containers obscuring hierarchy. |
| Law of Closure | An incomplete visual shape can be understood from the surrounding cues. | A partial next gallery item can also act as a scroll cue. Provide a clear way to advance and keep essential content and actions available without guessing or relying on a clipped preview. |
| Fitts's Law | A frequent action is small, remote, or hard to select. | Increase the usable hit area of a small icon and place the control close to its record or work surface. Check target size, spacing, and keyboard focus against the accessibility baseline. |
| Change blindness | A change can be missed after a refresh, reorder, or transition. | Preserve the selected item and briefly highlight the updated row. Pair any animation with visible state and an appropriate accessible announcement. Check rapid updates and reduced motion. |

## Inputs, waiting, and completion

| Principle | When it helps | Example and review check |
| --- | --- | --- |
| Postel's Law | People enter equivalent formats in a human-facing form. | Accept harmless formatting differences in a phone or postal field where the format is unambiguous. Show the standardized value and keep the server's validation authoritative. Preserve credentials, identifiers, signed payloads, and security-sensitive fields according to their exact contracts. Flag ambiguous input for correction. |
| Tesler's Law | The product has trusted information that can remove work from the user. | Prefill billing details after a customer is selected. Make inferred values reviewable and editable where the business rules permit. Check stale source data and server-side authorization. |
| Doherty threshold | An interaction needs to feel responsive while work continues. | Acknowledge the action promptly and measure actual responsiveness. Use latency data and relevant device conditions. Treat the commonly cited 400 ms figure as a heuristic and use current metric guidance for budgets. |
| Goal-gradient effect | A person is working through visible steps toward a known outcome. | Show completed onboarding steps or a measured upload percentage. Use a pending state or real milestones when completion cannot be measured. Verify that progress reflects work completed and that users can resume where the workflow supports it. |
| Peak-end rule | A long or important workflow needs a useful finish. | End an order or approval flow with a clear outcome, the record it affected, and an available next step. Verify that pending, complete, and failed outcomes each read correctly. |
| Perceived effort or labor illusion | Real background work benefits from a status explanation. | Show actual stages for a report build or import when the system can observe them. Keep an indeterminate pending state when it cannot. Avoid manufactured waiting, invented stages, and cosmetic progress. |

## Additional checks for operational interfaces

| Principle | Example and review check |
| --- | --- |
| Jakob's Law and consistency | Use familiar behavior for navigation, forms, tables, and dialogs. Preserve established project shortcuts and patterns where users rely on them. |
| Recognition over recall and chunking | Keep active filters, selected workspace, choices, and relevant context visible. Break complex forms into meaningful groups. Use the task and content to decide group size. |
| Error prevention, recovery, and user control | Prevent invalid combinations early, preserve valid input after a recoverable error, and make the next step clear. Offer undo for reversible actions where supported. Explain the specific consequence before an irreversible action. |

## Worked examples

- **Invoice screen.** Group totals, currency, and payment terms. Give the next available action clear priority. Keep filters discoverable and expose the active scope. Check saved, pending, stale, denied, empty, and narrow-screen states.
- **Checkout.** Keep each field close to its label and errors. Group contact, shipping, and payment information semantically. Prefill reviewable values from the user's selection. Keep the total and final action visible and announce the resulting state.
- **Verification code.** Use a labelled field, allow full-code paste and supported autofill, and keep Confirm and Resend easy to find. Explain expiry and retry when relevant. Show success after verification and respect the project's established authentication flow.
- **Gallery or catalog.** Use a visible next-item cue only when it helps discovery. Supply labelled controls and preserve the logical focus order, including when motion is reduced.

For authoritative criteria and further reading, use [Laws of UX](https://lawsofux.com/), [Nielsen Norman Group usability heuristics](https://www.nngroup.com/articles/ten-usability-heuristics/), [WCAG 2.2](https://www.w3.org/TR/WCAG22/), [W3C progress indicators](https://www.w3.org/WAI/ARIA/apg/practices/range-related-properties/), and [Interaction to Next Paint](https://web.dev/articles/inp).
