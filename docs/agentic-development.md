# Agentic development on the Basaltwater VM

This workflow is designed for AI coding agents working with a human product owner. Agents accelerate bounded implementation and verification; they do not replace product decisions, musical review, beginner testing, or license judgment.

## Managed capability discovery

Run `basaltw agent manifest --json` from this checkout. The committed
[`basaltwater-agent.json`](../basaltwater-agent.json) declares the existing
validation/import/export recipes, ignored artifact directories and the private
evaluation role of `main`. It is discovery metadata: commands are displayed,
not executed, and it creates no CI job, deployment or schedule. The preview URL
comes from `basaltwater-web url libretabs-prototype`, not a machine address in
Git. No public release destination is implied by this mapping.

Use `basaltw agent doctor --capability development --json` to check installed
tools and templates. The project's verifier independently checks the exact
engine version in `release/toolchain.json`. When the host has moved to a newer
stable Godot, move the lock too ([decision 0032](decisions/0032-track-latest-godot.md)). Resource import precedes focused GDScript
recipes. Run `prepare_export_directory` (or `mkdir -p exports/web`) before the local
export recipe; Godot does not create a missing destination directory. Managed
publication stages its own output separately. Distribution builds still use the
release scripts and their payload/license validation.

Use `basaltw agent doctor --capability host --json` and
`basaltw agent maintenance status --json` before long runs. A maintenance hold
is useful only when a job needs to cross the restart window; it is shared by
other tasks. Do not create holds routinely or release somebody else's hold.

The [2026-10-05 capability audit and Basaltwater feedback](evidence/basaltwater-development.md)
records measured readiness, useful workflows, device limitations and suggested
upstream improvements. Recheck the live VM before relying on historical evidence.

The [music development workflow](music-development.md) prepares deterministic
CC0 microphone WAV replay, exact project-pin diagnostics and isolated MuseScore
comparisons. After rerunning upgraded Basaltwater setup with
`--musescore --audio-tools --pdf-tools --av-tools`, use the optional `music_ready`,
`pdf_ready`, `score_review` and `library_pdf_review` recipes.
Fixture generation/replay works without new host packages and is included in
`--suite input` and the full gate, rather than the quick baseline. These are
development tools, with no new runtime dependency or bundled editor assets.

## Operating model

Use one coordinating/integration task and independent worktrees for changes that can truly proceed in parallel. Never have multiple editing agents share the primary checkout. Freeze the smallest needed contract before splitting work and integrate a working vertical slice frequently.

Good early parallel boundaries after `SongDocument` is reviewed are:

- byte parser plus MIDI fixtures;
- tempo/measure value objects and tests;
- SMuFL layout spike using constructed score fixtures;
- audio mixer/transport using constructed event fixtures;
- lesson content format and beginner copy.

Poor boundaries are “frontend” versus “backend,” “all tests,” or two agents editing the same scene/autoload. Fingering cannot start responsibly until pitches, onset grouping, and tuning order are fixed. UI integration cannot be outsourced without stable view models and error states.

## Backlog preparation

Every implementation issue should contain this compact contract:

```text
Outcome
  One user-observable or contract-level result.

In scope
  Exact behavior and files/modules likely involved.

Out of scope
  Adjacent tempting work the agent must leave alone.

Inputs and outputs
  Data types, ownership, error/diagnostic semantics.

Acceptance examples
  Happy path plus malformed, boundary, and recovery cases.

Verification
  Commands and any browser/manual evidence required.

Platform/i18n/a11y/license notes
  Explicit impact or “none, because …”.
```

Keep issues small enough that a reviewer can understand the whole diff. Split any task described as an entire parser, engraver, optimizer, or synth into fixture-backed behavior increments.

Suggested labels are `contract`, `vertical-slice`, `midi`, `music-model`, `arrangement`, `notation`, `audio`, `ui`, `lesson`, `platform-web`, `platform-desktop`, `a11y`, `i18n`, `security`, and `license-review`.

## Managed workspace lifecycle

First confirm the base revision and that the primary tree contains no unexpected user changes:

```bash
git -C /home/agent/repos/litetabs status --short --branch
git -C /home/agent/repos/litetabs rev-parse HEAD
```

Create a managed workspace for a bounded task:

