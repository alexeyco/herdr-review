# 5. Building Block View

## Level 1: Container

The plugin is a single executable, one directory of state, and one optional
config file. herdr starts it four ways and is the only thing it calls back into,
through its CLI and one socket method.

```mermaid
flowchart TB
  herdr[herdr] -->|spawns the action, the popups, the pane, and the helper| Binary[herdr-review]
  Binary -->|CLI at HERDR_BIN_PATH, popup.close over the socket| herdr
  Binary -->|writes, prunes, removes| Reviews["state directory: reviews/*.out and last-review-tool"]
  Binary -->|reads| Config[config.toml]
  Binary -->|spawns once per review| Tool[review tool child]
  Tool -->|file, session replies, or stdout| Binary
```

| Container         | Technology      | Responsibility                                                 |
| ----------------- | --------------- | -------------------------------------------------------------- |
| `herdr-review`    | Rust            | All four roles and the helper                                  |
| State directory   | files           | `reviews/<pid>-<ms>.out` kept up to 7 days; `last-review-tool` |
| `config.toml`     | TOML            | `placement` and `direction`                                    |
| Review tool child | external binary | Authors annotations and exports them its own way               |

## Level 2: Components

```mermaid
flowchart TB
  main["main: role dispatch and error policy"] --> Action[action flow]
  main --> Pane[review pane flow]
  main --> Picker[picker dialog]
  main --> Setup[setup dialog]
  main --> Helper[focus helper]
  Action --> Host["action host adapter: settings and herdr pane opens"]
  Pane --> Ports["repository, tool runner, delivery host"]
  Ports --> Git[git adapter]
  Ports --> Tools["tool and tuicr adapters"]
  Ports --> Herdr[herdr adapter]
  Helper --> Herdr
```

| Component             | Files                                                    | Responsibility                                                                                         |
| --------------------- | -------------------------------------------------------- | ------------------------------------------------------------------------------------------------------ |
| Role dispatch         | `src/main.rs`                                            | Maps the variables to a role; prints `herdr-review: <message>` and the exit status                     |
| Settings              | `src/settings.rs`                                        | Loads `placement` and `direction` once; refuses `popup`, ignores `tool`, degrades on error             |
| Action flow           | `src/features/review/action.rs`, `context.rs`            | Parses the context, resolves directory and caller, discovers tools, opens the pane                     |
| Review pane flow      | `src/features/review/mod.rs`, `outcome.rs`, `process.rs` | Scope, state file, spawn, outcome, delivery, retention, hold                                           |
| Annotation conversion | `src/features/review/annotations.rs`                     | tuicr JSON and lumen export to the canonical blocks; strips terminal escapes                           |
| Picker and setup      | `src/features/picker.rs`, `setup.rs`                     | The two ratatui dialogs; the picker's `last-review-tool` state and the helper's spawn                  |
| git adapter           | `src/adapters/git.rs`                                    | The seven probes, `Scope`, and the per-tool scope arguments                                            |
| herdr adapter         | `src/adapters/herdr.rs`                                  | `plugin pane open` argv builders, config-dir, tab and pane close, focus, `agent prompt`, `popup.close` |
| tool adapters         | `src/adapters/tool.rs`, `tuicr.rs`                       | Catalog, PATH resolution, spawn matrix, revdiff and lumen collection; tuicr session reads              |

### Interfaces Between Components

- **`ReviewRepository`** (`src/features/review/ports.rs`) — `scope()`: the scope
  the git adapter selected.
- **`ReviewToolRunner`** — `run(tool, argv, dir)`: spawns one tool and returns
  its `ChildResult`.
- **`ReviewActionHost`** — `load_config`, `open_review`, `open_tool_picker`,
  `open_setup`, `focus`, `log`, `warn`: what the action needs from herdr and the
  settings.
- **`ReviewDeliveryHost`** — `deliver`, `close`, `focus`, `warn`, `hold`: what
  the pane needs after the tool exits.
- All four are `#[cfg_attr(test, mockall::automock)]`;
  `src/features/review/tests.rs` runs the flows against mocks, `tests/e2e.rs`
  runs the binary against stub `herdr`, `git`, `revdiff`, `tuicr`, and `lumen`
  executables on `PATH`.

### Owned Data

The plugin owns `reviews/*.out` under `HERDR_PLUGIN_STATE_DIR` and the
`last-review-tool` file. An output file is created empty before the spawn, so
every failure path has evidence on disk; kept files older than 7 days are pruned
at the next pane start. The state directory falls back to the system temp
directory when herdr grants none.
