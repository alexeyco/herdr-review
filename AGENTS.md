# herdr-review

A herdr plugin that reviews diffs with the human review TUI of your choice and
delivers your annotations to the agent in the focused pane. What it does is in
[README.md](README.md), the behavior in [docs/spec/](docs/spec/index.md), how it
is built in [docs/architecture/](docs/architecture/index.md), what to do when it
misbehaves in the [runbook](docs/runbook/index.md), and the contributor workflow
in [CONTRIBUTING.md](CONTRIBUTING.md). Only agent-relevant gotchas live here.

## Working in this repository

- The version appears in `Cargo.toml` and `herdr-plugin.toml`; keep both in sync
  (release tags verify both, then run the full CI suite via `workflow_call`
  before artifacts).
- Build the release binary before `herdr plugin link` testing; a linked plugin
  does not rebuild itself.
- Decisions live in `src/features/` and system calls in `src/adapters/`; the
  review flows reach the adapters only through the ports in
  `src/features/review/ports.rs` (`ReviewRepository`, `ReviewToolRunner`,
  `ReviewActionHost`, `ReviewDeliveryHost`), mocked with `mockall` in unit
  tests. lumen's piped-stdout spawn rests on a manual spike; run the spike in
  CONTRIBUTING's "The lumen spike" section before changing the spawn code.
- Call back into herdr through `HERDR_BIN_PATH`, never a bare `herdr`.
- `min_herdr_version` is checked against the running herdr binary; an older
  local herdr refuses to link.
- Tool binaries resolve PATH-only in the pane environment (the herdr daemon env;
  the pre-rename `REVDIFF_BIN` override is removed and never read). The first
  executable `<tool>` on `$PATH` is canonicalized to an absolute path before
  exec; no candidate, or one that cannot be canonicalized, is a loud error with
  the tool's install hint — never a cwd-relative guess, because the pane cwd may
  be the plugin directory.
- The binary dispatches `review`, `setup`, and `picker` pane entrypoints;
  `HERDR_REVIEWS_INTERNAL_MODE=focus-after-picker` selects the detached
  popup-focus helper before pane dispatch. A blank or unset entrypoint plus
  `HERDR_PLUGIN_ACTION_ID` selects action mode. Pane modes win when no internal
  helper mode is set.
- The manifest declares plugin id `alexeyco.review` (display `name = "Review"`;
  dots are legal in herdr ids — precedent `ray.plugin-manager`), `[[actions]]`
  id `open` (keybinding target `alexeyco.review.open`), and three panes:
  `review` (`placement = "tab"`), `setup` (`placement = "popup"`, title "Review
  tool setup", width `"60%"`, height 15), and `picker` (`placement = "popup"`,
  width 38, height 7). All use `command = ["./target/release/herdr-review"]`.
  Plugin pane commands are argv-exec, not send-text, so there is no shell layer
  and no echoed command. lumen is the single stdio exception: the pane pipes and
  captures its stdout in memory (lumen renders its TUI to `/dev/tty` itself)
  while stderr still inherits the pane tty.
- The action reads `config.toml` once for placement and direction, then
  discovers installed catalog tools on the herdr daemon's `PATH`. No installed
  tool opens the setup popup; one opens the review pane directly; multiple open
  the picker. Setup opens with
  `plugin pane open --plugin alexeyco.review --entrypoint setup --placement popup --focus`
  and no `--cwd`/`--env`/`--workspace` (the 0.9.5 daemon rejects targeted popups
  with `invalid_params`); success is the herdr exit status alone. The
  review-pane open reply is parsed best-effort. `placement = "popup"` is refused
  for the review pane and falls back to `tab`. The setup dialog shows the config
  path, install commands, and repository URL; it does not detect tools or read
  config content, uses terminal-default colors, and closes on any key.
