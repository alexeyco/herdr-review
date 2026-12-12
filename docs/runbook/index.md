# Runbook

What to do when `herdr-review` misbehaves on a user's machine. The plugin is no
service to operate: it runs inside herdr, and every failure shows up as a held
review pane, a popup instead of a review, or one `herdr-review: `-prefixed line.

- [Common Failures](common-failures.md)

Not written, by decision:

- Overview — the plugin has no runtime facts of its own; its identity is the
  [README](../../README.md) and its structure the
  [architecture document](../architecture/index.md).
- Configuration — the two keys of `config.toml` are specified in
  [Settings](../spec/index.md) and explained in the README.
- Run Locally — installing and linking the plugin is the README's Install
  section and the Setup section of [CONTRIBUTING.md](../../CONTRIBUTING.md).
- Deploy and Rollback — releasing is the Releases section of
  [CONTRIBUTING.md](../../CONTRIBUTING.md).
- Health and Observability — the plugin's only log source is the first entry of
  Common Failures.
- Routine Operations — no scheduled human work belongs to the plugin; the README
  comparison check runs as a monthly workflow.
