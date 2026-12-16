# Overlays and feedback

Infer what the user needs to learn or do from the trigger, current screen, outcome, and available design-system primitives. If that is clear, choose and implement the pattern without asking the user to supply its name. Ask a focused question if the trigger or intended outcome is missing and the answer would materially change the implementation. Use any pattern or component the user names explicitly. When asked to remove or replace one, update the identified flow and verify the underlying action still works.

| User need | Pattern and behavior |
| --- | --- |
| Explain an unfamiliar control with a short hint | Tooltip on hover and keyboard focus. Keep the control independently named. Use visible help when users need the information to complete the task. |
| Edit a small set of options anchored to a control | Popover for compact content or filters. Prefer a menu for a list of commands and inline controls for frequent, central options. |
| Confirm a routine outcome while work continues | Inline status or a brief toast. Announce the outcome appropriately without moving focus. Keep essential information and required actions available in the UI. |
| Keep an issue or next step visible | Inline field error for local problems. Use a persistent banner when the issue affects a section or the whole page. |
| Inspect or edit alongside the current view | Drawer or inline side panel when the surrounding context helps. Make the focus model match whether the rest of the page remains usable. |
| Offer a compact task near the bottom of a touch layout | Bottom sheet when it fits the task and layout. Provide a visible dismiss control in addition to any swipe gesture. |
| Complete a focused task that requires pausing the rest of the page | Modal dialog. Use the existing accessible dialog primitive or native dialog where suitable. Name the dialog, manage focus, and restore it to the trigger or next logical location. |
| Ask for an explicit decision before a consequential action | Confirmation dialog when a user decision is needed before proceeding. Name the action and consequence. A reliable undo can be appropriate when recovery is safe and confirmation was left to the implementation. |

For cookie or tracking preferences, establish the applicable control from the [public-site launch checks](../../project-intake-and-docs/references/public-site-launch.md) before choosing its UI.

Verify the actual trigger, outcome, and dismissal through the normal flow. Check keyboard and touch controls where applicable. Use the project's existing accessibility primitives for focus, dismissal, and announcements. See [focus, dialogs, and dynamic UI](../../frontend-accessibility/references/focus-dialogs-dynamic-ui.md), the [WAI-ARIA modal dialog pattern](https://www.w3.org/WAI/ARIA/apg/patterns/dialog-modal/), and [status message guidance](https://www.w3.org/WAI/WCAG22/Understanding/status-messages.html).
