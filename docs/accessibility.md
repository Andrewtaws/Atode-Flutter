# Accessibility: WCAG 2.2 Level AA

Atode must meet WCAG 2.2 Level AA. This page lists each AA success criterion, how the app meets it, and how that is checked. "Test" means an automated test in `test/` that runs on every pull request. "Phone" means it still needs checking by hand on a real phone with TalkBack and VoiceOver (build plan block 17).

Last full pass: block 16, 18 Dec 2026.

## Perceivable

| Criterion | How Atode meets it | Checked by |
|---|---|---|
| 1.1.1 Non-text content | Illustrations and the wordmark are hidden from screen readers; icons inside buttons are decorative and the button has a text label. | Test (labelled tap targets), Phone |
| 1.2.x Time-based media | No audio or video. | n/a |
| 1.3.1 Info and relationships | Screen titles and card headings are headings. Choices are radio groups with a group label. Text fields have labels. Each note on the review list reads as one button. | Test |
| 1.3.2 Meaningful sequence | Reading order is set: title, help, back, content, main button. | Test (traversal order) |
| 1.3.3 Sensory characteristics | Instructions never rely on shape, colour or position alone. | Review |
| 1.3.4 Orientation | Works in portrait and landscape. | Test (landscape at 200% text) |
| 1.3.5 Identify input purpose | No fields ask for personal details. | n/a |
| 1.4.1 Use of colour | Selected choices also get a thicker edge and a filled dot; errors are in words. | Test |
| 1.4.2 Audio control | No audio. | n/a |
| 1.4.3 Contrast (minimum) | All text is at least 4.5:1, including muted text on lilac and sticky-note colours. | Test (token ratios and on-screen text) |
| 1.4.4 Resize text | Everything works at 200% text. | Test (every screen) |
| 1.4.5 Images of text | None; all text is real text in Inter. | Review |
| 1.4.10 Reflow | A 320 wide screen at 200% text scrolls only up and down, with nothing cut off. | Test (every screen, with data) |
| 1.4.11 Non-text contrast | Control edges and the focus outline are at least 3:1. | Test (token ratios) |
| 1.4.12 Text spacing | Text is never in fixed-height boxes, so wider spacing grows the layout. | Review, Phone |
| 1.4.13 Content on hover or focus | No tooltips or hover content. | n/a |

## Operable

| Criterion | How Atode meets it | Checked by |
|---|---|---|
| 2.1.1 Keyboard | Tab reaches every control on every screen. | Test (every screen, with data) |
| 2.1.2 No keyboard trap | Tab moves on from every control, including text fields and the time picker. | Test, Phone |
| 2.1.4 Character key shortcuts | None. | n/a |
| 2.2.1 Timing adjustable | Nothing times out. Messages that need an action stay until dismissed. | Test |
| 2.2.2 Pause, stop, hide | Nothing moves or updates on its own. | n/a |
| 2.3.1 Three flashes | Nothing flashes. | n/a |
| Reduced motion (beyond AA) | With the phone's "remove animations" setting on, screens change with no animation. | Test |
| 2.4.1 Bypass blocks | Each screen is short; "I need help now" is first after the title. | Review |
| 2.4.2 Page titled | Every screen's title names the screen for screen readers. | Test (every route) |
| 2.4.3 Focus order | Focus follows the reading order. | Test |
| 2.4.4 Link purpose | Links say where they go, such as "I’ll look at these tomorrow". | Review |
| 2.4.5 Multiple ways | Small app; Home links to every part, and help is on every screen. | Review |
| 2.4.6 Headings and labels | Headings and labels describe their content. | Review |
| 2.4.7 Focus visible | Buttons, fields, choices and notes get a 3px ink outline when focused. | Review, Phone |
| 2.4.11 Focus not obscured | The focused control is scrolled into view, never under the bottom button. | Test (every screen) |
| 2.5.1 Pointer gestures | Everything is a single tap. | n/a |
| 2.5.2 Pointer cancellation | Actions run on release (Flutter default). | n/a |
| 2.5.3 Label in name | Spoken names start with the visible text. | Review, Phone |
| 2.5.4 Motion actuation | Nothing uses motion. | n/a |
| 2.5.7 Dragging movements | No dragging. | n/a |
| 2.5.8 Target size | Every control is at least 48 by 48. | Test (every screen, 100% and 200% text) |

## Understandable

| Criterion | How Atode meets it | Checked by |
|---|---|---|
| 3.1.1 Language of page | The app is English (UK). | Review |
| 3.1.2 Language of parts | No other languages. | n/a |
| 3.2.1 On focus | Focus never changes anything. | Review |
| 3.2.2 On input | Choosing an option never moves on by itself; the time picker opens only from "Change time". | Test |
| 3.2.3 Consistent navigation | Back and "I need help now" are in the same place on every screen. | Test |
| 3.2.4 Consistent identification | The same action has the same name everywhere. | Review |
| 3.2.6 Consistent help | "I need help now" is on every screen, top right. | Test (every route) |
| 3.3.1 Error identification | Errors are said in words beside the field or choices. | Test |
| 3.3.2 Labels or instructions | Fields and choice groups have labels; optional fields say so. | Test |
| 3.3.3 Error suggestion | Errors say what to do, such as "Pick a topic or add a few words". | Test |
| 3.3.4 Error prevention | Nothing legal or financial. Parking can be undone from the ticket. | n/a |
| 3.3.7 Redundant entry | Nothing is asked twice; edits start from what was entered. | Test |
| 3.3.8 Accessible authentication | No sign-in. | n/a |

## Robust

| Criterion | How Atode meets it | Checked by |
|---|---|---|
| 4.1.2 Name, role, value | Buttons, switches, radio choices, tabs and fields expose their role and state. | Test |
| 4.1.3 Status messages | Parking, errors and failed calls are announced without moving focus. | Test |

## Still to check on a real phone (block 17)

- TalkBack (Android) and VoiceOver (iPhone): read every screen in order, and do a full park and review with the screen reader on.
- A Bluetooth keyboard and Switch Access: Tab order and the focus outline.
- The largest system font size and display size together.
- The reminder notification read aloud on the lock screen.
