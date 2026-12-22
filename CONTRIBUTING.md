# Contributing to LibreTabs

LibreTabs has a running evaluation prototype. Contributions should advance one bounded roadmap result without silently widening the MVP.

## Before starting

1. Read `docs/product.md`, `docs/architecture.md`, and `docs/mvp-roadmap.md`.
2. Agree on a small issue using the contract in `docs/agentic-development.md`: outcome, scope, interfaces, acceptance examples, verification, and platform/accessibility/localization/license impact.
3. Check existing work before editing. Independent agent tasks use separate managed worktrees; the primary checkout is not a shared editing area.

Godot is retained by owner decision 0005; musical, learner and platform validation remains open.

A normal clone with the pinned toolchain is sufficient. Managed VM/worktree instructions apply to agents using that infrastructure, not to every contributor. See [release and toolchain setup](docs/releases.md).

## Development expectations

- Target the newest stable Godot release recorded in `release/toolchain.json`, the Compatibility renderer, and typed GDScript until a decision record changes that baseline.
- Keep original MIDI bytes/events immutable and keep musical core types independent of scenes and platforms.
- Use one transport authority for playback, sound scheduling, notation, and the cursor.
- Treat MIDI and saved state as untrusted input. Bound work and return actionable diagnostics.
- Add focused tests and legally redistributable fixtures with parser or algorithm changes.
- Keep controls keyboard-operable, responsive, translatable, and understandable without prior music vocabulary.
- Record new dependencies and assets in `third_party/README.md` before merge.

## Music contributions

Original melodies, exercises and arrangements are welcome for the default
library. Include a readable source recipe or note list as well as the MIDI,
identify the tuning, meter, range and intended learner level, and state that you
own the submitted material and dedicate it to CC0-1.0. Add the source and
license note to `content/library/README.md`.

If the work is based on public-domain music, describe the source work and the
new arrangement separately. Do not submit a downloaded MIDI, modern score,
recording or tab just because it is easy to access. Third-party material needs
an exact license, attribution, modification record and a row in
`third_party/README.md`; it may not belong in the default CC0 library.

Run the checks applicable to the change. Documentation-only work uses
`git diff --check` and link/consistency review. The quick development baseline is:

```bash
python3 scripts/verify.py
```

This runs Python and JavaScript unit tests, verifies the pinned engine, imports
the project, runs the core algorithm suite and deliberate-failure check, boots
the app, and checks whitespace. Add the relevant suite while iterating, for
example `python3 scripts/verify.py --suite quick --suite ui-smoke`. Use `--list` to
preview the commands and see [suite selection](docs/agentic-development.md#baseline-verification)
for the code areas covered by each category.

`python3 scripts/verify.py --full` is the standard CI/release gate: core,
input/audio, representative UI and state persistence/recovery checks. GitHub
runs **Prototype checks** on pushes to `main` or when a maintainer starts it
manually. Releases also require the full suite. Run the applicable checks
locally before submitting a pull request and include the results. Use the full
suite for runner, toolchain or cross-cutting changes. An isolated edit only
needs the quick baseline and its affected suites locally.

Intensive practice/layout/interface/Theater/menu matrices and the extended editor
audit are completely optional. Select an audit with `--suite ui-audit` or run
every headless check with `--extended`. The manual Prototype checks workflow has
an **extended** checkbox, off by default. These audits are available for focused
investigation and occasional deeper checking, outside the standard CI/release gate.
See [M0 evidence](docs/evidence/m0-prototype.md) for the current limitations.

Web-visible work must also use the managed export and browser workflow in `docs/agentic-development.md`.

## Contribution licensing

By contributing material you have the right to submit, you agree that:

- software source, test source, scripts, and software configuration are provided under Apache-2.0; and
- project-authored documentation, lesson text, illustrations, original music, and MIDI lesson/test data are dedicated under CC0-1.0.

Put a file-specific notice on intentional exceptions and disclose all third-party origins, versions, modifications, licenses, and attribution requirements. Unknown-license and copyrighted commercial songs, tabs, samples, and MIDI files are not acceptable fixtures or examples. See `LICENSES/README.md` for the full path-level policy. CC0 does not require credit, but a contributor name or source note is welcome when it helps learners or future maintainers understand the material.

## Review

Automated and agent review supports, but does not replace, the roadmap's human checkpoints. Musician review begins with notation and fingering work; teacher and true-beginner review begins when the relevant lessons and runnable learner flows exist. Human-review availability does not block the M0 technical spike.
