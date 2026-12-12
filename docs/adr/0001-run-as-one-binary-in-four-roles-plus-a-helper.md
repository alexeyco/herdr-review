# Run as one binary in four roles plus a helper

## Context

herdr starts the plugin as an action and as three different panes: a review tab,
a setup popup, and a picker popup. After the picker opens the review tab,
something has to close the popup and move focus once the popup's teardown is
over, which no process inside the popup can do.

## Decision

One executable plays every role. `main` checks an internal mode variable,
`HERDR_REVIEWS_INTERNAL_MODE=focus-after-picker`, first; then
`HERDR_PLUGIN_ENTRYPOINT_ID` (`review`, `setup`, or `picker`, anything else is
an error); then `HERDR_PLUGIN_ACTION_ID`, which selects the action; with neither
set the binary refuses to run. Blank values count as unset. The picker spawns
itself a second time as the detached helper, which closes the popup through the
socket and focuses the review tab after the popup is gone. Every `command` entry
in `herdr-plugin.toml` is the same `./target/release/herdr-review`.

## Status

Accepted. Reconstructed on 2026-12-12 from `src/main.rs`,
`src/features/picker.rs`, `src/adapters/herdr.rs`, and `herdr-plugin.toml`.

## Consequences

- One build artifact, one error line format, and one manifest build command
  serve every role.
- The error policy differs by role: panes hold on Enter because herdr closes a
  pane when its process exits; the action exits at once.
- The helper is a fifth invocation of the binary that shares all the code and
  none of the state of the picker.
- An internal variable leaks into the environment contract; a user who sets it
  by hand gets the helper's behavior instead of a pane.
