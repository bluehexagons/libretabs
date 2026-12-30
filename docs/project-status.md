# Project handoff

To use the current player, start with the [user guide](user-guide.md).

Snapshot date: 2026-12-22. Current phase: evaluating public **prototype releases**.

The [evidence records](evidence/README.md) are dated snapshots. This handoff is
the current summary; older measurements remain useful for their stated scope.

## Current outcome

The project now builds with Godot 4.8 and follows the newest stable engine
([decision 0032](decisions/0032-track-latest-godot.md)). Prereleases through
prototype.21 and the browser and device observations below come from 4.7.2
builds; they are not evidence for 4.8. Prototype.22 is the first 4.8 release,
with [bounded checks](evidence/release-2026-12-22.md).

LibreTabs has a runnable Godot practice player: local MIDI import, project-authored
examples, synchronized staff/tab, generated audio, count-in, tempo, seeking,
loops, saved preferences, keyboard reference notes, responsive control placement,
light/dark/midnight appearance, printing, Theater and capture layouts. Songs
offers filters and short previews. Optional microphone listening, a tuner, MIDI
input and an on-screen piano provide local live-playing feedback; microphone
pitch estimates are limited to one note at a time. The default library contains
34 public-domain or traditional teaching arrangements and an original two-hand
piano study. The six-lesson course and musical/platform acceptance gates remain
incomplete.

The [practice feedback follow-up](evidence/practice-feedback-2026-11-01.md)
adds saved pause-on-seek/restart defaults, a pinned compact song browser, smaller
catalog cards, a slow-tempo-friendly slider, 20–400% Theater zoom and independent
current/next-note styles with a plain-score action. It preserves the shared
transport, import bytes and explicit Play after song switching. See decision 0029.

The [song details and tempo follow-up](evidence/song-details-and-tempo-2026-11-01.md)
adds expanded details with sourced history for the 29 historical tunes, short
catalog titles, marked speed detents and a session-only manual BPM reference.
Relative speed scales that reference; the shared transport and original tempo
map remain intact. See decision 0030.

The [repertoire research follow-up](evidence/repertoire-research-2026-11-01.md)
adds an explicitly labeled 1881 lilting Row variant, the 1888 Skye melody and
Bayly’s Long, Long Ago from an edition catalogued 1845. Historical credits,
performance references and edition differences are documented in expanded
details. The original straight Row study remains; Für Elise and Greensleeves
history wording is more precise. That update brought the library to 33 entries.

The [slider correction](evidence/slider-distance-2026-11-01.md) adds more slow-speed
marks, removes crowded marks on narrow tracks and replaces percentage thresholds
with a small screen-distance snap radius shared by slow and fast settings.
The [fraction follow-up](evidence/practice-fractions-2026-11-01.md) prioritizes
half/quarter/eighth/sixteenth-speed marks and presets, preserving exact fractional
percentages in playback, captions and adjustments.

The [speed gesture audit](evidence/speed-gesture-audit-2026-11-08.md) adds a
compact Playback control panel, session-only slider ranges and a pull-up enlarged
readout with fine adjustment. Relative dragging keeps the pressed control in
place and commits once on release. Hundredth precision and browser cancellation
fixes have native and exported-browser checks across aspect ratios and enlarged
text; physical-device acceptance remains open.

The [detents and playback follow-up](evidence/speed-detents-playback-2026-11-08.md)
adds drag snapping with jitter tolerance, readable fraction captions and a 10%
minimum speed; lower base BPM supports slower practice. Play/resume and Restart
use the enabled count-in at any position, and Restart always plays. The saved
pause-navigation preference now applies only to seeking. Full verification,
the targeted practice audit and exported-browser interaction checks pass.

The [CI follow-up](evidence/ci-followup-2026-11-01.md) repairs the compact-card
layout assertion, restores pinned browsing on Back from details, and adds
deterministic BPM/count-in/loop scheduling and canceled-slider regressions to
the standard gate. Local full verification and GitHub CI pass.

[Studio](decisions/0033-studio-workspaces.md) is the default player on new devices.
Read, Practice and Parts share a session with editable panels and optional
illustrated Quick start. Menu → Screen & interface → Interface still offers
Classic, Focus, Touch and Workspace, and keeps an existing saved choice.
See the [earlier interface comparison](evidence/interface-comparison-2026-10-08.md)
and decision 0027 for the shared toolbar implementations.