```bash
basaltw agent workspace create /home/agent/repos/litetabs midi-running-status --base main --json
basaltw agent workspace list /home/agent/repos/litetabs --json
```

Give the agent the returned absolute worktree path, issue contract, required documents, allowed scope, and base commit. Use a different short task name for every concurrent task. Do not create ad hoc sibling clones.

Before handoff:

```bash
basaltw agent workspace status /absolute/managed/worktree --json
git -C /absolute/managed/worktree diff --check
```

The handoff reports changed files, design decisions, commands/results, known gaps, and commit SHA if a commit was requested. The integrator reviews the diff and tests behavior; a passing agent self-report is supporting evidence, not approval.

After integration, inspect and preview managed cleanup:

```bash
basaltw agent workspace status /absolute/managed/worktree --json
basaltw agent workspace remove /absolute/managed/worktree --dry-run --json
basaltw agent workspace remove /absolute/managed/worktree --json
```

The managed removal intentionally refuses dirty, unmerged, non-agent, or out-of-root targets. Resolve those states explicitly; never force-delete worktree data to make cleanup pass.

## Agent roles by stage

Roles describe review lenses, not long-lived silos.

### Contract owner

Maintains canonical data and diagnostics, resolves cross-module ambiguity, and integrates. This agent should make fewer feature edits while parallel tasks run.

### Musical correctness implementer/reviewer

Works from tiny explicit fixtures: pitches, ticks, measures, clefs, tab placements, and expected diagnostics. Human musician review is required before declaring visual output correct.

### Platform verifier

Checks web and desktop capability boundaries, host file exchange, persistence, audio unlock, exports, and logs. It does not rewrite core rules to patch a platform symptom.

### Beginner/accessibility reviewer

Traces the UI without assumed vocabulary and checks visible focus, non-color state, scaling, copy length, pseudolocalization, and recovery. True beginners still need to test the release.

### Adversarial reviewer

Looks specifically for unbounded import work, malformed byte reads, timing drift, stuck voices, nondeterminism, silent musical changes, missing attribution, and claims unsupported by evidence.

For a small team, one agent may take several roles sequentially. A feature author should not be the only reviewer of its musical fixtures or public claim.

## Implementation loop

1. **Discover:** read repository instructions and relevant planning docs; inspect existing contracts/tests; report conflicting user changes.
2. **State assumptions:** list only assumptions that affect behavior. Escalate decisions that would change product scope, public data, dependencies, or platform targets.
3. **Write/adjust fixtures:** express expected behavior before or alongside code. Generated binary MIDI fixtures need a readable source recipe/manifest.
4. **Implement narrowly:** keep pure core logic away from scenes and global state; add platform adapters rather than feature checks throughout the app.
5. **Verify locally:** run the quick baseline plus affected suites below. Use the standard full gate for cross-cutting or runner/toolchain changes. Intensive UI audits are opt-in and stay outside ordinary CI/releases.
6. **Verify the slice:** export/browser-test when platform-visible; test keyboard/narrow/pseudolocale when UI-visible; profile when timing/import-visible.
7. **Review diff and claims:** compare against issue acceptance and non-goals; update decisions/notices only when genuinely affected.
8. **Handoff evidence:** concise results, exact failures, screenshots/traces only where they demonstrate a requirement.

## Baseline verification

The default is a quick development baseline:

```bash
python3 scripts/verify.py
```

It runs all Python and JavaScript unit tests, checks the engine against the
build locked in `release/toolchain.json`, imports the project, runs the core algorithms and deliberate assertion
failure, boots the app, and checks whitespace. Each command prints its name and
elapsed time; the final result identifies the suites that ran.

```bash
# Add the affected suite to the quick baseline; repeat --suite to combine:
python3 scripts/verify.py --suite quick --suite ui-smoke
# Run only a focused category and its prerequisites:
python3 scripts/verify.py --suite input
# Inspect available categories and selected commands without launching tools:
python3 scripts/verify.py --suite layout --list
# Standard CI/release gate:
python3 scripts/verify.py --full
# Optional intensive audits, or every headless check including those audits:
python3 scripts/verify.py --suite ui-audit
python3 scripts/verify.py --extended
```

