# Architecture

A Flutter application serves phone and tablet layouts from shared Dart features. The Android and iOS runners are native projects. A browser runner exercises the same shell and repository with a different database adapter. Desktop native runners can reuse the native SQLite adapter after platform packaging is configured.

## Runtime

1. `main.dart` initializes Flutter and opens platform storage. Native builds use the application support directory. The browser loads a pinned, same-origin SQLite WebAssembly binary and mounts an IndexedDB-backed virtual file system.
2. `Library.load` applies ordered schema migrations and loads the module catalog. On first use it atomically imports the bundled starter package. Later launches install a newer bundled package only when its version exceeds the installed version.
3. `LibraryScope` exposes one repository to all features. Repository writes notify Flutter after the database operation. Widgets read optional fields and follow stable relationships.
4. Each bottom destination has a nested Navigator in an IndexedStack. Tab changes retain filters, scroll position and the inner route stack during the session. The selected tab and user preferences also survive process restart. Tapping the current destination returns to its root. Arbitrary deep links and cold restoration of inner routes are future work.
5. The module catalog and a reusable landing screen supply the shared browse interaction. Scripture, Debate and Personal Research hand off to their purpose-built tools. Directory profiles and studies share EvidenceCard across the lazy category feed, entry detail and Debate. Module filters change in place. The five tutorial steps use a temporary navigator with real feature widgets and local sample queries. Returning to the regular tab stack preserves user searches. A choice to save the example writes an ordinary bookmark.

## Dependencies selected

| Dependency | Locked version | Purpose |
| --- | --- | --- |
| Flutter / Dart | 3.50.2 / 3.14.2 in verification | Cross-platform UI, application runtime, testing |
| material_ui | 1.13.0 | Official Material Design 3 components for this Flutter release |
| flutter_localizations | Flutter SDK | Platform and component localization support |
| sqlite3 | 3.9.3 | SQLite, prepared parameters, FTS5, native build hooks, and browser VFS |
| path_provider | 2.1.6 | OS application-support directory for the native database |
| unorm_dart | 0.3.4 | Unicode decomposition before indexing and searching |
| file_picker | 13.6.1 | User-selected local JSON files and export destinations |
| share_plus | 13.3.1 | User-initiated system sharing of response and reference text with clipboard fallback |
| flutter_test / flutter_lints | SDK / 6.0.0 | Widget and database tests, maintained lint defaults |

The lockfile pins transitive packages. Flutter’s own Material library ships as a separate maintained package in the selected SDK. Python 3 generates the offline browser cache at build time. Runtime code has no dependency on Python or a hosted service.

## Search

The importer denormalizes each entry’s title, summary, module, category, tags, editorial fields and directly referenced entity titles/fields into `search_documents`. FTS5 uses token-prefix matching and relevance ranking. When the module is unavailable, bound SQL comparisons match normalized word prefixes. Standalone entities and categories are also discoverable through Global Search.

Normalization uses Unicode NFD, strips combining marks from index copies, lowers case and tokenizes punctuation. Display and export preserve the supplied Unicode strings. The abbreviation map covers common forms including Mt, Matt, Mk, Lk, Jn, Isa and Ps. The same search runs for Home, Search and Debate. Common question words and possessives are removed. Remaining tokens must all match, with exact numeric tokens. Exact headlines, phrases, tags and passage locators improve rank. The filtered result uses native records before document matches. Standalone entity text is normalized once per catalog import. PDF phrase matching uses a separate in-memory index. Debate uses stored responses or the editorial summary. Full biblical alias coverage, morphological search, structured advanced filters and large-corpus benchmarking are deferred.

## Browser operation

The release build self-hosts its fonts, engine and SQLite binary. Its generated service worker precaches build assets and scopes caches to the app URL. Personal data lives in the browser database separately from cached application files. The browser lock serializes open tabs on browsers with the Web Locks API. Use one tab on browsers without that API. The browser waits for IndexedDB writes after startup migrations and when dismissing the tour. Ordinary writes flush asynchronously. An abrupt process kill can lose the most recent writes. Clearing site data removes the browser library.

## Boundaries for later features

A manuscript record can identify provenance, shelfmark, image asset and annotation reference. The eventual viewer can resolve approved assets and store coordinates separately. Directed, labeled links between individuals, writings and events form the input to a future graph. The reader resolves passage-to-edition links and renders supplied text. No manuscript images, complete Bible, remote database editor, account service, or automated content delivery ships here.

## PDF reading

Each supplied PDF has a normal research record and a publication entity. Bundled document metadata links records to modules, categories, profiles and individual council pages. The app keeps the original PDF, a WebP reading copy of each page and text extracted from that page. Page numbers are one-based PDF positions. Global and document search normalize phrases in the extracted text and section titles locally, independently of SQLite FTS. Image-only text, unusual fonts, diacritics and column order can affect extraction.

The Flutter reader uses InteractiveViewer and loads one page at a time. The last page is a local setting keyed by document ID. Bookmarks and notes belong to the document record. Web uses package:web 1.1.2 for a same-origin download anchor and a separate open-in-browser link. Native uses file_picker to save a copy for another viewer. The offline worker caches PDFs, renderings and index data and resolves PDF navigations before the application entry page. Only links from the bundled manifest can open asset paths.
