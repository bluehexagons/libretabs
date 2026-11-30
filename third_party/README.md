# Third-party provenance

The evaluation build includes the Bravura font and a modified Godot HTML export shell, recorded below.

Before adding one, record it here and preserve its complete required license/notice files. Inclusion does not relicense the work under LibreTabs' Apache-2.0 or CC0-1.0 defaults.

| Component/material | Upstream source | Pinned version or commit | License | Required attribution/notices | Modifications | Used at paths | Review date |
| --- | --- | --- | --- | --- | --- | --- | --- |

Also record transitive code and asset licenses, redistribution restrictions, supported Godot/platform targets, and whether the item is bundled or used only as a development tool. Do not add unknown-license songs, tablature, MIDI files, samples, fonts, or SoundFonts.

## M0 prototype dependencies (2026-09-07)

| Component | Source / exact pin | License / notices | Modifications / used paths |
| --- | --- | --- | --- |
| Godot | Engine `4.7.2.stable.official.ed1daf0bf`; matching managed web templates | MIT; in-app engine license and engine-provided copyright/dependency notices | Unmodified runtime/toolchain; not vendored in Git |
| Bravura | https://github.com/steinbergmedia/bravura at `37b194378b710cc40e406ab6c4b07608bb9548ae` | SIL OFL 1.1; copyright and reserved font name in `assets/fonts/Bravura-LICENSE.txt` | Unmodified `redist/otf/Bravura.otf` at `assets/fonts/Bravura.otf`; musical glyphs only |

Godot's built-in UI font and transitive runtime libraries remain part of the
engine distribution; the prototype's Notices dialog displays the engine's own
license and third-party copyright inventory. No external MIDI/synth code or
SoundFont is bundled. Bravura is removable by replacing the single ScoreView
font resource. Browser portability and glyph rendering are tested in M0;
this font selection does not choose a general multilingual UI font for M1.

CI uses unmodified MIT-licensed actions only as development tools, never bundled
in app packages. Pins checked against upstream latest stable releases on 2026-10-22:

