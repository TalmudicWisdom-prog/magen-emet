# Magen Emet · מגן אמת

**Jewish Scriptural Defense & Historical Research**

[Open Magen Emet on GitHub Pages](https://talmudicwisdom-prog.github.io/magen-emet/)

Magen Emet is a free, offline-first research library and debate app built with Flutter for Android, iOS, and the web. The Phase 2 catalog has 15 modules and 310 native studies, profiles and council dossiers. These records are under editorial review. See the [content inventory](docs/CONTENT_INVENTORY.md) for counts, methods, limitations and attribution.

Open **Home → New Testament Contradictions → Genealogical contradictions**. The first comparison shows Jacob in Matthew 1:16 and Heli in Luke 3:23. Scroll through four differences and the two complete lists. Choose a text edition where available, open a chapter in place or expand the alternative readings. **Study & notes** opens the full record.

Search for `Who was Joseph's father?`, `Isa 7:14`, `עלמה`, `παρθενος`, `Chrestians` or `Council of Nicea`. The Debate tab has local responses, supporting evidence and copy controls. A five-step first-run tutorial is optional and can be replayed in Settings.

## Read the six PDFs

**Search → Sources** lists all six original PDFs. Open a record to read it, resume from the last page, search the contents, or bookmark and annotate the record. Use the page counter to jump to another page. Choose **Download Original PDF** for the source file. Individual studies also link directly to the source page. The text view supports selection and larger system text. Check the page layout or original PDF before quoting.

| Resource | Primary location | Pages |
| --- | --- | --- |
| Contradictions in the NT | New Testament Contradictions | 21 |
| Hebrew Misreadings & Translation Disputes | Translation and Linguistic Analysis · Biblical Hebrew | 12 |
| Prophecies Misquoted in the NT | Tanakh vs. New Testament · Messianic Prophecies under Christian claims | 13 |
| The 21 Ecumenical Councils | Church Councils and Doctrinal Development | 38 |
| Early Christian Councils Illustrated | Church Councils and Doctrinal Development | 6 |
| Mythicism Complete | Christian Origins · Mythicism | 108 |

The Academic Research Library groups the five guides under **Study guides** and the website capture under **Research websites**. The documents represent their compilers’ positions. The timeline uses 21 councils in the Roman Catholic enumeration and 13 other entries with page citations. The PDF collection adds about 55 MiB to offline storage. Allow the first cache installation to finish on a reliable connection.

## Run

Use Flutter stable 3.50.2 with Dart 3.14.2, the versions used for this workspace. The first developer build downloads locked dependencies and platform toolchain artifacts. Native app use after installation is offline.

```sh
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run -d <device-id>
```

- **Android** uses Flutter’s SDK 36 project configuration, JDK 17-compatible bytecode, and a minimum API of 24. Install the Android toolchain reported by `flutter doctor -v` and attach an emulator or device. Build a development APK with `flutter build apk --debug`.
- **iOS** uses the generated Xcode workspace and a deployment target of iOS 15. On macOS, install the Flutter-supported Xcode toolchain, select a simulator, and run the commands above. Build for the simulator with `flutter build ios --simulator`. Physical devices need a signing team.
- **Browser development** uses `flutter run -d chrome`. For the offline-capable release, use the build script below with Python 3 available. The service worker requires localhost or HTTPS. Wait for the first complete cache installation before disconnecting.

```sh
./tool/build_web.sh
python3 -m http.server 3000 --directory build/web
```

Open `http://localhost:3000` on the machine serving the build. The worker caches the compiled application, fonts, rendering engine, and SQLite WebAssembly locally.

## GitHub Pages

GitHub Pages can serve **main → /(root)** directly. The root `index.html` launches the web build in `site/`. The offline worker and SQLite runtime are next to the entry page. The empty `.nojekyll` file enables static publishing. To refresh this snapshot from the Flutter source, run the following from the project root.

```sh
./tool/build_web.sh --base-href /magen-emet/
python3 tool/cache_web.py build/web --pages
```

Review and commit the generated `site/`, `index.html`, `offline.js`, `sqlite3.wasm` and `.nojekyll` on `main`. Remove any obsolete generated files from `site/`. Test at the `/magen-emet/` path with an online launch and offline reload. GitHub serves committed files without running Flutter.

When updating a previously opened site, load the app online and allow the replacement cache to install. Close all app tabs and reopen the same URL. Never clear site storage to upgrade. The separate `gh-pages` branch also contains a standalone build. If Pages is configured for **gh-pages → /(root)**, publish the contents of `build/web/` directly at that branch's root, keeping `.nojekyll`. Check the active branch under **Settings → Pages** before releasing.

## Project layout

```text
android/         Android application runner
ios/             iOS and iPadOS application runner
web/             Browser host, bootstrap, icons, and pinned SQLite runtime
lib/
  main.dart      Startup, bundled notices, database-open recovery
  app/           App shell, tab navigation, shared labels and library scope
  core/
    data/        Models, schema migrations, repository, validation, search
    design/      Material 3 theme, tokens, shared components and dialogs
    platform/    Native and browser SQLite adapters
  features/      Library, research entries, search, debate, personal research,
                 scripture reader, settings and attribution
assets/
  art/           Original illustrative folio
  content/       Module catalog, research package, PDF manifest and search text
  papers/        Six original PDFs with edition-specific rights
  pages/         Local page images for zoom and offline reading
  fonts/         Local interface and original-language typefaces
  licenses/      Notices for bundled third-party assets
docs/            Requirements, architecture, editorial standards and roadmap
test/            Database, import, persistence and navigation tests
tool/            Offline web release build and cache manifest generation
```

## Data and ownership

The app stores research and personal data in one device-local SQLite database. Settings → Import and export accepts and saves JSON research bundles. Personal notes, reading history, collections, bookmarks, and settings stay out of editorial exports. Clearing browser site data or uninstalling the native app can erase personal work. There is no personal backup or synchronization service.

No signup, ads, paid features, analytics, or tracking are present. Complete scripture editions remain outside this release. The source registry distinguishes owner-confirmed PDF redistribution from editorial verification.

## Contributor documents

- [Phase 2 navigation, migration and test results](docs/UX_TESTING.md)
- [Native content and editorial gaps](docs/CONTENT_INVENTORY.md)
- [Phase 1 delivery report and verification](docs/PHASE_1_REPORT.md)
- [Product requirements](docs/PRODUCT_REQUIREMENTS.md)
- [Architecture and dependency choices](docs/ARCHITECTURE.md)
- [Database schema and migrations](docs/DATABASE_SCHEMA.md)
- [Design system and accessibility](docs/DESIGN_SYSTEM.md)
- [Content guidelines](docs/CONTENT_GUIDELINES.md)
- [JSON import and export](docs/CONTENT_IMPORT.md)
- [Licensing and attribution](docs/LICENSING.md)
- [Roadmap and platform verification](docs/ROADMAP.md)
- [Contributor instructions](AGENTS.md) and [changelog](CHANGELOG.md)
