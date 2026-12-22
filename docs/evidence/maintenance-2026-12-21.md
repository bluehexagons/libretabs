# Maintenance review — 2026-12-21

Project-authored documentation, dedicated under CC0-1.0.

The pass started from clean `main` at `086472a`. It covered the engine
version, the existing prototype's dialogs and nested scrolling, the optional
UI audits, translations and browser diagnostics. It changes no platform,
source-song or MVP contract.

## Findings addressed

- **Engine version:** the project now tracks the newest stable Godot, moving
  from 4.7.2 to 4.8, with a script that updates the checksum lock. See
  [decision 0032](../decisions/0032-track-latest-godot.md).
- **Nested scrolling on 4.8:** focusing a control still clipped by the pinned
  song browser raised an engine error. The app now reveals the browser first.
- **License notices:** Escape only hid the dialog, so the next window resize
  reopened it. Dismissing it now frees it.
- **Optional audits:** the local-state audit looked for the learned mark without
  opening the library tools that now hold it. Two audits also ran close to the
  verifier's 120-second limit, and CI's ten minutes could not fit the optional
  run. Both limits are higher.
- **Translations:** 84 unreferenced strings were removed, and a Python test now
  rejects duplicate keys and missing literal keys.
- **Composer credits:** the compact song cards had dropped their credit line.
  Cards and song details now show the composer or tradition, and both song
  searches match it.
- **CI upkeep:** the owner chose to do without Dependabot, so its configuration
  is gone and reviews check the action pins, which were current. The test-only
  Node pin moved from 24.24.0 to the 26.15.1 LTS.
- **Browser diagnostics:** `?trace` evidence moved from two very long lines in
  the app controller to `src/ui/trace_evidence.gd`, and UI smoke now reads it.

## Verification

On Godot 4.8, the standard `python3 scripts/verify.py --full` gate and the
`ui-audit` and `editor` suites passed; the audits caught the local-state and
notices problems above and passed once they were fixed. Local web, Windows and
Linux packages built, and the Linux binary booted headless.

A local web export in headless Chromium on the managed VM booted
cross-origin isolated, played and paused without audio underruns, published
`?trace` evidence and reloaded offline.

Windows runtime, physical devices, browsers other than Chromium, audible output
and timing were not checked. Earlier browser and device observations were made
on 4.7.2 builds.

## LAN site refresh — 2026-12-22

The managed player and guide still served builds from 2026-11-30, because the
instructions only allowed refreshing for authorized updates. Keeping both
current now has standing authorization in [AGENTS.md](../../AGENTS.md). Both
were republished from `ca3e112` and passed publication verification. In headless
Chromium on the VM, the guide's **Open player** link loaded the player
cross-origin isolated, and it played without audio underruns or console errors.
No client device was tested, and no release was published.

## Importer and large-file check — 2026-12-22

About 6,000 files, damaged copies of the bundled MIDI and hand-built extremes
within the import limits, were run through the importer and the derived views.
None crashed, hung or raised a script error. Some accepted files stalled:

| Case | Before | After |
| --- | --- | --- |
| Pick-friendly view of 340 six-note strums | 18 s | 0.03 s |
| Play with 4,000 tempo changes | 4 s | 0.05 s |
| Pick-friendly view of one 256-note chord | 34 s | 6 s |

Chord search now works each cost out once and reuses the shape for a repeated
chord. Its placements matched the previous code in 934 comparisons, though
without the 256-note chord. Tempo conversion searches a running total instead of
walking the tempo list. The single giant chord is not playable music and was
left slow. Timings are headless on the managed VM; browsers are slower.

The fixes passed the full gate and the practice audit and were republished to
the LAN site from `39b3286`. The release workflow, not run since the move to
4.8, then built web, Windows and Linux packages with publishing and Pages
deployment off
([run 51057137607](https://github.com/bluehexagons/libretabs/actions/runs/51057137607)).
Nothing was released, and the built packages were not downloaded or launched.

## Cut-off and cosmetic text — 2026-12-22

Every drawer and practice layout was rendered at seven sizes, from 320×568 with
150% text to 1920×1080, and checked for clipped or mid-word text.

- Narrow phones show **Search** where "Title or composer" does not fit.
- Closed dropdowns wrap long choices. Drawer titles move below Back and Close
  when they would break inside a word.
- The pinned song list wraps names on screens at least 600 px tall and ends them
  with an ellipsis on shorter ones. "Current" now leads the current song's name.
- The toolbar shows "Smooth scrolling" and "Spacing: 100%" whole.
- The lettering choices are now **Rounded** and **Simple**.
- **Capture & overlay** showed `CAPTURE_BACKGROUND` instead of its label. The
  earlier translation cleanup removed a key that the code composes at run time.
  UI smoke now fails on any caption that reads as a raw key.

The full gate and the UI audits passed. These are software renders on the managed
VM; no phone or other client device was tested.

## Release check — 2026-12-22

The desktop window was always 1100×850, so on a 1280×800 or 1366×768 screen the
playback controls opened off screen. The app now shrinks and centers a window
that does not fit. A locally built Linux package was checked on virtual
1366×768, 1280×800 and 1920×1080 screens. Windows behavior is untested.

A second audit of the removed translations found no other label the code still
composes.
