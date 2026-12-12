# Route by the installed tools, never by configuration

## Context

Three tools can run the review. The plugin could let the user name one in
`config.toml`, or look at what is installed and ask only when the answer is not
obvious. An earlier version had a `tool` key.

## Decision

The action scans `PATH` for the fixed catalog — `lumen`, `revdiff`, `tuicr` —
and routes by count: zero opens the setup popup, one opens the review pane with
that tool, several open the picker. The `tool` key is ignored. The config file
keeps only `placement` and `direction`; it is read once per action, and an
unknown value, a refused `popup` placement, a missing file, or a parse error
warns and falls back to the defaults.

## Status

Accepted. Reconstructed on 2026-12-12 from `src/adapters/tool.rs`,
`src/settings.rs`, `src/features/review/action.rs`, and the tool selection and
settings specifications.

## Consequences

- A user with one tool never sees a dialog; a user with none gets install
  guidance instead of an error.
- The picker is the only place a choice is made, and it remembers the last one
  in `last-review-tool`.
- A config problem never prevents a review; the worst case is a tab instead of a
  split, with a warning in the action log.
- Installing a second tool changes the user's flow: the picker appears.
