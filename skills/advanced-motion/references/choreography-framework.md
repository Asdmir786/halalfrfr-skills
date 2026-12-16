# Choreography Framework

For substantial animated sequences define the story before defining library calls.

## Trigger

What begins the motion?

Examples:

- page load
- viewport entry
- scroll progression
- click
- state change

## Establish

What should the user understand before transformation begins?

## Focus

Where should attention move?

## Transformation

What visually changes?

## Reveal

What new information becomes visible?

## Resolution

Where does the interface settle?

## Timing Relationships

Decide:

- sequential
- simultaneous
- overlapping
- staggered
- scroll-linked

## Motion Hierarchy

Primary objects may move more prominently.

Supporting elements should not compete for attention.

## Exit

If elements leave, ensure the exit does not leave broken interaction or layout state.

## Worked Example · Service or Project Rows

Start with a readable list of titles, descriptions, and direct links or explicit disclosure controls. If a visual adds useful context, try one treatment, such as revealing a project image as its row enters view. Keep the row's layout predictable and provide the same details through the normal click, touch, or keyboard path. For a short viewport or reduced motion, show a stable list and let users open any preview directly. Test a long list, reverse scrolling, and the moment the effect is interrupted.

## Test

The sequence should still communicate correctly if watched slowly.

If the narrative is only understandable at one exact animation speed, it may be too fragile.
