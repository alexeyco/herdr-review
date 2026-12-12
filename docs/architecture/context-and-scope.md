# 3. Context and Scope

## Business Context

A user working with an agent in herdr wants a diff reviewed in a proper review
tool and the written annotations to land in the agent's conversation. The plugin
sits between the user, three external review tools, the git repository, and the
agent.

```mermaid
flowchart LR
  subgraph business[Business context]
    User([User])
    Agent([Agent in the caller pane])
    Tools[Review tools: revdiff, tuicr, lumen]
    Repo[(Git repository)]
  end
  subgraph technical[Technical context]
    herdr[herdr host and CLI]
    State[state directory: reviews/ and last-review-tool]
    Config[config.toml]
  end
  Plugin[herdr-review]
  User -->|invokes the action, writes annotations| Plugin
  Plugin -->|runs as a child on the pane tty| Tools
  Tools -->|reads| Repo
  Plugin -->|read-only probes| Repo
  herdr -->|starts the action and the panes| Plugin
  Plugin -->|pane open, tab focus and close, agent prompt| herdr
  Plugin -->|delivers annotations through herdr| Agent
  Plugin -->|keeps output, remembers the tool| State
  Plugin -->|reads placement and direction| Config
```

| Element         | Responsibility                                                             |
| --------------- | -------------------------------------------------------------------------- |
| User            | Invokes the action, authors annotations in the tool, quits it              |
| Agent           | Receives one prompt per review in the pane that was focused at action time |
| Review tools    | Human diff-review TUIs; each exports annotations its own way               |
| Git repository  | What is reviewed; probed read-only, never mutated                          |
| herdr           | Starts the roles, owns panes and tabs, carries the prompt                  |
| State directory | `reviews/` output files and the `last-review-tool` choice, owned by plugin |
| `config.toml`   | The two optional keys `placement` and `direction`                          |

## Technical Context

The action receives everything as environment. It forwards what the panes need
as `--env` pairs of its own `plugin pane open` calls, so no pane reads the
context JSON. The review pane resolves the tool binary from `PATH` and runs it
as a direct child; the three tools differ in where the annotations come out.

```mermaid
flowchart TB
  herdr[herdr]
  Env["entry-point variables and HERDR_PLUGIN_CONTEXT_JSON"]
  CLI["herdr CLI at HERDR_BIN_PATH"]
  Socket["Unix socket at HERDR_SOCKET_PATH: popup.close"]
  Path["PATH: tool discovery and spawn"]
  Git["git in the review directory"]
  Tools[review tool child]
  Files["reviews/<pid>-<ms>.out, last-review-tool"]
  herdr -->|spawns the action and the panes| Plugin[herdr-review]
  herdr --> Env
  Plugin -->|reads| Env
  Plugin -->|plugin pane open, config-dir, tab focus and close, agent prompt| CLI
  Plugin -->|closes the picker popup| Socket
  Plugin -->|resolves and spawns| Path
  Plugin -->|read-only probes| Git
  Tools -->|output file, session commands, or piped stdout| Plugin
  Plugin -->|keeps, prunes, removes| Files
```

| Interface                              | Direction | Content                                                                                                |
| -------------------------------------- | --------- | ------------------------------------------------------------------------------------------------------ |
| Entry-point variables                  | in        | `HERDR_PLUGIN_ENTRYPOINT_ID` or `HERDR_PLUGIN_ACTION_ID` names the role                                |
| `HERDR_PLUGIN_CONTEXT_JSON`            | in        | Directory chain, `workspace_id`, `focused_pane_id`, `focused_pane_agent`, `tab_id`                     |
| `HERDR_REVIEWS_*`, `HERDR_REVIEW_TOOL` | in, panes | The launch context the action injects: reviews dir, tool id, caller pane, agent, tab                   |
| herdr CLI                              | out       | `plugin pane open`, `plugin config-dir`, `tab focus`, `tab close`, `plugin pane close`, `agent prompt` |
| Unix socket                            | out       | `popup.close`, sent once by the helper                                                                 |
| git                                    | out       | Seven read-only probes                                                                                 |
| Tool child                             | out, in   | argv per the spawn matrix; exit status; output file, session replies, or stdout                        |
| State directory                        | in, out   | `reviews/*.out` kept 7 days; `last-review-tool`                                                        |

## Scope

In scope: the four roles and the helper, settings, tool discovery and
resolution, scope selection, the spawn matrix and per-tool collection,
conversion to the canonical format, delivery, retention, the picker dialog and
its state, and the setup dialog.

Out of scope: installing the tools, staging or mutating the repository,
configuring the tools, and interpreting the agent kind.
