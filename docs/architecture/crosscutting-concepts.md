# 8. Crosscutting Concepts

## Error Policy by Mode

A pane-mode error prints `herdr-review: <message>`, then
`herdr-review: press Enter to close`, waits for one stdin line, and exits 1,
because herdr closes a plugin pane as soon as its process ends. Action-mode
errors print the line and exit 1 at once. Warnings are one line prefixed
`herdr-review: warning: ` and never change an exit status. The binary's exit
status is always 0 or 1; a tool's exit code is an outcome, never the status
(`src/main.rs`).

## Environment Contract

The action is the only role that reads `HERDR_PLUGIN_CONTEXT_JSON`. It injects
what the panes need as `--env` pairs of its own `plugin pane open`: the review
pane gets `HERDR_REVIEWS_DIR`, `HERDR_REVIEW_TOOL`, and the three
`HERDR_REVIEWS_CALLER_*` values; the picker gets the installed tool ids, the
placement and direction, and the same caller values. No pane reads the context
and there is no forwarding hop between panes (`src/adapters/herdr.rs`).

## Directory and Caller Resolution

The directory is the first non-blank of `worktree.checkout_path`,
`workspace_cwd`, and `focused_pane_cwd`; without any, the action fails with
`no directory in plugin context`. The caller pane and tab fall back to
`HERDR_PANE_ID` and `HERDR_TAB_ID`; the caller agent has no fallback, so a
review without it ends as `NoAgent` (`src/features/review/context.rs`).

## Settings Load Once and Never Fail

`config.toml` is read once per action, after the context parse and before any
pane open, from `HERDR_PLUGIN_CONFIG_DIR` or
`herdr plugin config-dir alexeyco.review`. Unknown values, a refused `popup`
placement, and an unparsable file warn and fall back to defaults
(`src/settings.rs`).

## PATH-Only Tool Resolution

Discovery and the spawn resolve a tool the same way: the first `PATH` entry, in
order and with empty entries skipped, that holds an executable regular file
named after the tool, canonicalized to an absolute path. There is no override
variable. The resolved path is used immediately before the spawn, because the
pane process may run with a different `PATH` than the action
(`src/adapters/tool.rs`).

## Canonical Annotation Format

Every tool's annotations become blocks of a header `## <path>:<line> (<side>)`
followed by body lines, separated by blank lines. revdiff's output already has
that grammar; tuicr JSON and lumen's export are converted, with terminal escape
sequences stripped from lumen's capture. The delivered prompt is
`Review annotations from <tool>:` plus the blocks, capped at 65 536 bytes on a
UTF-8 character boundary; when truncated it ends with
`output truncated; full annotations kept at <path>`
(`src/features/review/annotations.rs`).

## Retention

The output file `reviews/<pid>-<ms>.out` exists before the tool runs. It is
removed on `Deliver` and `NoAnnotations` and kept on every other path, with its
path in the printed line. Kept files are pruned at the next pane start once
their modification time is 7 days old or older; pruning failures warn and never
abort the review (`src/features/review/mod.rs`).

## Focus Before Close

On a clean ending the pane focuses the caller tab first and closes its own pane
after, because the pane close kills the process at that call. The picker's popup
has the mirror problem: its teardown restores the previous tab, so a detached
helper closes it and focuses the review tab afterwards (`src/adapters/herdr.rs`,
`src/features/picker.rs`).

## Terminal Handling

Both dialogs are ratatui layouts in crossterm raw mode with the terminal's
default colors; neither reads herdr theme configuration. The setup popup is
`60%` wide and 15 rows, the picker 38 by 7 cells, both fixed in the manifest.