| Changed area | Additional suite(s) beyond `quick` |
| --- | --- |
| MIDI parsing, song model, notation/print geometry, guitar placement, library recipes | Core and library algorithm checks are already in `quick`; add `practice`/`ui-smoke` when their displayed behavior changes. |
| Synth voices, mixing, effects, audio scheduling | `audio`; also `input` for live-note/command behavior and `ui-smoke` for playback controls. |
| Keyboard/MIDI/microphone adapters, pitch detector/listener, tuner, sound commands | `input`; also `ui-smoke` for the learner controls. |
| Practice actions, playback navigation, scrolling/page following | `practice` and `ui-smoke` |
| Score drawing, responsive layout, interface modes, Theater, shared UI sizing | `ui-smoke`; optional `layout` for the larger layout/interface/Theater matrices. |
| Menu/search, appearance, translated labels | `ui-smoke`; optional `menu` or `practice-audit` for deeper presentation coverage. |
| Settings, learning progress, native host persistence, catalog learned-mark layout | `state` (and `ui-smoke` for catalog layout); optional `state-audit` adds the interface/viewport/text-size matrix. Web storage also needs the browser smoke below. |
| Python build/release/site/music tools or JavaScript host/cache bridges | Their unit tests are already in `quick`; `--suite python` or `--suite web` can run alone without Godot. |
| Godot pin/project configuration, test runner, broad app/core contracts | `--full`; the additional `editor` audit is opt-in. |

`ui` combines `ui-smoke`, `practice` and `state`. The compact UI smoke checks
wide and narrow/200% text layouts, Quick start, menu navigation, looping/speed,
pause, Theater and first-use/canceled microphone practice using simulated input.
The `practice` suite also injects a frame clock to check manual BPM overrides
across source tempo changes, count-ins and loop wraps without audio-device jitter.
State tests retain actual persistence, restart, corruption/future-schema
protection and recovery without traversing the large UI matrix.

`ui-audit` combines the optional `practice-audit`, `layout`, `menu` and
`state-audit` categories. The additional `editor` startup check is also optional;
`--import` already starts/scans the editor in every Godot category. `--extended`
runs the standard gate and all these audits, preserving the original assertion
inventory. A combined state/state-audit request runs the extended state test once.
The `smoke` category selects application boot alone.

All Godot categories automatically check the pin and import once. `input`
generates its WAV fixtures before replay; unrelated categories skip that work.
Combining suites never repeats their commands. Selection is explicit: the runner
does not infer dependencies from changed filenames. Widen the selected suites
when a change crosses the boundaries above.

CI on pushes to `main` and the release workflow use the standard `--full` gate.
Run it locally for cross-cutting, runner or toolchain changes. Isolated edits
need the quick baseline and affected categories. Intensive audits are
completely opt-in, including for releases. The manual **Prototype checks**
workflow offers an **extended** checkbox (off by default) to add UI/editor
audits. Use them for a specific investigation or occasional deeper checking.
Native draw, browser, physical-device and musical acceptance checks remain
separate.

Keep pull request activity out of the workflow triggers, including
`pull_request_target` and comment-driven commands. In repository **Settings →
Actions → General**, keep **Require approval for all external contributors**
enabled. GitHub evaluates workflow files proposed by fork pull requests, so
the repository setting also covers proposed additions and changes to triggers.
Keep repository write access limited to maintainers, since GitHub grants
workflow approval and manual dispatch to users with write access.

After editing `src/platform/bridge.js` or `src/platform/playing_bridge.js`, run
`python3 scripts/prepare_export.py` before verification. Both Web presets embed
these sources in their HTML head; the verifier rejects stale embedded copies.

The [input lifecycle audit](evidence/input-lifecycle-audit.md) records device
handler regression coverage and the corresponding browser smoke checks.

For a focused algorithm run after import:

```bash
godot --headless --path . --script res://tests/run_all.gd
```

Documentation-only changes use `git diff --check` and link/consistency review.
The original one-frame editor check aborts the asynchronous scan on this build;
the `editor` suite waits for import and allows 60 editor frames.

Do not hide engine warnings to obtain a green result. Treat new parser errors, orphan nodes/resources, leaked objects, and type warnings as failures unless a documented upstream issue makes that impossible.

For print changes, also run the optional native draw audit in a managed desktop:

