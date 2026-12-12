# Behavior specification

What `herdr-review` does, as observable scenarios: how herdr invokes it, how it
picks and runs a review tool, and what it reports back to the agent. Terms are
in the [glossary](../glossary.md).

## Capabilities

- [Annotation delivery](annotation-delivery.md) — turns the review tool's result
  into a capped prompt for the caller agent
- [Comparison freshness](comparison-freshness.md) — the monthly check that keeps
  the README comparison's releases and links true
- [Mode dispatch](mode-dispatch.md) — selects action or pane mode from the
  plugin environment and holds a failing pane open
- [Placement configuration](placement-config.md) — reads `placement` and
  `direction` from config.toml with forgiving defaults
- [Public positioning](public-positioning.md) — the sourced, dated README
  comparison with five other review plugins
- [Review launch](review-launch.md) — opens the review pane, the tool picker, or
  the setup popup for the repository
- [Review scope selection](review-scope-selection.md) — classifies the
  repository and maps it to the review tool's arguments
- [Review tool picker](review-tool-picker.md) — chooses among several installed
  review tools in a compact popup
- [Reviewer execution](reviewer-execution.md) — runs the chosen review tool and
  collects its annotations
- [Setup dialog](setup-dialog.md) — the read-only guidance shown when no review
  tool is installed

## Out of Scope

- Installing or configuring a review tool: the setup dialog only shows guidance.
- Authoring annotations: the user writes them inside the review tool.
- Selecting a tool through the obsolete `tool` config key.
- Theme-dependent colors in the picker and the setup dialog.
