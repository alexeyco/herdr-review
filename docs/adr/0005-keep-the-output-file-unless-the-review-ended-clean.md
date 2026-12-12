# Keep the output file unless the review ended clean

## Context

A review can end in four ways: delivered, nothing collected, no agent to deliver
to, or a failure. The user must never lose annotations they wrote, and a pane
that closes on exit must not swallow the reason.

## Decision

The output file `reviews/<pid>-<ms>.out` is created empty before the tool runs.
It is removed only after a successful delivery and when nothing was collected;
every other path — tool failure, no agent, delivery failure, adapter or write
failure, a killed child — keeps it and prints its path. Paths that need the user
to read the line hold the pane until Enter. On the two clean endings the pane
first focuses the caller's tab and then closes its own pane, because the close
kills the process; both steps are best effort. Kept files are pruned at the next
pane start once they are 7 days old.

## Status

Accepted. Reconstructed on 2026-12-12 from `src/features/review/mod.rs`,
`src/features/review/outcome.rs`, `src/adapters/herdr.rs`, and the delivery and
retention specifications.

## Consequences

- A failed review leaves evidence with a printed path; the user can read or
  paste it into the agent by hand.
- Closing the review pane while the tool runs is the cancel path: nothing is
  delivered and whatever the tool flushed stays until pruned.
- Focus returns to the caller's tab on success only; hold and error paths leave
  focus where it is, so the user reads the message.
- The state directory grows by kept files only; with no directory from herdr the
  system temp directory is used.