| Action | Version | Commit | Use |
| --- | --- | --- | --- |
| [checkout](https://github.com/actions/checkout/releases/tag/v7.0.1) | 7.0.1 | `3d3c42e5aac5ba805825da76410c181273ba90b1` | Verify and manual release source checkout; Node 24 |
| [setup-node](https://github.com/actions/setup-node/releases/tag/v7.1.0) | 7.1.0 | `949feb2413d6458794dcd2491c4babbbce0c15c1` | Select Node 24.22.3 for browser adapter tests; development tool only |
| [upload-artifact](https://github.com/actions/upload-artifact/releases/tag/v7.0.2) | 7.0.2 | `cf430e030ddbb5b0abf93d22962f4752f3646cd9` | Manual release artifact retention; Node 24 |
| [download-artifact](https://github.com/actions/download-artifact/releases/tag/v8.0.2) | 8.0.2 | `9000827ccba6bdab643e8b6fd33ac0654aef8333` | Manual release artifact retrieval; development tool only |
| [upload-pages-artifact](https://github.com/actions/upload-pages-artifact/releases/tag/v5.0.0) | 5.0.0 | `fc324d3547104276b827a68afc52ff2a11cc49c9` | GitHub Pages site deployment; development tool only |
| [configure-pages](https://github.com/actions/configure-pages/releases/tag/v6.0.0) | 6.0.0 | `45bfe0192ca1faeb007ade9deae92b16b8254a0d` | GitHub Pages site deployment; development tool only |
| [deploy-pages](https://github.com/actions/deploy-pages/releases/tag/v5.0.1) | 5.0.1 | `368f82528645a54fb793d4d04e342629a3f51346` | GitHub Pages site deployment; development tool only |

Upstream repositories retain action licenses and transitive dependency notices.
Dependabot proposes monthly grouped updates. Official unmodified Godot release
templates for web/Windows/Linux are covered by the engine license inventory;
`release/toolchain.json` records the complete template archive checksum. Every
package includes engine-generated notices and the font/content license files.
The optional butler/gh promotion tools run locally or in CI and are not bundled;
no itch.io SDK or network dependency is added to the application.

The Godot Linux download archive is pinned to SHA-256
`cadd3204e728a35d3f13adb7fd0d7902636b79f6b95c40c265eb73b6c35329e4`.
The extracted managed engine SHA-256 is
`8d106cbe6144c2dc7e881d61d2429c1a8a76e6b22ef48bd5e48dcf934953f71e`.
See the M0 evidence record for web template checksums and environment details.

The Web HTML shell at `src/platform/web_shell.html` is Godot's `godot.html`
from the pinned `web_release.zip` (SHA-256 recorded in M0 evidence), under MIT.
Modifications omit the optional uncached splash-image `src` and wait for initial
service-worker activation/control before starting the application, with a bounded
online-only fallback when registration is unavailable. This avoids failed offline
image requests and an initial service-worker takeover interrupting an imported session.
The shell allows browser zoom gestures and constrains the canvas to the
viewport width during rotation. The original Godot MIT notice is preserved
in `assets/fonts/Godot-template-LICENSE.txt`.

## Nunito UI lettering (2026-09-07)

Bundled unmodified variable `Nunito[wght].ttf` from
[googlefonts/nunito](https://github.com/googlefonts/nunito) commit
`8c6a9bb9732545b9ed53f29ec5e1ab0ff53c4e6f`, at `assets/fonts/Nunito.ttf`.
SHA-256: `bb55a5ca5c2042335b3991af27c4d0705d0ef41cac6164ac737fd8f2a1e85207`.
Copyright 2014 The Nunito Project Authors; SIL Open Font License 1.1, preserved
in `assets/fonts/Nunito-LICENSE.txt` and the in-app notices. Source path:
`fonts/variable/Nunito[wght].ttf`. No font edits or subsetting; 276,932 bytes. Trailing whitespace in the
license text is normalized; its wording is unchanged.

License review: OFL permits bundling with the app while retaining the font's
license and copyright; it does not license imported music. Godot loads it as a
font resource on existing targets, without native extensions or network calls.
Weights 650/800 distinguish controls from headings, with the engine font as
fallback. The Simple preference uses that existing engine font and removes the
Nunito dependency from UI styling. This is a bounded visual choice, not completion
of multilingual font coverage. Code-generated UI icon outlines are original
LibreTabs code, with no external icon dependency.

## Built-in melody review (2026-09-11)

The generated teaching melodies at `content/library/*.mid` are project-authored
arrangements of public-domain compositions. The readable note data lives in
`scripts/library_scores.py`. Exact source-edition dates, maintainers, licenses,
selection/transposition details and reference-only modern editions are recorded
in [the library provenance](../content/library/README.md#score-references-checked-2026-09-11).
No third-party MIDI, score graphics, LilyPond source, accompaniment or editorial
ornaments are bundled. Source editions keep their own license; CC0 applies only
to the project's authored music data and arrangement treatment.

## Added melody references (2026-10-05)

Eight further public-domain tunes use project-authored note recipes and practice
basses at `scripts/library_scores.py` and `content/library/*.mid`. Historical
source titles, dates, publishers/collections, exact reference links and the
used melody scope are listed in
[the library record](../content/library/README.md#added-repertoire-references-checked-2026-10-05).
Those sources are reference-only: no third-party MIDI, recording, engraving,
lyrics or modern arrangement asset is bundled or relicensed. CC0-1.0 applies to
the project's authored MIDI realization and practice bass; underlying
public-domain compositions are identified separately.

## Further melody references (2026-10-05)

Six further teaching realizations live in `scripts/library_scores.py` and
`content/library/{hot_cross_buns,simple_gifts,sakura_sakura,pop_goes_the_weasel,home_on_the_range,oh_susanna}.mid`.
Their historical sources, specific reference editions and adaptations are
recorded in [the library provenance](../content/library/README.md#further-repertoire-references-checked-2026-10-05).
Tom Potter's 2006 Sakura transcription explicitly dedicates that transcription
to the public domain; it is used to check the melody, without copying the piano
arrangement. Other modern pages and ABC transcriptions are reference-only and
retain their own rights. No reference file, source code, scan, illustration,
lyrics or recording is redistributed. The project's generated realizations
and original basses are CC0-1.0; historical compositions are identified
separately.

## Whole-library corrections (2026-10-05)

Reference versions and used melody scope for Greensleeves (Fontaine,
Mutopia-2013/03/23-109, Public Domain), Aura Lea (Poulton, Church 1861,
Levy 024.002, plate 231-4, pp. 3–4, public-domain composition) and Canon in D
(Pachelbel's public-domain ground bass, modern mfiles score reference only)
are recorded in [the whole-library review](../content/library/README.md#whole-library-review-2026-10-05).
Used paths are `scripts/library_scores.py` and the corresponding
`content/library/{greensleeves,aura_lee,canon_in_d}.mid`. The project authors
only the MIDI realization and practice arrangement; third-party source code,
lyrics, scans, performances, ornamentation and accompaniment are not bundled
or dedicated under the project license. Silent Night's uniform octave lowering
uses its previously recorded melody reference. No new dependency is introduced.

## Score follow-up (2026-11-01)

The subsequent [score comparison](../content/library/README.md#melody-and-accompaniment-follow-up--2026-11-01)
uses the previously declared mfiles Canon cello part, Mutopia-2017/01/19-75
(Allen Garvin, Public Domain), and North Atlantic Tune List's 2018 Auld Lang
Syne melody reference. Used paths are `scripts/library_scores.py` and
`content/library/{canon_in_d,minuet_in_g,auld_lang_syne}.mid`. Changes restore
the public-domain Canon ground's low D, select A/E for one bar of the original
practice bass, and retain the familiar melody's full closing note. These are
independently encoded note facts and project-authored MIDI realizations; no
engraving, LilyPond/ABC source, modern accompaniment, recording or reference
download is redistributed. Reference pages retain their own rights.

## Classroom-form follow-up (2026-11-01)

Old MacDonald's added phrase in `scripts/library_scores.py` and
`content/library/old_macdonald.mid` repeats prior project-authored melody data
with the traditional low-G lead-in and new practice bass. British Council's
D150 teacher notes v4, p. 4, and Paul Hardy's Songs Tunebook (1 June 2026,
edits to 6 August 2026, X:15902, CC BY-NC-SA 4.0) are reference-only
corroboration of form and melody facts. No Hardy source code, harmonization,
engraving, audio or MIDI is redistributed or used as a runtime dependency.

The [classroom review](../content/library/README.md#classroom-form-review--2026-11-01)
also consults the Benteen/Mayo 1850 Camptown print (Levy 071.014, scan mirrored
by Wikisource) and C. Holt Jr.'s 1848 Oh! Susanna print (Internet Archive
`OhSusannaOriginal1848SheetMusic`). These nineteenth-century prints are
public-domain reference works; their images, lyrics, choir/piano parts and
downloaded PDFs are not bundled. The uploader title is not an assertion that
the Holt print is the first edition. Used project paths are the original
arrangement prose and links in `i18n/en.po` and `content/library/song_history.json`;
the Foster MIDI realizations are unchanged. Project-authored prose and the
revised Old MacDonald realization remain CC0-1.0; references retain their rights.

## Historical editions and variants (2026-11-01)

The added paths `content/library/{row_your_boat_compound,skye_boat_song,long_long_ago}.mid`
and their recipes in `scripts/library_scores.py` encode public-domain melodies
from McCaskey/Harper (1881, p. 69), Smith/Kegan Paul, Trench & Co. (1888,
pp. 90–91) and Bayly/Firth & Hall (plate 2, catalogued 1845). Exact source URLs,
edition/author credits, rights records and used note scope appear in
[the library provenance](../content/library/README.md#further-research-and-variants-checked-2026-11-01).
Only the project’s new MIDI realization and original practice bass are CC0-1.0;
that dedication does not claim the historical compositions or referenced pages.
The existing straight Row MIDI’s title metadata identifies its simplification;
its pitches and timing are unchanged.

Original historical prose and reference annotations in `i18n/en.po` and
`content/library/song_history.json` are CC0-1.0. Museum/library descriptions,
score images, lyrics and cited recordings retain their own rights and are not
bundled. No modern edition source code, harmonization, audio asset or new
dependency is included. Research downloads were disposable review scratch.

## Historical melody additions — 2026-11-02

Reference-only historical music; no source assets, code, lyrics, audio or
third-party MIDI are redistributed. The underlying historical compositions are
public domain, not relicensed by the project. Independently encoded teaching
realizations, newly authored practice basses and explanatory prose are CC0-1.0.
Modern archive interfaces, metadata, articles and scans keep their own rights.

| Work / exact version | Source and rights | Used paths and modifications |
| --- | --- | --- |
| Harry Dacre, *Daisy Bell*, T. B. Harms & Co., New York, copyright 1892; printed pp. 3–5, PDF pp. 2–4. [Levy 140.090](https://levysheetmusic.mse.jhu.edu/collection/140/090) | Nineteenth-century published composition, public domain. Reference PDF SHA-256 `78ea8fc28cd4a5cdfde02ebaf53125e69ad15bd7806fb4b02477597b3718098b`. | `scripts/library_scores.py` and `content/library/daisy_bell.mid` realize the upper vocal line for one verse and one chorus, G→C (-7 semitones), with phrase-ending rests and ties. The chorus plays the principal notes of a small triplet decoration. The practice bass uses selected harmony changes from the print. |
| *Name unknown* (now Londonderry Air), George Petrie, *The Ancient Music of Ireland*, vol. I, Dublin: University Press/M. H. Gill, 1855, p. 57; [Boston Public Library scan](https://archive.org/details/petriecollection01petr/page/57/mode/1up) | Nineteenth-century traditional melody, public domain. Visually checked dated title and full score; same-page [Wikimedia crop](https://commons.wikimedia.org/wiki/File:Londonderry_Air,_first_print_1855,_sheet_music_edited_by_George_Petrie.jpg) consulted for legibility only. No modern edition or harmonization used. | `scripts/library_scores.py` recipe and `content/library/londonderry_air.mid`: upper melody E-flat→C (-3 semitones), source chromatic note/range/rests retained, final tie one attack. Added leading/closing padding, new bass, steady tempo and bass release gaps. Lower voices, piano and expressive marks omitted. No later *Danny Boy* setting or lyrics. |

Historical source links and original summaries are in
`content/library/song_history.json` and `i18n/en.po`; institutional sources,
claim boundaries and edition caveats are detailed in
[the library notes](../content/library/README.md#score-based-additions--2026-11-02).
No archive page's present availability is treated as a license to bundle its
modern material.

The Jingle Bells recipe and MIDI use Pierpont's public-domain melody. The
public-domain [Kinder wollen singen engraving](https://www.kinder-wollen-singen.de/song/sources/jingle-bells-jinglebells.ly)
dated 29 November 2010 supplied the familiar verse and refrain for comparison.
The LibreTabs realization moves G to C, doubles the note values for 4/4 and adds
a practice bass. Camptown Races follows the vocal line and the chorus marked
“Air” in the 1850 Benteen/Mayo [Levy print 071.014](https://levysheetmusic.mse.jhu.edu/collection/071/014),
music pp. 3–4, lowered from D to C. The independently encoded recipes in
`scripts/library_scores.py` generate `content/library/jingle_bells.mid` and
`content/library/camptown_races.mid`. No source files, lyrics or historical
accompaniment are distributed.

The contrasting eight bars in `content/library/pop_goes_the_weasel.mid`
use the melody from William Bradbury Ryan’s *Ryan’s Mammoth Collection*
(Boston, Elias Howe, 1883), printed p. 264, lowered from G to C, once through
with an original bass. The second half of the verse in
`content/library/oh_susanna.mid` follows the phrase order of the
[Holt 1848 print, Levy 068.045](https://levysheetmusic.mse.jhu.edu/collection/068/045),
retaining the project's four-beat classroom rhythm. Both historical melodies
are public domain. Only the new realizations and their readable note recipes
are bundled.

In `content/library/london_bridge.mid` the second eight bars are the upper
melody from Newell's 1884 printing of *Games and Songs of American Children*,
p. 209, transposed G to C. In `content/library/canon_in_d.mid` the first
violin's opening and complete first variation follow the [Berlin manuscript
copy, Mus.ms. 16481/8](https://resolver.staatsbibliothek-berlin.de/SBB0000A73000000000),
down one octave with an added closing D. The restored middle of the Für Elise
opening in `content/library/fur_elise.mid` follows the public-domain 1888
edition and its Mutopia transcription 2015/08/18-931. The study combines notes
from both piano hands into one guitar line in bars 13–15, sounds an octave lower,
and omits the repeat signs and later episodes. Each MIDI is generated from the
project’s readable recipe.

The Aura Lee refrain in `content/library/aura_lee.mid` uses the solo melody on
p. 3 of the previously recorded 1861 Church print, including the descent from
scale degree 1 to 7 in the penultimate bar. The print's p. 4 choral setting is
a separate version of that passage.

The practice bass in `content/library/brahms_lullaby.mid` takes its repeated
tonic downbeat from the piano part of Brahms's *Wiegenlied* (Op. 49 No. 4),
checked against the public-domain [Mutopia
2007/11/04-1037 edition](https://www.mutopiaproject.org/cgibin/piece-info.cgi?id=1037).
The bass is written as a single line in C in `scripts/library_scores.py`.