```bash
basaltw desktop status
# Start the desktop if needed for this deliberate native application check:
basaltw desktop start
basaltw desktop exec -- godot --path . --log-file build/print-audit.log --script res://tests/print_render.gd
```

The launcher returns before Godot finishes. Inspect its launch status and the
log's `Native print` result, then review the PNGs and HTML under ignored
`build/print-audit/`. The audit exercises cancellation during an actual draw,
subsequent preparation, A4/Letter pagination and all three notation choices.
Headless checks cannot cover `RenderingServer.frame_post_draw`. See the
[player audit](evidence/player-audit.md) for findings and coverage limits.

Algorithm changes should report fixture counts and property iterations. Timing changes should report sample rate, stream mode, buffer size/queued latency, duration, platform, browser/build, max/p95 audible-position error, fixed output latency, underruns, control-response latency, and stuck-voice result. Record how audible position was observed; scheduler trace agreement alone cannot certify it. Performance comparisons use the same fixture and build type.

## Web export and shared preview

The managed VM keeps one published LibreTabs player, `libretabs-prototype`.
Refresh it and the guide after every integrated change they serve; this has
standing owner authorization (see [AGENTS.md](../AGENTS.md#keep-the-lan-site-current)).
Each refresh replaces the publication at its existing URL. Keep
branch experiments, release candidates and compatibility comparisons as local
exports unless the owner explicitly requests another publication. Versioned
release packages and public distribution follow the existing release workflow.

Host both the guide (`libretabs-guide`) and player (`libretabs-prototype`) on
the managed VM. The local guide's Play/Open player links must open that local
player. Discover its current URL with the gateway and supply it through
`PLAYER_URL` when building the guide. Keep private addresses out of tracked
source; the generated local guide may contain the discovered URL. Omit
`--threaded-player` and `--compatibility-player` for this guide so it reuses the
single player publication. Public Pages builds continue bundling their players
through the release workflow.

The September 2026 planning inventory reported desktop and web templates;
recheck rather than assuming that historical result still applies. Before
publishing a web-facing slice, run the quick baseline and the affected suites
from the table above, then use the managed export:

```bash
basaltw agent doctor --capability development --json
python3 scripts/verify.py
python3 scripts/prepare_export.py
basaltwater-web publish godot libretabs-prototype --json
```

The managed Godot exporter reads the preset's embedded HTML head. Run
`prepare_export.py` after changing either platform bridge so the preview includes
the current JavaScript; the release/export scripts perform this step themselves.

Use the `game` value returned by publication:

```bash
basaltwater-web url GAME
basaltwater-web doctor GAME
```

Then rebuild and publish the local guide from a fresh task directory:

```bash
mkdir -p artifacts/generated
libretabs_preview_dir="$(mktemp -d artifacts/generated/local-preview.XXXXXX)"
libretabs_player_url="$(basaltwater-web url libretabs-prototype)"
PLAYER_URL="$libretabs_player_url" python3 scripts/build_site.py --output "$libretabs_preview_dir/guide"
# Pages needs this marker; the local gateway denies dotfiles.
rm "$libretabs_preview_dir/guide/.nojekyll"
basaltwater-web publish site libretabs-guide --output "$libretabs_preview_dir/guide" --no-build --json
basaltwater-web site doctor libretabs-guide
basaltwater-web site verify libretabs-guide --project . --output "$libretabs_preview_dir/guide" --json
basaltwater-web site url libretabs-guide
```

Open the guide and follow **Open player** to verify it stays on the local
managed origin and loads the current game. A healthy route alone does not
verify the link target or cached player version. Preserve selected evidence and
remove task staging under the [artifact-retention rules](artifact-retention.md).

Include direct clickable Markdown links to **both** pages in progress updates
after publication and in the final handoff. Repeat them when requesting manual
testing or reporting UI changes, with a short description of what is ready to
try and what was checked. Use the URLs returned by the two gateway commands;
shell discovery commands alone are not a testing handoff.

The returned HTTPS URL is authoritative. Do not start a public plain-HTTP server, edit Nginx/UFW, invent a local public URL, or bypass certificate checks. The evaluation `Web` preset is threaded following the measured mitigation in [decision 0002](decisions/0002-m0-evaluation-build.md). It remains static; the deployment must supply compatible cross-origin-isolation headers. The non-threaded comparison preset remains available.

A browser with an existing offline cache can initially load the previous release
while the update installs. After the updated worker activates, reload and confirm
the loaded page contains the intended change before collecting browser evidence.
An open document remains pinned to its release to avoid mixing engine/pack files.

Browser verification must at minimum check:

- canvas initialization and responsive size at device pixel ratios 1, 2 and 3; verify logical-to-CSS mapping, touch targets and orientation changes, not only viewport width;
- in short landscape viewports, inspect the initially visible score and exercise touch drags starting on score ink, container backgrounds and menu buttons; rotate back and verify controls remain readable;
- console errors and failed network requests;
- confirmed offline-ready cache followed by a network-disabled reload, interrupted/update recovery, and reconnect after complete storage loss;
- save confirmation, unavailable/quota-limited storage, and future-schema recovery;
- user-gesture audio unlock and blocked-audio recovery;
- browser MIDI file selection and malformed-file recovery;
- play/pause/seek/speed/loop behavior and background/foreground focus;
- keyboard focus and narrow/200%/pseudolocale layout.

Use the VM's managed browser or the collaborative T3 preview according to the installed browser guidance. Record browser name/version and URL with evidence. Do not weaken HTTPS trust to make a test pass.

## Fixture and artifact discipline

### MIDI fixtures

Prefer programmatically generated fixtures whose event listing is human-readable. Each fixture manifest records purpose, format, division, tracks/events, expected diagnostics, generator version, author, and license. Project-authored MIDI fixture data is CC0-1.0 by default. Include minimal files for each parser edge instead of relying only on real songs.

Keep a small licensed integration corpus outside `res://` unless it is intentionally exported. Never add a downloaded commercial song, scraped tab, or unknown-license MIDI to Git, issue attachments, or published builds.

### Visual goldens

Goldens are useful for geometry regressions but not sufficient for musical correctness. Pin viewport, scale, theme, font version, locale, and fixture. Review intentional changes and update only the affected images; never bulk-accept unexplained differences.

### Audio/timing evidence

Prefer event traces and numeric drift to recorded audio. If WAV captures are generated for debugging, keep them out of Git unless they are tiny, deterministic, and explicitly licensed as test fixtures.

## Dependency changes

An agent proposing a dependency must provide:

- exact repository/package and pinned version or commit;
- license plus transitive/binary/asset licenses;
- supported Godot and target platforms, especially web;
- maintenance/activity evidence and known limitations;
- size/startup/runtime effect;
- a minimal alternative, including doing the narrow work locally;
- removal/replacement cost.

Do not vendor code during an exploratory issue. First produce the bake-off result, then land the dependency and notices as a separate reviewable change.

## Decision records

Create `docs/decisions/NNNN-short-title.md` from the repository template when accepting or reversing a decision about stack, parser, audio backend, file bridge, canonical model, dependency, license, supported MIDI contract, or platform target. Include context, decision, alternatives, consequences, and evidence date. Small implementation details belong near code/tests instead.

Decision 0001 records the MVP musical contracts. Owner decision 0005 retains Godot and defers screen-reader integration; outstanding technical/platform measurements remain required and must not be represented as passing.

## Human checkpoints

Stop and request owner direction when evidence forces a choice among materially different products, such as:

- live note assessment in or out of MVP;
- web-first versus a desktop-first constraint;
- staff-literacy-first versus tab-first lessons;
- allowing automatic octave shifts/dropped notes;
- adopting a copyleft or platform-limited dependency;
- distributing any third-party song, font, or SoundFont with ambiguous terms.

Request musician review at M3 and true-beginner sessions at M1/M5. Agents can prepare scripts and synthesize results but should not impersonate those users.

## Suggested first issue sequence

1. Bootstrap Godot project, test entry point, exports, and third-party notice file.
2. Define immutable `MidiSource`, `SongDocument`, `PracticePart`, channel ownership, source/display intervals, diagnostics, rational/tick conventions, and fixture builder using decision 0001.
3. Create the parser bake-off fixtures and report; do not build UI yet.
4. In parallel after contract review: host file adapter, notation proof, and audio/transport proof.
5. Integrate the M0 vertical slice and run the decision gate.

Only after step 5 should the project invest in production scenes or lesson artwork.
