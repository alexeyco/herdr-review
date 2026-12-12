# 2. Constraints

## Technical Constraints

- **Rust 1.96.1, edition 2024** — hard; `Cargo.toml` pins `rust-version` and an
  `msrv` CI job compiles with exactly that toolchain.
- **Runtime platforms Linux and macOS** — hard; the manifest's
  `platforms = ["linux", "macos"]`, CI runs its matrix on the same two, and the
  Unix socket call below excludes everything else.
- **herdr >= 0.9.0** — hard; `min_herdr_version` in the manifest.
- **Plugin API v1 contracts** — hard; the role comes from
  `HERDR_PLUGIN_ENTRYPOINT_ID` or `HERDR_PLUGIN_ACTION_ID`, the context from
  `HERDR_PLUGIN_CONTEXT_JSON`, the callback binary from `HERDR_BIN_PATH`, the
  state directory from `HERDR_PLUGIN_STATE_DIR`, and the config directory from
  `HERDR_PLUGIN_CONFIG_DIR` or `herdr plugin config-dir`. Pane processes get
  their own pane and tab ids as `HERDR_PANE_ID` and `HERDR_TAB_ID`.
- **herdr CLI calls have no timeout** — hard; a hung daemon blocks the action or
  the pane (`plugin pane`, `plugin config-dir`, `tab`, `agent`).
- **The daemon validates placements** — hard, probed on herdr 0.9.5: `split` and
  `zoomed` need `--target-pane`, only `tab` takes `--workspace`, and a popup
  open must not target a workspace. A popup reply carries no pane id.
- **A plugin pane auto-closes when its process exits** — hard; and closing its
  own pane kills the process at that call, so nothing after a pane close ever
  runs.
- **Popup teardown restores focus to the previous tab** — hard; the picker
  therefore closes itself and focuses the review tab from a detached helper, and
  closing the popup exists only as the socket method `popup.close` over
  `HERDR_SOCKET_PATH`.
- **Three tools, three output channels** — hard; revdiff writes an output file
  and exits 10 when it holds annotations, tuicr stores a review session that is
  read back through its own commands, and lumen writes its export to stdout
  while rendering the TUI on `/dev/tty`. Minimum versions: lumen 2.26.0, revdiff
  1.12, tuicr 0.27.0.
- **Configuration is two flat keys** — hard; `placement` (`tab`, `split`,
  `overlay`, `zoomed`) and `direction` (`right`, `down`, `auto`) in
  `config.toml`; `direction` reaches the CLI only as `right` or `down` and only
  for `split`.
- **No `unsafe` in production paths** — hard; the one `unsafe` in the tree is a
  test helper that sets an environment variable.

## Organizational Constraints

- **Errors by mode** — pane modes print `herdr-review: <message>`,
  `herdr-review: press Enter to close`, wait for one line, and exit 1; the
  action prints its line and exits at once; warnings carry
  `herdr-review: warning: `.
- **Documentation in English**, formatted by Prettier at 80 columns; an edit
  that touches the README comparison re-audits it in the same change
  (CONTRIBUTING.md).
- **Two files carry the version** — `Cargo.toml` and `herdr-plugin.toml`; a
  `version-sync` CI job fails on drift, and the release workflow's `verify` job
  compares the `v<version>` tag with both before it runs the CI suite again and
  builds four targets.
- **No `unwrap` or `expect` in production paths**; errors are
  `Result<_, String>` end to end (CONTRIBUTING.md, `src/main.rs`).
