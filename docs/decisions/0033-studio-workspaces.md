<!-- SPDX-License-Identifier: CC0-1.0 -->
# 0033 — Studio workspaces in the player

The owner requested the panel and first-notes design in the Godot game.
Studio becomes the default for a new installation and after a settings reset.
An explicit saved interface still wins. This updates the default and widget
lifetime guidance in [0027](0027-interchangeable-practice-interfaces.md).
Classic, Touch, Focus and Workspace remain available for existing setups.

## One session

The Studio surface borrows the existing score frame, live input and pinned
song browser. Theater and Capture still own their original presentations.
Parts uses a second projection of the same document and reads the practice
tick. A layout change never starts a new song, input connection or clock.
Workspace shortcuts that overlap the playable computer keyboard use Shift.

Quick start appears on the first visit unless a saved preference says
otherwise. The drawing reflects the selected arrangement, including its
limitations. A single-note reference uses a temporary synth voice. A bar
audition temporarily configures the existing transport with the selected part
at half reference speed. It restores the previous position when stopped or
finished. Slow repeat sets a real loop and requests four pulses for that start.
The normal count-in length and the saved mix stay untouched.

## Layout storage

The host stores one versioned Studio value under the display key `studio`.
Native uses the display configuration file. Web uses `libretabs.studio.v1`.
The maximum encoded length is 16,384 characters. Validation requires three
built-in workspaces and allows two named copies. Each has a binary split tree,
a single protected primary score, unique tools, sizes, zoom and compact tab
order. The current workspace, independent instrument orientation and placement
preferences for desktop, portrait and landscape are device settings.
The saved data contains no song, audio, microphone permission or practice
result. The standard settings reset removes it. Invalid data falls back to
defaults with a storage notice.

Compact layouts project the saved tools into tabs without rewriting the
desktop splits. Arrange has a temporary history and Cancel restores its
starting layout. No new platform, runtime dependency or course content is
required. The M0 platform and learner validation gates remain open.
