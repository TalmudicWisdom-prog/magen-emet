# Development roadmap

## Phase 1 · application foundation

The current release provides the five-tab shell, fifteen module landings, SQLite catalog, local research exchange, structured references, debate responses, personal research tools, source registry and display settings. The bundled dataset is an editorial demonstration. Categories without studies explain how content will appear. The council timeline and scripture reader can display linked imports and begin empty.

### Verification and limitations

- The Linux development environment supports Flutter tests and a release build served in Chromium. The browser runner is a way to exercise the app on this computer.
- Android and iOS platform projects are included. This workspace lacks the Android SDK and an Apple build host. Native packaging and physical device interaction still require platform validation. The provisional package IDs and signing configuration are for development.
- Browser SQLite uses an experimental WebAssembly/IndexedDB adapter. It needs browser local storage. Use a single tab. Browsers with Web Locks queue another tab until the first closes. Offline reopening needs a completed cache install and retained site data. A hosted preview also depends on a running Cloud environment for the initial download.
- Searching uses normalized word prefixes and an initial set of biblical abbreviations. The English interface has a localization delegate and locally bundled fonts. The complete translation workflow, comprehensive accessibility audit and large-corpus performance profiling are pending.
- Imports use full versioned package snapshots. There is no personal backup, archival/deletion protocol, or visual content editor. Personal records stay in the installation.
- Content licensing, corpus selection, verified author dates, academic evaluation and complete scripture acquisition remain editorial work. The manuscript image viewer and interactive historical graph have data hooks only.

## Recommended Phase 2 · validate a small research collection

1. Test a clean install, offline restart, navigation, file exchange, device text scaling and screen-reader use on Android and iOS phones and tablets. Include a foldable layout and an upgrade containing bookmarks and notes.
2. Confirm source rights, proposed project licenses, and a repeatable editorial review workflow. Choose a small, explicitly cleared set of passages, sources and competing interpretations.
3. Exercise that collection end to end, from initial import through review, cross-references, debate responses, search, export and a corrected second version. Verify citations and preservation of personal annotations.
4. Use the findings to prioritize passage navigation, scripture aliases, improved search ranking and contributor tools. Measure import and indexing time before expanding the corpus.

Keep online services optional to the core architecture. Preserve free access, local ownership and the prohibition on tracking, accounts as a prerequisite, and monetization.
