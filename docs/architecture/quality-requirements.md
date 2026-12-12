# 10. Quality Requirements

Each scenario names its measurement. All of them run inside `make check`:
`cargo test --locked` covers the 189 inline unit tests and the 50 end-to-end
tests of `tests/e2e.rs`, which run the release binary against stub executables
on `PATH`.

## Q1 — The scope is read-only and right

The git adapter runs seven probes in a fixed order, none of which writes. The
end-to-end suite builds real repositories in a temp directory and covers the
branches: `pane_untracked_repo_passes_untracked`,
`pane_mixed_staged_and_unstaged_uses_head_base`,
`pane_clean_repo_without_remote_reviews_all_files`; a stub `git` that exits 2 on
`git diff --quiet` backs
`pane_unexpected_diff_exit_code_holds_nothing_to_review`, and a `git`-less
`PATH` backs `pane_git_spawn_failure_holds_nothing_to_review`.

## Q2 — Delivered text is canonical and capped

`pane_tuicr_delivers_converted_comments`, `pane_tuicr_list_fallback_delivers`,
and `pane_lumen_export_delivers_canonical_prompt` assert the prompt the stub
`herdr` receives; `pane_rc10_big_output_is_capped` feeds about 100 KB through
revdiff and asserts the 65 536-byte cap and the truncation line;
`pane_lumen_probe_preamble_only_delivers_nothing` covers the stripped escape
sequences.

## Q3 — Nothing is lost on failure

`pane_delivery_failure_keeps_output_and_holds` (stub `herdr` fails
`agent prompt`), `pane_rc1_keeps_output_and_fails`,
`pane_rc10_without_caller_keeps_output`,
`pane_tuicr_invalid_comments_is_adapter_failure`, and
`pane_lumen_garbage_keeps_raw_and_fails` assert that the file stays and its path
is printed.

## Q4 — The exit status is 0 or 1

revdiff's 10 is mapped to `Deliver` in
`pane_rc10_delivers_annotations_and_closes_pane` and to `NoAgent` without a
caller; a nonzero tool status becomes `Failed(<rc>)` with exit 1; every
end-to-end pane test asserts the binary's status.

## Q5 — Routing follows the installed count

`action_opens_the_review_pane_directly_for_the_sole_installed_tool` and
`action_opens_picker_for_multiple_installed_tools_without_opening_review` check
the `plugin pane open` argv the stub `herdr` records;
`action_split_without_a_caller_falls_back_to_tab` and
`action_refuses_popup_and_unknown_placement_with_tab_fallback` cover the two
settings degradations; `action_with_zero_installed_tools_opens_the_setup_dialog`
is the zero-tool case.

## Portability

`cargo test --locked` and `cargo build --release --locked` run on
`ubuntu-latest` and `macos-latest`; the release workflow builds
`x86_64-unknown-linux-gnu`, `aarch64-unknown-linux-gnu`, `x86_64-apple-darwin`,
and `aarch64-apple-darwin`, gated on the same CI suite.

## Documentation Quality

Markdown is checked by Prettier at 80 columns and the specification format by
`scripts/spec-check.mjs`; both run in `make check` and in CI.
