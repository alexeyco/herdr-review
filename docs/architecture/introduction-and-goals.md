# 1. Introduction and Goals

`herdr-review` is a herdr plugin that runs a code-review tool in a new herdr
pane and hands the annotations the user wrote in it to the agent in the pane
that asked for the review. One binary plays four roles, chosen by the
entry-point variables herdr sets: the `open` action routes by the installed
tools, the `setup` popup tells a user without any tool how to install one, the
`picker` popup chooses between several, and the `review` pane runs the tool and
delivers its result. A fifth, internal role — a detached helper — closes the
picker popup and focuses the new tab (`src/main.rs`, `herdr-plugin.toml`).

## Goals

- Review what is there — read-only git probes pick the scope: uncommitted
  changes when the tree is dirty, otherwise the diff against the first existing
  of `origin/HEAD`, `origin/main`, and `origin/master`. Nothing is staged or
  mutated.
- One shape for three tools — annotations from revdiff's output file, tuicr's
  review session, and lumen's stdout export reach the agent in one canonical
  block format, whatever tool wrote them.
- Deliver to the right pane or keep the evidence — the annotations go to the
  agent pane that was focused when the action ran; without an agent, or on any
  failure, the output file stays on disk and its path is printed.
- Never fail silently in a pane — a pane-mode error prints its line and holds
  the pane until Enter, because herdr closes a plugin pane when its process
  exits.
- Need no configuration — the tool catalog is fixed and `config.toml` holds two
  optional keys; every problem in the file degrades to defaults with a warning.
- Build and test with one gate — `make check` runs format, lint, the spec check,
  189 unit and 50 end-to-end tests, and the release build.

## Quality Goals

| Quality                      | Concrete target, measurable                                                                                  | Scenario in §10 |
| ---------------------------- | ------------------------------------------------------------------------------------------------------------ | --------------- |
| Scope is read-only and right | Seven probes in a fixed order, none writing; 50 end-to-end tests build real repositories in a temp directory | Q1              |
| Delivered text is canonical  | Every tool's annotations become the block format; the prompt is capped at 65 536 bytes on a UTF-8 boundary   | Q2              |
| Nothing is lost on failure   | The output file is kept on every failure path and removed only after delivery or when empty                  | Q3              |
| Exit status is 0 or 1        | A tool's exit code, including revdiff's 10, is an outcome and never the binary's status                      | Q4              |
| Routing by installed count   | Zero, one, and several installed tools open setup, the review pane, and the picker                           | Q5              |

## Stakeholders

- **Users** — who review a diff in a dedicated tool and want the annotations to
  reach their agent.
- **Agents** — the LLM agents running in herdr panes, which receive one prompt
  per review; the plugin does not inspect the agent kind.
- **herdr** — the host that starts the roles, owns panes and tabs, and carries
  the prompt; the plugin talks to it only through its CLI and one socket call.
- **Maintainers** — who keep three external tools' contracts working.
