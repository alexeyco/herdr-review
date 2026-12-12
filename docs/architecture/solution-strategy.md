# 4. Solution Strategy

Five decisions carry the goals of §1. Each is recorded with its evidence and
alternatives in [§9](architectural-decisions.md).

1. **One binary, four roles, one helper** — `main` dispatches on
   `HERDR_PLUGIN_ENTRYPOINT_ID` before `HERDR_PLUGIN_ACTION_ID`; an internal
   mode variable selects the detached focus helper before either (ADR 0001). The
   manifest's one `command` serves the action and all three panes.
2. **Route by what is installed** — the action scans `PATH` for the three
   catalog tools and opens setup, the review pane, or the picker by count; the
   obsolete `tool` key is ignored, and every `config.toml` problem degrades to
   defaults (ADR 0002). The user never configures which tool to use.
3. **The repository is read, never written** — seven read-only git probes pick
   the scope; the tool is resolved from `PATH` and spawned as a direct child on
   the pane tty, once per review, with the argv the tool's parser accepts (ADR
   0003).
4. **Collect per tool, convert once** — revdiff's file, tuicr's session, and
   lumen's piped stdout are each read by one adapter and converted to the
   canonical block format; the delivered prompt is capped at 65 536 bytes on a
   UTF-8 boundary and names the kept file when it was truncated (ADR 0004).
5. **Keep the evidence on every failure** — the output file is removed only
   after a successful delivery or when nothing was collected; every other path
   keeps it, prints its path, and holds the pane. On the two clean endings the
   pane returns focus to the caller tab before it closes itself, because the
   close kills the process (ADR 0005).
