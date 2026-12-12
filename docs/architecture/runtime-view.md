# 6. Runtime View

Three scenarios cover the paths through the binary. Messages are quoted as the
code prints them.

## The Action Routes by Installed Tools

```mermaid
sequenceDiagram
  autonumber
  participant herdr
  participant action as action process
  participant settings
  participant path as PATH
  action ->> action: parse the context, resolve directory and caller
  action ->> settings: load placement and direction once
  action ->> path: discover installed catalog tools
  alt none installed
    action ->> herdr: plugin pane open, entrypoint setup, placement popup, focus
    action -->> herdr: log opened review tool setup, exit 0
  else exactly one installed
    action ->> herdr: plugin pane open, entrypoint review, placement, cwd, env
    herdr -->> action: pane and tab ids, parsed best effort
    action ->> herdr: tab focus, best effort
  else several installed
    action ->> herdr: plugin pane open, entrypoint picker, placement popup, env with ids and context
  end
```

The action exits as soon as the pane is open; its own stderr is what
`herdr plugin log list` shows. A placement that needs a caller pane without one
warns `placement "<placement>" needs a caller pane; using "tab"` and opens a
tab.

## The Review Pane Runs the Tool and Delivers

```mermaid
sequenceDiagram
  autonumber
  participant pane as review pane
  participant git
  participant tool as review tool
  participant files as reviews directory
  participant herdr
  pane ->> pane: require HERDR_BIN_PATH, read HERDR_REVIEW_TOOL
  pane ->> git: seven read-only probes
  alt nothing to review
    pane -->> pane: nothing to review, hold, exit 0
  else a scope
    pane ->> files: create empty output file, prune files older than 7 days
    pane ->> tool: spawn on the pane tty with the scope argv
    tool -->> pane: exit status and annotations by its channel
    pane ->> pane: convert to canonical blocks, cap at 65 536 bytes
    alt annotations and a caller agent
      pane ->> herdr: agent prompt caller-pane text
      pane ->> herdr: tab focus caller tab
      pane ->> herdr: pane close, best effort
      pane ->> files: remove the output file, exit 0
    else no agent, no annotations, failure, or delivery error
      pane -->> pane: one line naming the outcome and the kept path
      pane ->> pane: hold on Enter where the outcome says so
    end
  end
```

## The Picker Hands Over to the Review Tab

```mermaid
sequenceDiagram
  autonumber
  participant herdr
  participant picker as picker popup
  participant helper as detached helper
  participant pane as review pane
  herdr ->> picker: spawn with tool ids and launch context
  picker ->> picker: show the rows, preselect last-review-tool
  alt Esc
    picker -->> herdr: exit 0, nothing launched
  else Enter
    picker ->> herdr: plugin pane open, entrypoint review, env with the chosen tool
    picker ->> helper: spawn detached with the tab id
    picker -->> herdr: exit 0
    helper ->> herdr: popup.close over the socket
    helper ->> herdr: tab focus the review tab
    herdr ->> pane: spawn the review pane
  end
```

The helper exists because popup teardown would otherwise restore focus to the
tab that was focused before the picker; it runs after the popup is gone. The
setup popup is simpler: it draws install guidance, waits for one key, and exits
0 without any herdr call.
