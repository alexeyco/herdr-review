# Contributing

## Proposing a change

1. Open an issue first for behavior changes (bug report or proposal templates).
2. Keep PRs focused; the PR template has a checklist.
3. For behavior changes, run the manual smoke test under Setup.

## Branch naming

Use `type/<kebab-desc>` for branch names, with a type of `feat`, `fix`, `docs`,
`refactor`, `test`, or `chore`.

## Commit messages

Write the subject in the past tense with no conventional prefix. Keep the
subject under 72 characters and write no description body. No AI co-author
trailers.

## Validation

Run `make check` before pushing; CI runs the same commands without make. It runs
`make lint` (`cargo fmt --check` and
`cargo clippy --all-targets --locked -- -D warnings`), `make format-check`
(Prettier on every Markdown file), `make spec-check` (the specification format),
`make test` (`cargo test --locked`: the unit tests and the end-to-end tests
against stub executables), and `make build` (the release build). Format Markdown
with `make format`; CI enforces the formatting check.

## Setup

- Install [rustup](https://rustup.rs); the pinned toolchain comes from
  `rust-toolchain.toml` on first build.
- herdr >= 0.9.0 for linking and testing.
- At least one review tool on the herdr daemon's `PATH` for exercising the
  review flow: [revdiff](https://github.com/umputun/revdiff) >= 1.12,
  [tuicr](https://github.com/agavra/tuicr) >= 0.27.0, or
  [lumen](https://github.com/jnsahaj/lumen) >= 2.26.0. Tools resolve from `PATH`
  only.

## Manual smoke test

Build and link the working directory, then invoke the action:

```sh
make build
herdr plugin link .
herdr plugin list # shows alexeyco.review
herdr plugin action invoke alexeyco.review.open
```

To invoke it from a key, bind it in `~/.config/herdr/config.toml`:

```toml
[[keys.command]]
key = "prefix+shift+r"
type = "plugin_action"
command = "alexeyco.review.open"
```

Walk through the paths a change can touch:

1. Install one tool on the herdr daemon's `PATH`, focus an agent pane, and
   invoke the action: the review pane opens directly. Install a second tool and
   invoke again: the picker opens; use Up/Down, Enter, and Esc to select or
   cancel.
2. Review a dirty repository (`herdr-review: reviewing uncommitted changes`),
   author an annotation, and export — quit revdiff with annotations, let the
   tuicr TUI save its session, or press `s` then Enter in lumen. The annotations
   arrive in the agent as one prompt prefixed `Review annotations from <tool>:`.
3. Quit the tool without annotating: nothing is sent.
4. A clean repository with an `origin` remote reviews against the base
   (`herdr-review: reviewing vs origin/main`); a clean repository without a
   remote prints `herdr-review: nothing to review` and the pane holds.
5. Remove every supported tool from the daemon's `PATH`: the action opens the
   setup dialog with the config path, install commands, and repository URL; any
   key closes it and no review pane opens.
6. Invoke the action from a pane with no agent: the annotations are kept on
   disk, the path is printed, and the review pane waits for Enter.
7. `placement = "split"` with `direction = "down"` opens a split;
   `placement = "popup"` warns and falls back to a tab; a corrupt `config.toml`
   warns and uses defaults.
8. Inspect the log: `herdr plugin log list --plugin alexeyco.review`.

### The lumen spike

lumen is the only tool spawned with piped stdout, which is its export channel,
while its TUI must still render on the pane pty. The behavior was verified by
hand on lumen 2.26.0, not by a test. If it ever breaks upstream, re-run the
spike before touching the spawn code:

1. Check `lumen --version` reports at least 2.26.0.
2. In a herdr pane run `lumen diff > /tmp/lumen-spike.out`; the redirect creates
   the same non-tty stdout as the plugin's pipe.
3. Expect the TUI to render on the pane pty (lumen routes to `/dev/tty`), `s`
   then Enter to write the export into the file, and exit 0.
4. The capture starts with terminal-probe escape sequences (`ESC]11;?BEL` and
   `ESC[5n` were observed); the converter strips them, so a probe preamble is
   expected.
5. If lumen does not render or exits nonzero with a redirected stdout, stop: the
   piped-stdout strategy no longer holds and the lumen spawn and collection
   design needs revisiting before any code change.

## Conventions

- Prefer existing ready-made plugins, integrations, and tools over building
  custom ones; only write new code when nothing suitable already exists.
- No `unwrap`/`expect` in production paths; errors are `Result<(), String>`.
- `#[allow(...)]` only with a comment explaining why.

## Releases

Maintainers tag `v<version>`. The version lives in two files that must match:
`Cargo.toml` and `herdr-plugin.toml`; bump both in the same commit. A
`version-sync` CI job fails on every push where they diverge, and an `msrv` job
compiles with the `rust-version` from `Cargo.toml`. The release workflow first
verifies the tag against both files, then runs the full CI suite through
`workflow_call`, and only then creates the release and builds
`x86_64-unknown-linux-gnu`, `aarch64-unknown-linux-gnu`, `x86_64-apple-darwin`,
and `aarch64-apple-darwin`; the macOS binaries are unsigned and not notarized.
