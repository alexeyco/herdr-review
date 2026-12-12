# 11. Risks and Technical Debt

Each entry names what could go wrong, what it would cost, and how it is handled
today.

- **Three external tools, three undocumented seams** — the collection paths
  depend on revdiff's `--output` and exit code 10, tuicr's `review list` and
  `review comments` replies, and lumen writing its export to stdout while
  drawing on `/dev/tty`. Cost: any upstream change breaks one tool silently.
  Handled by per-tool minimum versions, by stubs in the end-to-end suite, and by
  the lumen spike recorded in CONTRIBUTING.md.
- **lumen's piped stdout is a probed behavior** — the plugin relies on lumen
  rendering its TUI on `/dev/tty` when stdout is not a terminal; this was
  verified by hand on 2.26.0, not by a test. Cost: if lumen changes, its reviews
  fail to start. The spike procedure is the documented check.
- **herdr CLI calls have no timeout** — a hung daemon blocks the action or the
  pane with no way out inside the plugin. Cost: a hung pane. Tracked in the
  [runbook](../runbook/common-failures.md); a plugin API v1 limitation.
- **Focus handling depends on daemon behavior probed once** — the helper that
  closes the popup and the focus-before-close order rest on observations of
  herdr 0.9.5. Cost: a herdr change can leave focus on the wrong tab, which is
  cosmetic but confusing. Mitigated by `min_herdr_version` and warnings on focus
  failures.
- **Pane errors are invisible in the plugin log** — herdr records only the
  action's stderr. Cost: a pane failure has to be read in the pane. Handled by
  holding the pane on Enter; not fixable inside the plugin.
- **tuicr's session lookup is a heuristic** — the adapter predicts a session
  slug from the launch and falls back to listing sessions. Cost: a tuicr change
  to slugs or reply shapes yields `tuicr session lookup failed`. Covered by
  stubs for both paths.
- **A mixed staged and unstaged tree is reviewed as uncommitted changes** — the
  staged-only portion is not shown separately. Cost: a user can miss part of a
  diff. Accepted and documented in the specification.
- **`unsafe` appears 15 times** — all of it sets environment variables in test
  guards, which edition 2024 requires; production code has none. Cost: a rule
  that needs a comment to read correctly.
