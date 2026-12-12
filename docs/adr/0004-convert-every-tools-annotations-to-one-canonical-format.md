# Convert every tool's annotations to one canonical format

## Context

revdiff writes annotations to a file, tuicr stores them in a review session read
back as JSON, and lumen prints an export to stdout. The agent should get the
same shape of prompt whichever tool the user chose, and a huge review must not
overflow the prompt channel.

## Decision

Each tool has one collection path and one conversion into the canonical block
format: a header `## <path>:<line> (<side>)` followed by body lines, blocks
separated by blank lines. revdiff's output already has that grammar and passes
through; tuicr comments are converted field by field; lumen's export is parsed
after terminal escape sequences are stripped. The delivered prompt is the header
`Review annotations from <tool>:` plus the blocks, capped at 65 536 bytes on a
UTF-8 character boundary; when truncated, it ends with a line naming the kept
file.

## Status

Accepted. Reconstructed on 2026-12-12 from `src/features/review/annotations.rs`,
`src/adapters/tuicr.rs`, and the annotation conversion and delivery
specifications.

## Consequences

- The agent receives one predictable grammar; the plugin stays agnostic of the
  agent kind.
- Conversion is lossy by design: one anchor line and one side per block, and a
  review-level comment without a path is dropped.
- The full review always stays on disk when the prompt was cut.
- Each upstream format change breaks exactly one converter, covered by its own
  stub fixture in the end-to-end suite.
