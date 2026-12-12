# Mode dispatch

## Purpose

Selects which role the single binary plays when herdr starts it, the action or
one of the pane entrypoints, from the plugin environment herdr injects; a run
outside any herdr context is a hard error. Around the dispatch sits the uniform
top-level error policy.

## Global Constraints

- Mode selection: `HERDR_PLUGIN_ENTRYPOINT_ID` of `review`, `setup`, or `picker`
  selects a pane mode; with no entrypoint, a set `HERDR_PLUGIN_ACTION_ID`
  selects action mode; with neither, the run is outside herdr. Blank values
  count as unset.
- Every top-level error prints `herdr-review: <error message>` on stderr and
  exits 1; best-effort warnings use `herdr-review: warning: <msg>`.
- Pane-mode errors hold the pane with `herdr-review: press Enter to close`,
  reading one line from stdin; a closed stdin returns immediately.
- The binary exits with 0 or 1 only.
- Manifest: plugin `alexeyco.review` (`Review`, herdr 0.9.0+, Linux and macOS),
  action `open`, panes `review` (tab), `setup` (popup titled
  `Review tool setup`, width `60%`, height 15), and `picker`; the manifest
  version matches `Cargo.toml`.

## Requirements

### Mode is dispatched purely from the plugin environment

At startup, the binary SHALL select its mode from environment variables,
checking `HERDR_PLUGIN_ENTRYPOINT_ID` before `HERDR_PLUGIN_ACTION_ID`. Trimmed
`review`, `setup`, and `picker` values select pane modes; another non-blank
entrypoint fails. With no entrypoint, a set action id selects action mode; with
neither, fail as outside herdr context. Blank values count as unset.

#### Only the entry-point variable is set

- **WHEN** `HERDR_PLUGIN_ENTRYPOINT_ID` is set to `review` or `setup` and
  `HERDR_PLUGIN_ACTION_ID` is not set
- **THEN** the binary runs that entrypoint's pane mode

#### Unknown entrypoint is an error

- **WHEN** `HERDR_PLUGIN_ENTRYPOINT_ID` is `editor`
- **THEN** the binary fails with
  `unknown plugin entrypoint editor; expected review, setup, or picker`

#### Both mode variables are set

- **WHEN** `HERDR_PLUGIN_ENTRYPOINT_ID` and `HERDR_PLUGIN_ACTION_ID` are both
  set
- **THEN** the binary runs the entrypoint's pane mode, not action mode

#### Neither mode variable is set

- **WHEN** the binary is invoked with neither `HERDR_PLUGIN_ENTRYPOINT_ID` nor
  `HERDR_PLUGIN_ACTION_ID` set
- **THEN** it writes `herdr-review: invoked outside herdr plugin context` to
  stderr and exits 1

#### Whitespace-only entry point with a set action

- **WHEN** `HERDR_PLUGIN_ENTRYPOINT_ID` is set to whitespace and
  `HERDR_PLUGIN_ACTION_ID` is set to a non-blank value
- **THEN** the binary runs action mode

#### Both variables set to blank values

- **WHEN** both mode variables are present but blank or whitespace-only
- **THEN** the binary reports the outside-herdr error and exits 1

### Every top-level error prints on stderr and exits 1; pane-mode errors hold the pane

When any stage returns an error, the binary SHALL print
`herdr-review: <error message>` to stderr and exit 1. Before exiting, if
`HERDR_PLUGIN_ENTRYPOINT_ID` is set (either pane mode, review or setup), it
SHALL hold the pane: print `herdr-review: press Enter to close` and block
reading one line from stdin, so the auto-closing plugin pane stays readable; a
closed stdin (EOF) returns immediately. Action-mode errors exit without holding.

#### Pane-mode error is held for reading

- **WHEN** review or setup pane mode fails at any stage
- **THEN** stderr shows the `herdr-review:` error and the prompt
  `herdr-review: press Enter to close`, the process waits for Enter, then exits
  1

#### Error with closed stdin does not hang

- **WHEN** a pane mode errors and stdin is already at EOF
- **THEN** the hold returns at once and the process exits 1

#### Action-mode error exits immediately

- **WHEN** action mode fails
- **THEN** the error is printed on stderr and the process exits 1 without
  blocking on stdin

### The binary exits with 0 or 1 only

Successful paths SHALL exit 0 by returning normally (no explicit exit call); all
error paths exit 1. Exit codes from review-tool children — including revdiff's
annotations code 10 — are internal outcomes consumed by pane mode and SHALL NOT
become the binary's exit code. Closing the setup dialog (`Enter`/`q`/Esc) is a
success path and exits 0.

#### Success in either mode

- **WHEN** any mode — action, setup dialog (including one closed by any key), or
  review pane — completes without error
- **THEN** the process exits 0

#### revdiff child failure does not leak its code

- **WHEN** a review tool child (for example revdiff exiting 10, or tuicr
  exiting 1) terminates with any code
- **THEN** that code is mapped to an internal outcome, not propagated as the
  binary's exit status

### Output convention distinguishes errors and best-effort warnings

Top-level errors SHALL use `herdr-review: <msg>` on stderr; best-effort warnings
SHALL use `herdr-review: warning: <msg>`. Pane progress SHALL use the
`herdr-review:` prefix; review-scope-selection defines its stdout progress
messages.

#### Best-effort cleanup failure warns rather than fails

- **WHEN** a prune or similar best-effort step cannot complete (for example,
  removing an old review output)
- **THEN** a `herdr-review: warning: ...` line is written to stderr and the run
  continues

### The manifest declares paired action and pane entry points for one binary

`herdr-plugin.toml` SHALL declare plugin `alexeyco.review` (`Review`, herdr
0.9.0+, Linux/macOS), workspace action `open`, and panes `review` (tab) and
`setup` (popup titled `Review tool setup`, width `60%`, height 15). All entries
SHALL use the argv command `["./target/release/herdr-review"]`; the manifest
version SHALL match `Cargo.toml`.

#### Both entry points resolve to the same binary

- **WHEN** the manifest's action and pane entries are compared
- **THEN** all of them declare the identical command array
  `["./target/release/herdr-review"]`, and the binary's environment dispatch
  selects which role the launched process plays

#### Manifest and Cargo versions diverge

- **WHEN** `version` in `herdr-plugin.toml` differs from the version in
  `Cargo.toml`
- **THEN** the CI version-sync check fails the build