The [player feedback follow-up](evidence/player-feedback-2026-10-08.md) makes
those candidates structurally different: a top-toolbar music stand, a touch
console and a controls rail with a score inspector. Icon-only buttons center
their symbols. Capture opens with visible controls and pointer; Clean frame
hides only the toolbar, which tap/F10 reveals again. Tuner refinement corrects
a reproduced sharp interpolation bias, improves soft electronic-piano pickup
and steadies the gauge. Native render and synthetic audio checks pass; physical
phone/instrument testing and browser interaction remain open.

The [navigation follow-up](evidence/practice-navigation-2026-10-08.md) keeps hover
captions quiet while playing or using the keyboard, bounds score seeking to the
actual song end, smooths its presentation and adds beat dots beside the starting
music. Every regular phone layout keeps a timeline; Focus uses a compact top
header, Touch a thumb console, and Workspace an icon rail when space permits.
Native appearance/tooltip and automated geometry checks pass; browser/physical
phone acceptance remains open.

The [hover cleanup](evidence/hover-cleanup-2026-10-09.md) removes repeated labels
from actions, dropdowns, counters, library details and input forms. Unlabeled
icons and clipped titles retain useful captions; explicit help remains reachable.
Native mouse checks pass. The managed source export now renders in T3 preview,
and keyboard F1 opens full help; this does not close the broader release/browser
or physical-device acceptance gates.

The [options menu follow-up](evidence/menu-organization-2026-10-09.md) replaces
the flat Menu and Settings lists with a shared category directory and a search
field for individual settings. Cards adapt to screen width and text size; Songs
and Tuner remain direct shortcuts. Back keeps search, scroll and keyboard focus.
The source checks include navigation and enlarged-text geometry; see the dated
record for native and browser evidence and its limits.
The [options detail audit](evidence/options-polish-2026-10-09.md) groups
appearance controls, puts text size first, expands search to instrument and
setting labels, and restores typing immediately on Back. Search results show
their category and use wider cards on phones; About holds license notices and
offline readiness.

Settings now also retain regular reading mode, keyboard visibility/feedback,
library sorting and tuner instrument/sensitivity/reference. Manual learned marks
are reversible for library pieces, exercises and reopened imported MIDI. Reset
settings preserves marks; clearing marks is a separate confirmed action. See
decision 0028 and the [local-state checks](evidence/local-state-2026-10-08.md).
The course, lesson resume and progress export remain open.

Godot is retained by [owner decision 0005](decisions/0005-godot-and-appearance.md).
Full screen-reader integration is deferred; it no longer blocks product work or
requires an Electron/Tauri comparison. Keyboard access, readable text, touch
targets and non-color cues remain requirements. Platform and timing evidence
must still be gathered; the stack decision is not a technical pass.

