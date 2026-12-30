# LibreTabs

[Play on GitHub Pages](https://bluehexagons.github.io/libretabs/play/) · [Guide and downloads](https://bluehexagons.github.io/libretabs/) · [Report a problem](https://github.com/bluehexagons/libretabs/issues)

LibreTabs helps you practice guitar by showing which strings and frets to play.
Listen to a built-in tune, slow it down, and repeat a short section while you play
along. Guitar tablature (tabs) gives the string and fret numbers; sheet music
shows pitch and rhythm alongside it. No account or music file is needed to start.

This is an early prototype, not a complete guitar course. Optional microphone
listening estimates one note at a time, and MIDI or on-screen piano input can
show pitch and timing feedback. Chords are not assessed reliably. The planned
six lessons and musical, timing, accessibility and device checks remain open.

## Your first session

1. **Listen.** On a fresh launch, **Ode to Joy** is ready. Press **Play**, or choose **Hear 4 notes** in **Quick start** to hear the opening slowly.
2. **Follow a few notes.** Try **0–0–1–3** on the top tab line for the thinnest
   string. **0** means pluck without pressing. **1** and **3** tell you which
   metal strip, or fret, to press just behind.
3. **Repeat one measure.** Tap the opening music. Choose **Repeat slowly**
   in **Quick start** for four clicks and a repeating passage. A measure is a group of beats
   between vertical lines. The guide shows how to repeat the opening even
   after it scrolls out of view.

The [first-session guide](docs/user-guide.md#your-first-five-minutes) walks through
this passage and suggests what to play next on guitar or piano. For help inside
the player, open **Menu → Help & app → Help** or press **?**.
Switch between **Read**, **Practice** and **Parts** while playing.
[Arrange panels](docs/user-guide.md#arrange-your-workspace) to put tools
within reach or to compare two parts.

The project is maintained by **bluehexagons**. It is operated without paid
editions, subscriptions, advertising or data monetization. That describes the
project's operation; the Apache-2.0 license still permits downstream commercial
use and redistribution.

## Try the prototype

Versioned packages are published through [GitHub Releases](https://github.com/bluehexagons/libretabs/releases)
when available. The [public guide](https://bluehexagons.github.io/libretabs/)
contains the Pages players. A browser build may reload once while it prepares
offline files and cross-origin isolation. The guide and release pages are the
public entry points; the managed preview used during development is not a public
launch URL.

The Songs drawer includes 34 teaching arrangements of public-domain works and
traditional melodies, plus an original two-hand piano study. Try **Hot Cross
Buns** for a three-note tune or **Mary Had a Little Lamb** for longer phrases.
Open **About** for practice cues, history and sources. Pin Songs for one-tap
switching during practice.

The player also includes technical examples and opens local Standard MIDI File
format 0 or 1 files. Imported files stay on the device for the session.

The player currently supports generated practice sound, basic guitar placement,
staff/tab display, count-in, tempo, seeking, looping, keyboard reference notes,
printing and a capture layout. Arrangements are simplified projections, not
authoritative editions, and the built-in repertoire has not yet had musician
review. The [M0 evidence record](docs/evidence/m0-prototype.md) lists measured
results and open checks.

## For contributors: run locally

Use the Godot build recorded in [`release/toolchain.json`](release/toolchain.json),
which follows the newest stable release. For browser adapter tests use Node.js
24.24.0+ within 24.x, or 26.15.0+ within 26.x.
`.nvmrc` selects Node 26.15.1, the current LTS (`nvm use`). With those tools installed:

```bash
python3 scripts/verify.py
godot --path .
```

Verification defaults to quick unit/core/boot checks. Add affected categories
with `--suite`, inspect them with `--list`, or run the standard CI/release gate
with `--full`. Intensive UI audits are opt-in through `--extended`; see
[suite selection](docs/agentic-development.md#baseline-verification).

For release packages, use the [release guide](docs/releases.md). For agent
workflows and managed web exports, see [agentic development](docs/agentic-development.md).

## Contribute

Start with a small, reviewable change. Read [Contributing](CONTRIBUTING.md),
the [product specification](docs/product.md), and the [architecture](docs/architecture.md)
before changing code or bundled content. Keep changes within a bounded roadmap
issue, add focused tests when behavior changes, and describe what you checked.

### Contribute an original CC0 work

Musicians may contribute original melodies, exercises or arrangements to the
default library when they own the material and are willing to dedicate the
submitted material to [CC0 1.0](LICENSES/CC0-1.0.txt). A useful submission
includes:

- the title, contributor credit, intended use, tuning, meter, pitch range and a
  short difficulty note;
- the MIDI plus a readable note/measure description or generator recipe, so the
  material can be regenerated and reviewed;
- a clear statement that the contributor owns the submitted music and any
  arrangement, or has authority to dedicate it to CC0;
- a provenance note in [the library record](content/library/README.md), with
  source and license details for anything not entirely project-authored; and
- the applicable core and UI suites from the
  [verification guide](docs/agentic-development.md#baseline-verification).

Public-domain source music may be arranged for LibreTabs, but a downloaded MIDI,
modern arrangement, recording, tab or score is not automatically CC0. Keep
third-party material out of the default bundle until its exact license,
attribution and modifications are recorded in [third-party provenance](third_party/README.md).
Credit is welcome for CC0 contributions even when it is not required.

## Project documents

- [User guide](docs/user-guide.md) — step-by-step practice and feature reference
- [Project status](docs/project-status.md) — current prototype state and next work
- [Product and MVP specification](docs/product.md)
- [Technical architecture](docs/architecture.md)
- [MVP roadmap](docs/mvp-roadmap.md)
- [Research and source review](docs/research.md)
- [Default music provenance](content/library/README.md)
- [Release and hosting guide](docs/releases.md)
- [Privacy in the prototype](docs/privacy.md)
- [Decision records](docs/decisions/README.md)
- [License scope](LICENSES/README.md)
- [Security reporting](SECURITY.md)

## License scope

- LibreTabs software, tests, scripts and configuration are licensed under the
  [Apache License 2.0](LICENSE).
- Project-authored documentation, lessons, illustrations, original music and
  MIDI fixtures are dedicated under [CC0 1.0](LICENSES/CC0-1.0.txt).
- Third-party work keeps its own license and provenance record; it is not
  relicensed by being included in this repository.

See [LICENSES/README.md](LICENSES/README.md) for the path-level policy.
