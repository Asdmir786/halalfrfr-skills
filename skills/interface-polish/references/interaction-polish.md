# Interaction Polish

## Feedback

Every meaningful action should provide timely feedback.

Examples:

- button press
- selection
- expansion
- successful action
- failed action
- loading transition

## Hover

Hover should indicate affordance rather than become a separate visual spectacle.

## Press

Press feedback should generally be fast and small.

## Focus

Keyboard focus should remain clearly visible.

## State Continuity

Transitions should help users understand what changed.

Examples:

- accordion opening from its trigger
- menu appearing from its anchor
- item removal collapsing cleanly
- tab content changing without disorienting motion

## Delay

Avoid unnecessary delays before controls respond.

## Stagger

Use stagger only when sequential reveal improves comprehension or rhythm.

Do not stagger large lists merely because the animation library supports it.

## Motion Distance

Small UI elements usually need small motion distances.

Large travel can make ordinary controls feel slow.

## Patterns by interaction

Choose a pattern for the specific state or relationship the user needs to understand.

| Pattern | Use when | Verify |
| --- | --- | --- |
| Small press scale | A pointer press benefits from a tactile response. Start near the resting scale. A value like `0.97` is a starting example. | The hit area, visual focus, and label stay stable. Activation is immediate for pointer and keyboard users. |
| Stable hover area | The visual part of a control lifts, shifts, or scales on hover. | Hover belongs to the stationary target and applies where the input supports it. Touch interactions and keyboard focus work independently. |
| Tooltip timing | The first tooltip needs a short intent delay and the user moves between related triggers. | Once the group is warm, show the next tooltip promptly. Keep focus behavior and Escape working. Keep essential information available without hover. |
| Origin-aware popover | A menu or popover should read as connected to its trigger. | Enter from the anchor with minimal travel. Exit toward the anchor when it clarifies the connection and the trigger is still present. Positioning, initial focus, and focus return remain correct even during dismissal or retargeting. |
| Immediate routine feedback | A repeated action or keyboard command should stay fast. | Key repeat, Escape, focus movement, and the next action remain available immediately. Give frequent interactions minimal motion. |
| Confirmation pulse | A completed action needs a moment of emphasis. | Pulse once after the system confirms success. Keep a legible status and announce it when useful. A reduced-motion equivalent communicates the same result. |
| Expand in place or swap in place | A row opens, a selection changes, or a control gains detail. | Retain the user's visual anchor and the underlying focus target. Use a short fade or spatial transition when it explains the change. |
| Icon crossfade, blur, or morph | Two recognizable icons represent related states of the same control. | Preserve the accessible label and actual state. Keep the effect bounded and optional. A simple swap or crossfade works when blur or morph adds cost or ambiguity. |
| Stagger and staged focus | A short sequence reveals order or deliberately shifts attention. | Keep the primary item readable and interactive as soon as possible. Related secondary items can recede without losing contrast or focus visibility. Long working lists stay immediately scannable. |
| Rolling number | A modest numeric change benefits from continuity, for example a quantity or count. | Show the true final number and make it available to assistive technology. Financial, urgent, or rapidly updated values remain readable without waiting for an odometer effect. |
| Stable skeleton | Content structure is predictable and reserving space prevents a layout jump. | Loading is understandable, placeholder animation is optional, and error, empty, or pending states take over truthfully. |
| Directional easing | An element arrives, departs, or moves between visible points. | Choose timing for the effect and the project's tokens. Try ease-out for a quick entrance, a short context-appropriate exit, and ease-in-out for visible travel. Use a custom curve when it has a clear purpose. |
| Interruptible state change | A control can be toggled or dismissed before a transition finishes. | Follow the latest intended state on repeated activation, reversal, Escape, or navigation. Clear old visual styles and blocking layers on interruption. |

## Tabs, order, and restored items

| Pattern | Implementation and verification |
| --- | --- |
| Moving tab indicator | Bind the visual indicator to actual selection, using stable tab identity. Keep focus and selection distinct when tabs use manual activation. Check keyboard activation, fast switching, and responsive layout changes. |
| Sorting or dragging | Keep identity attached to each item through position changes. Move the drag preview with the input and make surrounding displacement reflect the tentative destination. Preserve focus and an explicit alternative to dragging. Verify cancel and error handling with the same data and order the user sees. |
| Undo with position restoration | When the action supports undo, restore the same item and return it to its prior visible place when consistent with the active sort and filters. Keep the outcome visible and check focus after restoring or removing the item. |

## Coordinated transitions and optional pointer effects

- Let incoming and outgoing states overlap briefly when it helps explain a swap. Keep only the current state operable and preserve shared identity when the existing animation system supports it. Use directional movement only when it matches meaningful navigation and the interface direction.
- Use the project's motion tokens first. A small scale change or short stagger can be explored as a starting value. Keep routine controls quick and reserve noticeable bounce or stretch for a deliberate cue.
- Keep the accessible name and hit area stable when a label expands. A magnetic effect or cursor spotlight can enhance a pointer interaction when the target stays stationary. The same action and information remain available to touch and keyboard users. Verify the settled state with reduced motion.

As a performance check, profile a shaky animation before applying a fix. Prefer transforms and opacity where suitable, keep animated blur small, and use `will-change` sparingly when profiling shows a benefit. Release the hint when it is no longer needed. See [MDN guidance on will-change](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Properties/will-change).

## Principle

Interaction polish should make the interface feel more direct, not more animated.