- `config.toml` has flat keys `placement` (`tab`|`split`|`overlay`|`zoomed`) and
  `direction` (`right`|`down`|`auto`; only `split` gets a `--direction` flag) at
  `HERDR_PLUGIN_CONFIG_DIR` or `herdr plugin config-dir alexeyco.review`, read
  once per action launch after context parsing (herdr-owned defaults: config at
  `~/.config/herdr/plugins/config/alexeyco.review/`, state under
  `~/.local/state/herdr/plugins/alexeyco.review/`). The obsolete `tool` key is
  ignored. Config problems warn and use defaults; they never fail the launch.
  The picker stores the last selected id in `last-review-tool` under
  `HERDR_PLUGIN_STATE_DIR` and falls back to the first installed tool when the
  saved id is unavailable; storage failures do not prevent launch.
- Runtime commands may start in the plugin directory, so the action exports
  `HERDR_REVIEWS_DIR=<repo>` into the review-pane open; pane mode prefers it
  over its own cwd and runs the tool with `.current_dir(dir)`. The tool
  selection travels as `HERDR_REVIEW_TOOL`. `HERDR_REVIEWS_*` is not a protected
  `HERDR_*` key.
- Plugin panes auto-close when the pane process exits
  (`RuntimeExitAction::ClosePane`, no respawn). Success paths still call
  `plugin pane close` (best-effort, falling back to `tab close`); error and
  no-agent paths print their message then block on stdin via `hold_pane` before
  returning, otherwise the message vanishes. Before the close, the two clean
  endings (delivered, no-annotations) return focus to the caller's tab. The
  direct action open forwards `tab_id` to the review pane; the picker open
  forwards the caller context to the picker, which passes it to the selected
  review pane. The picker uses a detached helper to close the modal popup before
  re-focusing the new tab. Focus failures warn once; absent caller-tab ids are
  silently skipped, and hold/error paths never refocus.
- Review output is written under `HERDR_PLUGIN_STATE_DIR/reviews/` as a single
  `<pid>-<millis>.out` (pid keeps same-millisecond reviews collision-safe); pane
  start prunes kept `.out` files older than 7 days, best-effort with logged
  warnings. It is kept when delivery is skipped (no agent caller, or the
  tool/delivery failed) and removed on delivery or a clean no-annotation exit.
  There is no `.rc` or `.started` file; the pane reads the child's exit code
  directly. revdiff writes the file itself; for tuicr and lumen the plugin
  writes the collected canonical text, and an empty file exists before the spawn
  so failure paths keep evidence.
- The delivered agent prompt is capped at 64 KiB (UTF-8 boundary) with a
  `(output truncated; full annotations kept at <path>)` note; unreadable revdiff
  output warns and counts as no annotations when the child exited 0, but is a
  hard error with any other exit code (file kept).
- herdr CLI calls (`tab`, `pane`, `agent`, `config-dir`) have no timeout in
  plugin API v1, so a hung herdr daemon blocks the action.
- `docs/spec/` is the behavior contract: record a behavior change in the spec in
  the same change as the code, and keep each requirement backed by a test;
  `make spec-check` fails when a file violates the format.

## Checks

- Run `make check` before reporting a change as verified; CI runs the same
  commands without make. It runs `make lint`, `make format-check`,
  `make spec-check`, `make test`, and `make build`.
- The end-to-end tests in `tests/e2e.rs` run the release binary against stub
  `herdr`, `git`, `revdiff`, `tuicr`, and `lumen` executables prepended to
  `PATH`; every stub appends its argv to `$STUB_LOG`. Knobs pick the fixture and
  the exit code per run: `HERDR_STUB_FAIL_PROMPT=1`, `REV_EMPTY`, `REV_BIG`,
  `REV_RC`, `TUICR_COMMENTS=one|empty|invalid`, `TUICR_SESSION_MISS=1`,
  `TUICR_RC`, `LUMEN_OUT=export|blank|garbage`, `LUMEN_RC`, `STUB_CONFIG_DIR`.
  The stub `git` makes `diff --quiet` exit 2 and delegates everything else to
  the real git.
- `make format` rewrites every Markdown file; prose is hard-wrapped at 80
  columns.

## Git boundaries

- Never push directly to `master` and never merge a PR yourself: every change
  goes through a branch and a PR the maintainer merges.
- The release version is the maintainer's call: never pick, bump, or assume a
  version, and never create or push a tag on your own — ask which version is
  being released first.
