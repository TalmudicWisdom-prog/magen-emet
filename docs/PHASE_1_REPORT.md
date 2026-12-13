# Magen Emet · Phase 1 delivery report

**Version 0.1.0+1 · verified December 13, 2026**

The Flutter foundation builds and runs in Chromium. Android and iOS project runners are present. Their native builds and device behavior are pending platform testing.

This report describes the original foundation. The [subsequent PDF release](../CHANGELOG.md) adds six documents and a linked timeline.

## 1. Delivered features

Home includes a searchable, filterable directory of all fifteen requested modules, category navigation, list and grid views, and shortcuts to the scripture reader, debate tools and saved research. Each bottom tab has its own navigation history. The selected tab persists across launches.

Research entries display available fields, editorial status, evidence classification, attribution, linked references and related research. The two messianic collections use distinct category IDs. Competing positions and evidence roles are represented independently. The catalog contains four demonstration studies, 13 early Christian writer profiles, 11 external witness profiles, six proposed scripture editions and a registry of 13 sources. The profiles are placeholders with provisional ordering for the writers.

The Debate tab offers local claim search, quick and academic responses, text sizing, bookmarking, response copying and citation copying. Full entries hold additional interpretations, counterarguments and critical responses. Saved includes bookmarks, favorites, notes, collections, recent entries and reading history. Settings includes appearance, reader preferences, storage, JSON exchange, source notices, privacy and application version.

The app has no accounts, ads, payment features, analytics, or tracking. Local SQLite stores personal work. The browser release bundles the Flutter renderer, fonts and SQLite runtime. Complete scripture texts and third-party research collections are deferred.

## 2. Project layout

| Path | Contents |
| --- | --- |
| [lib/app](../lib/app) | Shell, navigation state, shared labels and repository access |
| [lib/core](../lib/core) | Database, validation, migrations, search, platform adapters and design system |
| [lib/features](../lib/features) | Library, research entries, search, scripture, debate, personal research and settings |
| [assets](../assets) | Content packages, original folio illustration, bundled fonts and notices |
| [android](../android), [ios](../ios), [web](../web) | Platform projects and browser startup assets |
| [test](../test), [tool](../tool), [docs](.) | Regression tests, web packaging and contributor documentation |

## 3. Technology and dependencies

Verified with Flutter 3.50.2 and Dart 3.14.2. Material 3 uses the official material_ui package. SQLite3 supplies the common database API, path_provider resolves native storage, unorm_dart normalizes index copies, and file_picker handles local JSON selection and export. Flutter localization delegates prepare the shell for translation. Flutter Test and Flutter Lints cover automated checks. See [architecture and locked versions](ARCHITECTURE.md).

## 4. Database

The shared schema uses SQLite foreign keys, many-to-many relationships and type-specific JSON fields. Schema migrations use SQLite user_version, currently 2. Content packages have separate stable IDs and integer versions. Invalid imports roll back together. Identical packages can be retried. Entry updates retain personal relationships. The optional FTS5 index has a normalized SQL prefix fallback. Native storage uses the app support directory. Browser SQLite uses IndexedDB. See [schema](DATABASE_SCHEMA.md) and [import examples](CONTENT_IMPORT.md).

## 5. Build and launch

From the source project with Flutter on the path, run the following commands.

```sh
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run -d <device-id>
```

Use `flutter build apk --debug` for Android or `flutter build ios --simulator` on a Mac with the iOS toolchain. For a release browser build on a machine with Python 3 and a POSIX shell, run `./tool/build_web.sh` and then `python3 -m http.server 3000 --bind 127.0.0.1 --directory build/web`. Open `http://127.0.0.1:3000/`. For the prebuilt download, extract it and follow START-HERE.txt. The local browser package runs independently of the Cloud preview.

## 6. Verification

| Check | Result |
| --- | --- |
| Flutter static analysis | Passed with zero issues |
| Flutter automated tests | 11 passed, comprising four widget tests and seven database and content tests |
| Navigation | All 15 module landings opened and returned. Switching tabs preserved the entry and search |
| Local storage | An actual SQLite file retained bookmarks, notes, favorites, collections, history and settings after reopening |
| Import and migration | Passed duplicate, stale update, rollback, linked passage, documented example, JSON round trip and schema upgrade checks |
| Search | FTS5 and fallback tested with scripture references and unpointed Hebrew and unaccented Greek queries |
| Display | Phone-width layout, dark theme and enlarged type passed widget checks. Hebrew with niqqud, Greek with accents and right-to-left layout were visually checked in Chromium |
| Release web application | Built and loaded. The preview server returned HTTP 200 for the app, database runtime, offline worker and starter content |
| Downloaded web package | Extracted and launched from a separate local server. Chromium recovered a bookmark and the exact note text after an offline reload. Two-tab handoff and offline Hebrew and Greek search passed. No external requests or page errors were observed during the saved-note workflow |

The browser checks used a fresh headless Chromium profile. The live preview serves the same checked application files. Owner authentication and device-specific browser settings are outside the local test.

## 7. Limits

The available Linux environment lacks the Android SDK and Xcode. Mobile packaging, signing, TalkBack, VoiceOver and physical foldable-device checks remain pending. The browser build uses an experimental SQLite web adapter with asynchronous IndexedDB writes and one active tab. Offline reopening needs retained browser storage and an installed cache. Browser data and native data are installation-specific. Catalog exports omit personal data.

Corpus licensing, complete scripture imports, verified research population, a content editor, manuscript image viewing and interactive relationship graphs are future work. MIT for original code and CC0 for eligible original research await owner confirmation. Third-party terms remain individual. See [licensing](LICENSING.md).

## 8. Recommended next phase

Validate the native runners on Android and iOS, then take a small rights-cleared pilot collection through citation review, search, debate usage, update and export. Test that personal annotations survive the revised content package. See the [roadmap](ROADMAP.md).
