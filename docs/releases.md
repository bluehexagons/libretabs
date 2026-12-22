# Releasing a prototype

LibreTabs releases are manual so ordinary commits do not pay for multi-platform
exports. The standard path is one GitHub Actions run: it tests the source, builds
the web, Windows x86_64, and Linux x86_64 packages, publishes a GitHub prerelease,
and updates the GitHub Pages guide and both browser players.

## Release from GitHub Actions

1. Commit and push the intended `main` revision. Check that the normal verification
   workflow is green.
2. Open **Actions → Release LibreTabs → Run workflow** and select `main`.
3. Leave **version** empty to select the next prototype version. Enter a
   version only when deliberately changing the version sequence. Keep **publish
   release** and **deploy Pages** enabled for the normal release.
4. Wait for the workflow. Its release job verifies the source, exports every
   package, and retains the artifact. A separate write-scoped job uploads the
   complete prerelease to a draft and publishes it only after all assets upload.
   Its Pages job then exports the threaded and compatibility players and deploys
   the guide that names and links to that same version.
   Both hosted players and downloadable packages show that version in
   **Menu → Help & app → About LibreTabs**. Versioned web exports use a temporary tracked
   HEAD snapshot, leaving the working project's development version unchanged.
5. Open the published release and the [guide](https://bluehexagons.github.io/libretabs/)
   in a fresh browser profile. Check `/play/`, `/play-compatible/`, audio, reload,
   and one downloaded desktop package before sharing the version.

The workflow creates downloadable workflow artifacts for seven days. A failed job
does not overwrite a package or published release. If Pages fails after the
prerelease is public, the previous Pages deployment remains live; fix the failure
and run **Deploy GitHub Pages** with that published version. Inspect any resulting
GitHub draft before choosing whether to retry with a new version.

For a package-only review run, turn off both **publish release** and **deploy
Pages**. The artifact is still built and retained, but no public release or
versioned Pages link is created.

The release job checks GitHub tags and draft or published releases before it
downloads templates. An automatically selected version skips an interrupted
draft's number; an entered occupied version stops immediately.

## Release notes

For a curated public explanation, commit
`release/notes/MAJOR.MINOR.PATCH-prototype.NUMBER.md` before dispatching. The
workflow uses that file unchanged. When no file exists, it creates a concise note
from commit subjects since the preceding prototype tag, then uses it for the
GitHub release. Generated notes are appropriate for a routine evaluation build;
add a curated note when testers need specific upgrade, evidence, or known-limit
guidance.

To preview the selection locally:

```sh
python3 scripts/validate_release_request.py
python3 scripts/validate_release_request.py 0.0.1-prototype.4 \
  --notes-output /tmp/libretabs-release-notes.md
```

The first command prints the automatically selected next version. The second
writes either the committed note or generated Markdown without changing the
working tree.

## Refresh Pages without a release

Use **Actions → Deploy GitHub Pages → Run workflow** on `main` only when a guide
or hosted-player refresh is needed without publishing packages. Enter the already
published version if the guide should link directly to it; leave it blank for a
source-build guide. Leave **deploy** enabled for the normal update. This workflow
only exports web builds and does not create a GitHub release.

GitHub Pages can host both players because their exports use the configured
isolation support. `/play/` is the threaded build; `/play-compatible/` avoids
threads for browsers that cannot run the primary player and may have less
consistent performance or audio timing.

## Move to a newer Godot release

`release/toolchain.json` follows the newest stable Godot
([decision 0032](decisions/0032-track-latest-godot.md)):

```sh
python3 scripts/update_toolchain.py --check   # exit 1 when a newer release exists
python3 scripts/update_toolchain.py           # rewrite the lock and project.godot
```

Afterwards, compare the new `web_release.zip` `godot.html` with
`src/platform/web_shell.html`, read the upgrade guide, run
`python3 scripts/verify.py --full`, and update the engine row in
`third_party/README.md`.

## Local builds and other hosts

Use a clean checkout and the locked toolchain for a local package build:

On a managed VM, first run `python3 scripts/development_ready.py --json`.
When the installed engine matches the exact pin and the required target templates
are present, reuse it with `export GODOT="$(command -v godot)"` and start at the
verification command below. Other environments can install once into
`.tools/godot` and reuse that directory across tasks. Follow
[artifact retention](artifact-retention.md) for downloaded archives and disposable
extraction directories.

```sh
export GODOT="$(python3 scripts/install_toolchain.py --directory "$PWD/.tools/godot" --templates)"
python3 scripts/verify.py --full
python3 scripts/generate_fixtures.py
python3 scripts/prepare_export.py
git diff --exit-code
python3 scripts/release.py --version 0.0.1-prototype.4
```

Each output directory includes ZIPs, `manifest.json`, and `SHA256SUMS`. Publish
an already verified local package only with `scripts/publish_release.py`; it stages
a GitHub draft before making it public. See `--help` for GitHub and itch.io
arguments. The web ZIP needs HTTPS and COOP/COEP isolation headers; verify a VM
deployment with `python3 scripts/check_web_release.py https://YOUR_HOST/`.

Desktop packages are unsigned evaluation builds. Do not replace published assets:
fix the issue and release a new prototype version. Android, signing, stores, and
additional architectures remain future work.
