# Read the repository and spawn the tool once on the pane tty

## Context

The review tool needs to know what to review: uncommitted changes, or the diff
against a base. The repository must not be touched, and the tool's TUI must
appear on the pane's terminal the instant the pane opens.

## Decision

The pane runs seven read-only git probes in the review directory — inside a work
tree, HEAD exists, unstaged, staged, untracked, detached HEAD, and the base
chain `origin/HEAD`, `origin/main`, `origin/master` — and maps them to a
`Scope`. The tool binary is resolved from `PATH` only, immediately before the
spawn, and spawned once as a direct child with the review directory as working
directory and its TUI on the pane tty; lumen's stdout alone is piped, because
that is where lumen writes its export. There is no override variable for a tool
binary.

## Status

Accepted. Reconstructed on 2026-12-12 from `src/adapters/git.rs`,
`src/adapters/tool.rs`, `src/features/review/mod.rs`, and the scope selection
and review execution specifications.

## Consequences

- Nothing is staged, stashed, or committed; a failed probe holds the pane with
  `nothing to review` rather than guessing.
- A tool installed after herdr started may be invisible to the pane, because the
  daemon's `PATH` is what counts; the error names the install command.
- Scope arguments differ per tool and are built by the git adapter, so the tool
  adapter only knows argv shapes.
- lumen is the one exception to inherited stdio, and the one path verified by a
  manual spike rather than a test.