Both the guide and player are hosted on the managed VM. The local guide's Play
links open the local player. Discover their URLs with
`basaltwater-web site url libretabs-guide` and
`basaltwater-web url libretabs-prototype`; see the
[development workflow](agentic-development.md#web-export-and-shared-preview).
Agent testing handoffs include clickable links to both pages. They are available
on the managed network and are not public launch URLs. See the
[local hosting verification](evidence/local-hosting-2026-11-01.md).

## Distribution readiness

- A one-action GitHub Actions release verifies source, builds pinned web, Windows
  x86_64 and Linux x86_64 packages, publishes the prerelease, and deploys GitHub
  Pages. Desktop packages use official release templates, not the editor.
  Checksums, notices, and curated or generated release notes accompany releases.
- The latest public evaluation prerelease is
  [`0.0.1-prototype.22`](https://github.com/bluehexagons/libretabs/releases/tag/v0.0.1-prototype.22),
  published on 2026-12-22. Its downloaded Linux package and hosted players pass
  the [release checks](evidence/release-2026-12-22.md); Windows runtime, phones
  and audible timing remain open. An earlier, fuller review covers
  [`0.0.1-prototype.19`](https://github.com/bluehexagons/libretabs/releases/tag/v0.0.1-prototype.19),
  published on 2026-10-21 by that workflow. Its web, Windows, Linux, manifest
  and checksum assets pass downloaded-package review. The exact Linux binary
  renders welcome and practice, advances playback and pauses without Godot on
  PATH; Windows runtime remains open. Public web assets pass hash/MIME checks,
  and the guide and both players name prototype.19. Both players render, advance
  playback, pause and reload with complete caches. The compatibility player
  remains slow in managed preview, and the threaded sample reports two startup
  underruns. Physical phones, normal foreground performance and audible timing
  remain manual checks. The standard release suite passed locally in 65 seconds;
  intensive UI audits remain optional. See the
  [release verification](evidence/release-2026-10-21.md) for exact source,
  workflows, artifacts and limits. Earlier records retain
  [prototype.18's navigation checks](evidence/practice-navigation-2026-10-08.md),
  [prototype.17's tuner/capture checks](evidence/player-feedback-2026-10-08.md),
  [prototype.16's saved-state checks](evidence/local-state-2026-10-08.md) and
  [prototype.15's public rendering evidence](evidence/interface-comparison-2026-10-08.md).
  The Pages guide links to versioned downloads when deployed with a release
  version; a standalone source deployment can show “current source build” instead.
- The repository is public. The [instructional/download site](https://bluehexagons.github.io/libretabs/)
  now links to live threaded and compatibility players on Pages. Earlier prototype Chromium checks
  confirmed both builds render; the threaded build remains isolated on an offline
  reload. Private vulnerability reporting is enabled in GitHub.
- The Godot infra-tools manifest and export script support explicit VM
  deployments. The real staged export was tested locally. The production VM,
  public domain, DNS/TLS and actual target deployment remain to be configured.
- Final VM and itch.io URLs are unset. Set the Pages workflow's PLAYER_URL and
  ITCH_URL variables when those destinations are tested and ready.

See the [release guide](releases.md) for commands and
[hosting evidence](evidence/site-and-vm-hosting.md) for the tested boundaries.

## Next work, in order

1. **Evaluate the published packages.** Follow the [launch checklist](launch-checklist.md),
   record device evidence and known issues, and test the exact downloaded native
   packages. Export and checksum success alone are not a device pass.
2. **Publish the remaining channels.** Configure the target VM and itch page,
   test each real destination, then add their URLs to the instructional site.
3. **Gather first-time-user feedback.** Observe choosing music, finding Play,
   following the next string/fret, changing tempo, looping and recovering from
   an unsuitable MIDI file. Record confusing actions without treating this as
   a substitute for teacher/musician review.
4. **Close technical and musical evidence gaps.** Capture independent audible
   timing, physical browser/device results, difficult-import resource use and
   offline/update/storage recovery. Continue the bounded roadmap toward reviewed
   lessons and more faithful musical interpretation.

## Open limits

Notation and guitar placement are prototype projections. Complete musical
interpretation, comfortable phrase fingering, controller/sustain/bend fidelity,
reviewed lessons and the production import budget remain roadmap work. Do not
present placement coverage as the M3 compatibility-corpus result.

The repository is bluehexagons/libretabs; its local checkout is named litetabs.
Software is Apache-2.0, original documentation/music/fixtures are CC0-1.0, and
third-party notices remain separate. Name confirmation and support ownership
need owner attention before public alpha. Native packages
are unsigned; signing is future release work. Broader contributor recruitment
also needs a contribution-conduct policy and repository-protection review.

The [prototype.13 feedback review](evidence/player-feedback-2026-10-07.md) records
the combined scrolling/pages dropdown, playback-preserving re-centering,
joined printable systems and song filenames, graphical tuner, SVG actions and
song-card hierarchy. Its package and browser checks passed; follow the release's
manual checklist for navigation, printing, piano/microphone tuning and phones.
The [prototype.12 release audit](evidence/release-audit-2026-10-07.md) retains
earlier focus, wrapping and release-version evidence.

The [latest maintenance review](evidence/maintenance-2026-12-21.md) moves to
Godot 4.8, keeps dismissed license notices closed, repairs the optional audits
and removes unused strings.
The [October review](evidence/maintenance-2026-10-20.md) fixes first-use
microphone practice, aligns development readiness with installed templates,
rejects incomplete web release inventories, and refreshes current menu directions.
The [earlier review](evidence/maintenance-2026-10-05.md) retains release-input and
file-picker fixes, dependency checks and verification coverage.

The [whole-library song review](evidence/song-review-2026-10-05.md) records
Greensleeves/Aura Lee melody corrections, Canon bass timing, explicit octave
lowering for staff readability and checks across all 30 catalog songs. These
remain teaching realizations awaiting musician acceptance.

The [controls and tuner follow-up](evidence/controls-and-tuner-2026-10-07.md)
adds reachable landscape controls, one-action listening/practice entry, prominent
instrument selection, optional input setup, musical mute with audible metronome,
quieter backgrounds and a utility-focused Pages guide. The prototype.14 notes
contain the next phone and instrument test checklist. Its full local/CI checks,
downloaded package identities/checksums, Linux launch and public Pages/browser
checks passed. The threaded player retains isolation on a network-disabled
reload; physical phone and microphone acceptance remain open.
