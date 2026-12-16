# Gesture and page transition patterns

Select an effect because it preserves context, explains a relationship, or supports an expressive narrative. Keep high-frequency working routes quick. Stronger treatments suit an intentional moment in a public or editorial surface.

## Shared elements and gestures

| Pattern | Use when | Verify |
| --- | --- | --- |
| Shared element and origin awareness | A card, thumbnail, or selected item opens into its detail view. | The element stays recognizable between states. Back and direct entry produce understandable layouts. Focus follows navigation and the fallback works without the animated bridge. |
| Masked reveal | A boundary gives an introduction or visual change a clear origin. | The final content is readable and reachable even when the animation is skipped. Keep expensive clips or filters bounded. |
| Exaggeration, squash and stretch, and anticipation | A deliberate interaction benefits from a physical quality, for example a playful card or drag preview. | The effect preserves readable labels, stable targets, and immediate control. Offer calmer feedback for frequent operations and reduced-motion users. |
| Arc and depth in flight | An object visibly moves between locations, for example from a card to a collection. | A short arc, scale change, or shadow can clarify separation. Keep the destination clear and preserve the final state during interruption. |
| Rubber-band overscroll | A draggable surface needs soft feedback when approaching its own boundary. | Preserve native page scrolling and make release settle promptly. The gesture has an accessible alternative where the action depends on dragging. |
| Fling or inertia | A gallery or spatial control benefits from momentum after a deliberate gesture. | Users can stop momentum, reach any item with predictable controls, and recover the selection after interruption. |
| Scroll snap | A sequence of discrete items benefits from alignment, for example a product gallery. | Keyboard, touch, wheel, and adjacent controls can all move through it. Test long content, short viewports, and reduced motion. Allow users to move through or leave the sequence freely. |

## Motion Cue Examples

When a card moves to another group, move the card to its destination and let the destination give a brief secondary emphasis if the change would otherwise be missed. The list updates from actual application state and remains usable as soon as the action resolves. With reduced motion, update in place and use a visible status or emphasis. Similar choices apply to a mask that reveals new context or a line draw that traces a route. Pick the effect that communicates the relationship and supply an instant or calm state with the same information.

## Page transition recipes

| Recipe | Sequence and suitable use |
| --- | --- |
| Bending images | A shared image shifts or bends gently while the destination enters from beneath. Use for an image-led editorial or gallery transition with a clear common subject. Offer a static image transition when the effect is unavailable or expensive. |
| Scribble wipe | An original drawn stroke crosses the frame and gives the incoming scene a reveal boundary. Use when handwriting or illustration fits the brand. Have the route render independently of the stroke. |
| Clip reveal | The outgoing view lifts while the destination opens from a small anchor region. Use when a selected tile or defined origin explains where the user is going. |
| Fade and sweep | The current view fades, a soft sweep briefly links the two, and the destination resolves. Use for editorial continuity where there is no natural shared element. |
| Color stack | The outgoing section recedes in scale and tone while the new surface enters from below. Use when distinct color fields communicate chapters in a brand experience. |
| Diagonal clip reveal | A diagonal boundary reveals the destination and can stage a restrained title entrance. Use where the geometry fits the composition and keeps reading order clear. |
| Logo cover | A brief brand cover moves in and clears to reveal the destination. Reserve it for occasional branded moments. Keep frequent navigation and open-in-new-tab behavior direct. |

## Integration and acceptance

1. Specify the trigger, destination, intended cue, duration and easing, fallback, and what happens if the next navigation starts early. Prefer the simplest existing implementation. Consider the browser's View Transition API when its support and the project's routing model fit.
2. Keep navigation and content availability independent of animation playback. Handle slow and failed routes, rapid repeated navigation, direct links, and browser Back and Forward. Temporary overlays and pointer blockers must clear on completion, cancellation, or unmount.
3. Preserve visible focus, accessible names, reading order, and the platform's normal link behavior. Provide keyboard support and a single-pointer alternative for dragging actions where applicable.
4. Under reduced motion, preserve the same content and workflow with an instant or calm alternative. Inspect representative mobile and laptop sizes, profile costly effects, and check ordinary interaction responsiveness alongside frame quality.

See [MDN View Transition API](https://developer.mozilla.org/en-US/docs/Web/API/View_Transition_API), [W3C dragging movements guidance](https://www.w3.org/WAI/WCAG22/Understanding/dragging-movements.html), and [motion performance](motion-performance.md).
