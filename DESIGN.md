# Daymark visual direction

## World

Daymark is a pocket practice register: routines appear as entries, check-ins are date marks, and the weekly recap reads like a small attendance ledger. The metaphor supports both the daily task and the history without turning the interface into a literal paper prop.

## Surface mode

Operate. The user should be able to find today's routines, mark one complete, and understand this week's progress at a glance.

## Material and color

Use Material 3 structure and controls, with warm off-white surfaces, deep forest ink, and restrained clay and blue accents. Status uses color plus a check mark or label. Avoid texture, decorative gradients, and arbitrary shadows.

## Typography

Use Material's type roles, with a clear headline for the current day, medium-weight routine names, and compact labels for dates and categories. Keep body copy readable at system text scale.

## Composition and navigation

On phone, place three destinations in a Material navigation bar: Today, Routines, and Insights. On wide layouts, use a NavigationRail. Today starts with the date and a simple completion summary, then a seven-day selector and routine rows. Keep completion controls visible on each row. Insights uses a seven-day comparison with explicit counts and a denominator.

## Controls and states

Use Material text fields, chips, buttons, dialogs, and snackbars. Support loading, error, empty, selected-day, checked, and unchecked states. First-run routines and history are marked as sample data. Destructive deletion requires confirmation.

## Responsive and accessible behavior

Keep phone content in a readable centered column on wide screens. Controls meet 48 dp touch targets; date and completion states have semantic labels. Respect system text size and theme mode. A static brand palette is used in both light and dark themes.

## Direction decision

The user delegated the visual direction while asking for a complete portfolio project. The chosen direction is a practice register because its visible date marks explain the core task, and its row-based structure can scale from today's check-in to weekly history. This is a code-first implementation; no visual mockup is treated as a specification.

## Concept review

Grounded directions considered: a weekly planner, a daily checklist, a fitness log, a garden-tending journal, a practice attendance register, a library reading log, and a travel log. The practice attendance register was the assigned direction for this build.

- A transparent tabbed reference manual scored lower for audience identification and routine tracking clarity. Keep the useful discipline of making each status visibly distinct.
- A star atlas scored lower for audience identification and task clarity. Keep its disciplined date ordering and consistent scale in the weekly chart.
- A gridded type specimen was competitive: its grid explains dates clearly, but the product should not make grid construction the user's task. Keep the calendar marks aligned and easy to compare.
- A dense Japanese module mosaic scored lower for audience identification and calm daily check-ins. Keep its compactness only in supporting analytics, never at the cost of legible labels.
- A streaming catalog wall scored lower on both axes because hidden tile details would obscure the completion action. Keep focus on one visible action per routine.
- A variable-font specimen scored lower on both axes because changing type axes does not help a daily habit check-in. Keep its type hierarchy discipline without adding unrelated controls.

The direction's risk is that a ledger can feel like data entry. The interface keeps the action small, uses plain routine language, and treats the register as an organizing structure rather than a required metaphor in every label.
