# Glossary

Terms used across the herdr-review documentation.

- **Annotations** — the review comments authored by the user inside the review
  tool and delivered to the caller agent.
- **Caller agent** — the agent of the pane that invoked the review action; it
  receives the annotations when present.
- **Caller pane** — the pane that invoked the review action; it is the delivery
  target.
- **Canonical block format** — the annotation text delivered to the agent: a
  `## <path>:<line> (<side>)` header followed by comment body lines, blocks
  separated by blank lines.
- **Catalog** — the three supported review tools: `lumen`, `revdiff`, and
  `tuicr`.
- **herdr** — the host that starts the plugin as an action or as a pane and
  whose CLI the plugin calls back through `HERDR_BIN_PATH`.
- **Hold** — the pane-mode pause that prints
  `herdr-review: press Enter to close` and reads one line from stdin so a
  message stays readable.
- **Outcome** — one of the four results of a finished review tool run:
  `Deliver`, `NoAgent`, `NoAnnotations`, or `Failed(rc)`.
- **Output file** — the `.out` file under the state directory that holds the
  annotations collected from one review.
- **Review pane** — the plugin pane, opened as a tab, in which the chosen review
  tool runs.
- **Review scope** — what the review tool is about to review: one of the five
  modes selected from read-only git probes.
- **Review tool** — one of the human diff-review TUIs in the catalog.
