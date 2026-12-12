# 6. Common Failures

Symptom, diagnosis, and action for every failure the plugin reports. The action
prints its own stderr to the herdr plugin log:

```sh
herdr plugin log list --plugin alexeyco.review
```

A pane does not: its errors stay in the pane, which holds until Enter so the
line can be read. There is no incident history to rank by yet; the order below
follows how often each path is reached in normal use. Sources: the failure paths
of the code and the scenarios of the [specification](../spec/index.md).

- **`herdr-review: nothing to review`** — symptom: the review pane holds on that
  line; diagnosis: in the repository run `git status --short` and
  `git rev-parse -q --verify origin/main`; both come back empty on a clean tree
  without a base; action: commit or fetch a base, or change something, then
  invoke the action again; escalation: none.
- **The setup dialog appears instead of a review pane** — symptom: a popup with
  install commands; diagnosis: `command -v lumen revdiff tuicr` prints nothing
  on the herdr daemon's `PATH`; action: install one tool with the command the
  dialog shows and restart herdr so the daemon's `PATH` includes it; escalation:
  none.
- **`<tool> not found on PATH; install it with <command>`** — symptom: the
  review pane holds on that line; diagnosis: the same `command -v`, run in a
  herdr pane so it sees the daemon's `PATH`; action: install the tool at or
  above its minimum version and restart herdr; there is no override variable;
  escalation: none.
- **The review is empty or shows the wrong diff** — symptom: the tool opens on
  an empty or partial diff and the pane ends with
  `herdr-review: no annotations`; diagnosis: `git status --short` — a dirty tree
  is reviewed as uncommitted changes, so a staged-only part of a mixed tree is
  not shown separately, and a clean tree is reviewed against the first existing
  of `origin/HEAD`, `origin/main`, `origin/master`; action: fetch the base you
  want, or commit what should not be reviewed, and invoke again; escalation:
  none.
- **`herdr-review: no agent in focused pane; annotations kept at <path>`** —
  symptom: the pane holds on that line; diagnosis: `cat <path>` shows the
  annotations; action: paste them into the agent by hand, or focus an agent pane
  and run the review again; the kept file is pruned after 7 days; escalation:
  none.
- **A tool fails to start or exits with an error** — symptom: the pane prints
  `herdr-review: reviewing <description>`, then
  `failed to run <bin> in <dir>: <err>` or
  `<tool> failed with exit code <rc>; output kept at <path>`, and holds;
  diagnosis: run the tool by hand in that directory; action: fix the tool and
  invoke the action again; escalation: the tool's project, not this plugin.
- **`failed to send annotations to agent pane <target>: <err>; output kept at <path>`**
  — symptom: the pane holds on that line after a successful review; diagnosis:
  `cat <path>` and `herdr --version`, which must be 0.9.0 or newer; action:
  paste the file into the agent by hand; when it repeats, restart herdr;
  escalation: the maintainer, with the path.
- **`no directory in plugin context`** — symptom: the action exits 1 with that
  line in the plugin log; diagnosis: the log command above; action: invoke the
  action from a pane inside a herdr workspace, not from a bare shell;
  escalation: none.
- **`invoked outside herdr plugin context`** — symptom: the binary exits 1 with
  that line when run by hand; diagnosis: none needed; action: invoke the action
  through herdr; escalation: none.
- **`unknown plugin entrypoint <value>; expected review, setup, or picker`** —
  symptom: a pane exits at once; diagnosis: compare the `id` of each `[[panes]]`
  entry in `herdr-plugin.toml` with the three names; action: reinstall the
  plugin from a release; escalation: the maintainer.
- **`herdr did not provide HERDR_BIN_PATH (plugin API v1 contract)`** — symptom:
  a pane fails before any git probe; diagnosis: `echo "$HERDR_BIN_PATH"` prints
  nothing outside herdr; action: run the plugin through herdr and check the
  herdr installation; escalation: the maintainer.
- **`herdr-review: warning: placement "popup" is not supported for the review pane`**
  — symptom: the line is in the plugin log and the review opened as a tab;
  diagnosis: `placement = "popup"` in `config.toml`; action: none needed — this
  is a warning, not a failure; use `tab`, `split`, `overlay`, or `zoomed`;
  escalation: none.
- **`tuicr session lookup failed: <detail>`** — symptom: the pane holds on that
  line after quitting tuicr; diagnosis: run `tuicr review list --repo .` by hand
  and compare with the detail; action: check `tuicr --version` is at least
  0.27.0 and that the session was saved; the empty output file is kept;
  escalation: the maintainer, with the detail.
- **`cannot parse lumen annotation export; raw output kept at <path>`** —
  symptom: the pane holds on that line; diagnosis: `cat <path>` shows what lumen
  wrote; action: check `lumen --version` is at least 2.26.0 and paste the raw
  file into the agent by hand; escalation: the maintainer, with the file.
- **`cannot read revdiff output <path>: <err>`** — symptom: the pane holds on
  that line; diagnosis: `ls -l <path>`; action: fix the permissions of the state
  directory; when revdiff exited 0 this is only a warning and the review counts
  as having no annotations; escalation: none.
- **The action appears hung** — symptom: no pane opens and the action does not
  return; diagnosis: the plugin log shows how far the action got — herdr CLI
  calls carry no timeout, so a hung herdr daemon blocks it; action: restart
  herdr and invoke the action again; escalation: the herdr project, with the
  server log.
- **The review tab opens but focus stays elsewhere** — symptom: after the picker
  or a delivered review the caller's tab is not focused; diagnosis: the plugin
  log shows `herdr-review: warning: failed to focus caller tab <tab>: <err>`
  when the call failed; action: focus the tab by hand; when it repeats on every
  review, report the herdr version; escalation: the maintainer.
