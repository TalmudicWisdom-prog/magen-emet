# Rights and attribution

## Project decisions awaiting approval

| Material | Proposed treatment | Outstanding decision |
| --- | --- | --- |
| Original application source | MIT | Confirm the rights holder, copyright notice and adoption |
| Original research, editorial metadata and demonstrations | CC0 where the owner has authority | Confirm authorship, rights and any contributor exceptions |
| Third-party texts, editions, commentary, images and citations | Individual terms | Verify the exact edition, applicable rights, permission scope, attribution and evidence |
| Project name and original artwork | Owner decision pending | Confirm final brand and asset terms |

The objective is free redistribution and modification under the applicable licenses. Project-wide grants await the owner’s decision. The app’s settings screen and bundled source registry track the distinction between a proposed resource and an edition cleared for use.

## Research registry

[The starter package](../assets/content/starter.json) names the proposed sources, including Mythicism and the searchable PDF, Sefaria, Klein’s dictionary, Lexham, Berean datasets, SBLGNT, the Masoretic Text, JPS 1917, the Septuagint, traditional Jewish commentary and academic publications. Source rights and verification remain pending. The six edition records provide selector metadata. The demonstration package contains original exercises, individual words, factual identifiers and reference locators. No complete scripture dataset, scraped website, PDF, commentary collection or manuscript image is included.

For a later import, verify the individual text, transcription, translation, apparatus, and media rights. Record attribution, the exact terms or permission record, and any export restrictions. A dated original work and its modern digital edition can carry different rights. Include only material suitable for the app’s local use and research export workflow.

## Bundled software and fonts

- Noto Sans, Noto Serif Display, Noto Serif Hebrew and Noto Sans Imperial Aramaic come from the Debian Noto font package. The typefaces are licensed under SIL Open Font License 1.1. [Noto notices](../assets/licenses/Noto.txt)
- Roboto comes from Flutter’s material fonts under Apache 2.0. [Roboto notice](../assets/licenses/Roboto.txt)
- SQLite is public domain. The browser engine was downloaded from the sqlite3.dart project’s matching release. The bindings carry Simon Binder’s MIT notice. The pinned WebAssembly SHA-256 is `e7451780e78c56ff864fe9317a0fbcd6aeb2e8de3beba7f5efd963202f7ec3d9`, checked against the package asset hash list. [Bundled notice](../assets/licenses/SQLite.txt) · [Runtime release](https://github.com/simolus3/sqlite3.dart/releases/tag/sqlite3-3.9.3)
- Flutter, Material icons and the Dart package graph retain their upstream terms. Review notices under **Settings → Sources, Licenses & Attribution → View license notices**. The original code licensing proposal covers only project-owned code.

Keep the browser binary synchronized with the locked sqlite3 package. Check the release digest against the matching published package before replacing the runtime.
