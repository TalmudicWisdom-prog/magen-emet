# Development roadmap

## Phase 2 · local research and debate

The current release provides the five-tab shell, fifteen module landings, SQLite catalog, local research exchange, structured references, debate responses, personal research tools, source registry and display settings. The catalog includes six owner-supplied PDFs with an offline reader and a source-linked council timeline. Native studies now lead each collection. Selected chapters support the reference comparisons. The [inventory](CONTENT_INVENTORY.md) distinguishes editorial coverage from the original source collection.

### Verification and limitations

- The Linux development environment supports Flutter tests and a release build served in Chromium. The browser runner is a way to exercise the app on this computer.
- Android and iOS platform projects are included. This workspace lacks the Android SDK and an Apple build host. Native packaging and physical device interaction still require platform validation. The provisional package IDs and signing configuration are for development.
- Browser SQLite uses an experimental WebAssembly/IndexedDB adapter. It needs browser local storage. Use a single tab. Browsers with Web Locks queue another tab until the first closes. Offline reopening needs a completed cache install and retained site data. A hosted preview also depends on a running Cloud environment for the initial download.
- Searching uses normalized word prefixes and an initial set of biblical abbreviations. The English interface has a localization delegate and locally bundled fonts. The complete translation workflow, comprehensive accessibility audit and large-corpus performance profiling are pending.
- Imports use full versioned package snapshots. There is no personal backup, archival/deletion protocol, or visual content editor. Personal records stay in the installation.
- Content licensing, corpus selection, verified author dates, academic evaluation and complete scripture acquisition remain editorial work. The manuscript image viewer and interactive historical graph have data hooks only.

## Next phase · verification and mobile validation

1. Review the native comparisons with a Hebrew and Greek reader. Check edition labels, variants, page alignment, historical locators and classifications independently. Prioritize the high-use genealogy, Isaiah, Tacitus and Nicaea records.
2. Verify builds, downloads, sharing, assistive technology and offline upgrades on Android and iOS. Observe new users completing the tour and measure retrieval speed during a timed discussion.
3. Add a user-controlled local personal backup and restore workflow before wider mobile distribution. Preserve the separation between private annotations and editorial exports.
4. Expand licensed text coverage with edition-aware versification and review workflows. Resolve pending project license decisions and third-party rights before adding more material.
