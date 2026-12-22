# 0032 — Track the latest stable Godot

- Status: accepted by the owner
- Date: 2026-12-21
- Owners: bluehexagons
- Supersedes: the Godot 4.7 version in decision 0005 (the choice of Godot stands)

## Context

LibreTabs locked Godot 4.7.2 while the managed VM had already updated to 4.8.
The owner does not want the project held on an older engine.

## Decision

LibreTabs targets the newest stable Godot release. `release/toolchain.json`
still records one exact build with SHA-256 checksums, so local checks, CI and
releases stay reproducible. `scripts/update_toolchain.py` moves that lock and
the `project.godot` feature version. Previews, betas and release candidates are
not targets.

The first move under this policy is 4.7.2 to `4.8.stable.official.6b1d9928d`.

## Alternatives considered

- Keep 4.7.2 and install it beside the host engine: rejected by the owner.
- Accept any installed engine: not selected, because a release would no longer
  say which build and templates produced it.

## Consequences

Each engine release needs a maintenance pass: the upgrade guide, the custom web
shell, the browser bridge's touch adapter and the full suite. Browser,
physical-device and native-package observations recorded against 4.7.2 remain
historical and do not carry over to 4.8.

4.8 rejects an outer `ScrollContainer` revealing a control that an inner one
still clips. The practice page now reveals the pinned song browser's viewport
and leaves the focused row to that browser.

## Verification

2026-12-21, Debian, `python3 scripts/verify.py --full` and
`--suite ui-audit --suite editor` pass on 4.8. The 4.8 `web_release.zip` shell,
service worker and touch handlers match the 4.7.2 copies the project's shell and
bridge were written against.
