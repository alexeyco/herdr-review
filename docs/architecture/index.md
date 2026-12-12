# Architecture

How `herdr-review` is built: one Rust binary that herdr starts as an action, as
a setup or picker popup, or as a review pane, the parts it is made of, and the
decisions behind them. What the plugin does for the user is the
[behavior specification](../spec/index.md); what to do when it misbehaves is the
[runbook](../runbook/index.md).

- **§1 Introduction and Goals** —
  [introduction-and-goals.md](introduction-and-goals.md)
- **§2 Constraints** — [constraints.md](constraints.md)
- **§3 Context and Scope** — [context-and-scope.md](context-and-scope.md)
- **§4 Solution Strategy** — [solution-strategy.md](solution-strategy.md)
- **§5 Building Block View** — [building-block-view.md](building-block-view.md)
- **§6 Runtime View** — [runtime-view.md](runtime-view.md)
- **§8 Crosscutting Concepts** —
  [crosscutting-concepts.md](crosscutting-concepts.md)
- **§9 Architectural Decisions** —
  [architectural-decisions.md](architectural-decisions.md)
- **§10 Quality Requirements** —
  [quality-requirements.md](quality-requirements.md)
- **§11 Risks and Technical Debt** —
  [risks-and-technical-debt.md](risks-and-technical-debt.md)
- **§12 Glossary** — [glossary.md](../glossary.md)

Not written, by decision: §7 Deployment View. The manifest's `[[build]]` command
builds the one binary with `cargo build --release --locked` and every `command`
entry runs it from the plugin root; the release workflow is described in
CONTRIBUTING.md.
