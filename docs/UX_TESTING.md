# Phase 2 usability and release checks

Tested December 12, 2026. The baseline was the published build from commit `8d9cfe0`, starter package 2. The candidate is Flutter 0.2.0 (2), starter package 3 and SQLite schema 3.

## What changed

The previous module showed a PDF card and an exercise before a user could compare actual verses. The new route displays quotations, source labels, highlighted names and a short explanation. The user can open a full chapter in a bottom sheet, expand alternative readings, copy citations, bookmark or study the record. Source documents stay accessible at the bottom of the evidence and under the Sources search filter.

The tutorial runs on the real interface. The browser accessibility tree now exposes the instructions, progress and controls alongside nested navigation. Tour searches use their own route stack. Saving the example is optional. An early test caught an immediate reload that could reopen the tour. The release awaits the browser database flush on startup and tour dismissal. Completion and skipping survived offline reload in the final checks.

## Navigation observations

Counts start at Home unless specified. A tap is a discrete navigation or action selection. Scrolling, typing, focusing the search field and browser download dialogs are excluded. Both fresh and upgraded sessions used the same post-onboarding flow.

| Task | Baseline | Phase 2 observation |
| --- | --- | --- |
| Read Joseph’s father through the category | 4 taps through module, category, PDF and Read PDF | 2 taps through module and category. Both verses and the explanation appear together. |
| Read the first pair without filtering | 3 taps through module, PDF and Read PDF | 1 tap on New Testament Contradictions |
| Inspect a complete chapter from this pair | Unavailable | 1 additional tap, close to return in place |
| Compare the full genealogies | No native alignment | Same 2-tap category route, scroll after the four comparisons |
| Search for Joseph’s father or Isaiah 7:14 | Isaiah result was a demonstration | 1 tap to Search for an evidence preview and 1 more for the full record. Home search also provides previews. |
| Open a Hebrew entry, writer or council by name | Directory or document result | 2 taps through Search and the result |
| Copy a quick response | Existing topic coverage limited | 2 taps through Debate and Copy response after entering the claim |
| Bookmark a visible debate answer | Existing topic coverage limited | 1 action. Saved opens the bookmark list in 1 more tap. |
| Reopen a recent study from another tab | Local history available | 3 taps through Saved, Recently viewed entries and the record |
| Read or download an original | 3 taps through Search, PDF record and Read PDF for reading | 4 taps through Search, Sources, document and Read PDF or Download Original PDF. The extra filter keeps sources behind native evidence. |
| Skip onboarding | Unavailable | 1 tap. Replay in Settings. |

The four-tap baseline and two-tap category route were exercised in the browser. The unfiltered baseline is a count of the controls observed on the old module. The complete-list count follows the category layout. None of the historical estimates are human timing studies.

## Interactive walkthrough

The five steps introduce the app, open New Testament Contradictions, present a sample global search, demonstrate Debate and end in Saved. The browser walkthrough selected Genealogical contradictions, opened and closed Matthew 1, changed the search to a natural question, copied references, bookmarked Joseph’s comparison, found the bookmark and finished. The new profile completed the flow. The upgraded profile skipped it. The widget suite also replayed and skipped the tutorial from Settings.

The release walkthrough took **50.4 seconds** from the first ready prompt to dismissal. This is a scripted Chromium timing with 105 words of reading allowance at 165 words per minute, approximately 38 seconds, plus control activation, UI waits and rendering. It is an estimate for the design target. Real reader timing, comprehension and assistive-technology timing need observation. There is no enforced countdown.

## Release protocol and results

1. Run `flutter analyze` and `flutter test`. Static analysis reported no issues. All 19 tests passed. Coverage includes all 15 modules, category retention after opening notes, dark theme, large text, tour replay, import rejection and rollback, exports, schema versions, edition links, FTS5 and fallback ranking.
2. Run `python3 tool/check_research.py`. The six hashes matched. All 209 pairs, their left/right reference positions, quoted English text and source pages matched. The 51 Hebrew labels and transliterations matched the source text. This is a transcription test. See [editorial limitations](CONTENT_INVENTORY.md).
3. Generate the release using the [Pages commands](../README.md). The root and standalone builds each had 252 precached files. Recomputed the worker hashes and checked the staged package against the source. The main-branch cache contains 95,668,687 bytes, excluding browser database and runtime overhead.
4. Serve the staged root under `/magen-emet/` in a new Chromium profile. Allow the worker to control the page. Disable networking, complete the tutorial, reload and use the app. Inspect a 1024 × 900 tablet-sized viewport and a 390 × 844 phone viewport. The comparison displayed side by side and stacked, respectively. A 375 × 812 Flutter test also passed in dark mode at 150% text.
5. In another profile serve the unmodified baseline on the same origin and path. Read the NT PDF to page 2, bookmark Isaiah, save a test note and return Home. Replace the served files, request service worker update, wait for the waiting worker, close the old tab and reopen after activation. Version 0.2.0 loaded with the original bookmark and note. Skip the tour and reload offline. The PDF action resumed on page 2. The SQLite fixture test independently retained all previous IDs, a note, bookmark, favorite, collection membership, history, PDF position, scale, theme and tab. Foreign-key checks passed.
6. In both profiles search for Joseph’s father, Isaiah 7:14, Almah, pointed Hebrew, Justin Martyr, Council of Nicea and Death of Judas. Open the language record, writer and council. Inspect the Hebrew headword, Greek genealogy text and chapter view. Copy a debate response, read back the browser clipboard, bookmark the comparison, reopen recent reading and download the NT PDF. Verify the downloaded file hash, zoom, text view, all six cached original hashes and 198 page images. Both runs passed without uncaught browser errors.

## Remaining checks

- Browser tests used Linux headless Chromium with semantics enabled. Responsive emulation is not an Android or iOS device test. The Android SDK, Xcode, Apple simulators and signing were unavailable. Verify native downloads through the platform file picker, share sheets including iPad positioning, OS offline restart and migration, and TalkBack and VoiceOver on real devices. Safari and Firefox remain untested.
- A service worker update can wait while an old tab is open. Load online, let the download complete, close all app tabs and reopen. Retain site data. Browser eviction, private sessions or clearing storage can erase personal research. There is no personal backup in the editorial export.
- Screen-reader semantics and narrow layouts were exercised. Formal accessibility review, a physical foldable, observed debate speed and a first-time user study remain open.
