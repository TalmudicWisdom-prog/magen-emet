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

[The starter package](../assets/content/starter.json) names the proposed sources, including Mythicism and the searchable PDF, Sefaria, Klein’s dictionary, Lexham, Berean datasets, SBLGNT, the Masoretic Text, JPS 1917, the Septuagint, traditional Jewish commentary and academic publications. Proposed datasets require individual rights and editorial review. Six edition records remain registrations. Four more identify the chapter texts used in this release. The separately supplied PDFs are listed below. Complete scripture datasets remain outside the package.

## Selected scripture texts

The eBible.org rights pages consulted for this delivery identify the following digital editions as public domain. The KJV notice retains UK printing and import restrictions. Review the territorial conditions for any further distribution. World English Bible is a name for the unchanged edition. Text extraction removes HTML navigation, section furniture and footnote markers. No new translation is attributed to an edition.

| Edition and rights page | Scope |
| --- | --- |
| [KJV 1769](https://ebible.org/kjv/copyright.htm) | Matthew 1 and Luke 3 |
| [World English Bible Classic](https://ebible.org/eng-web/copyright.htm) | Matthew 1, Luke 3, Isaiah 7 and an excerpt at Psalm 119:160 |
| [Greek Textus Receptus](https://ebible.org/grctr/copyright.htm) | Matthew 1 and Luke 3 |
| [Brenton Septuagint](https://ebible.org/grcbrent/copyright.htm) | Isaiah 7 |

Guide quotations keep their document attribution. A JPS 1917 label in a comparison refers to the guide’s identification of its excerpt. KJV passages on the first four NT pairs were also matched to the digital edition. Other NT pairs retain the generic guide label. Greek text uses the editions above, with no SBLGNT material added.

## Supplied PDF editions

On December 12, 2026 the project owner confirmed redistribution rights for all six supplied PDFs, including the searchable capture of mythicism.web.app. The registry marks this as **Permission documented** on the strength of the owner's statement. The original terms still apply. Independent verification of ownership, permissions for further uses and editorial review remain pending. The proposed MIT and CC0 grants exclude these PDFs, their page images and extracted text. The website itself has a separate registry entry.

[The document manifest](../assets/content/documents.json) identifies the exact filenames, page counts and SHA-256 digests for the NT comparison guide, both council guides, Hebrew comparisons, prophecy comparisons and the Mythicism capture. Original PDF bytes are retained in [papers](../assets/papers). Page renderings preserve the published layout. The automatic extraction is a reading and search aid. Embedded links are available through the original PDF and may lead to third-party websites. The app does not crawl those links.

For a later import, verify the individual text, transcription, translation, apparatus, and media rights. Record attribution, the exact terms or permission record, and any export restrictions. A dated original work and its modern digital edition can carry different rights. Include only material suitable for the app’s local use and research export workflow.

## Bundled software and fonts

- Noto Sans, Noto Serif Display, Noto Serif Hebrew and Noto Sans Imperial Aramaic come from the Debian Noto font package. The typefaces are licensed under SIL Open Font License 1.1. [Noto notices](../assets/licenses/Noto.txt)
- Roboto comes from Flutter’s material fonts under Apache 2.0. [Roboto notice](../assets/licenses/Roboto.txt)
- SQLite is public domain. The browser engine was downloaded from the sqlite3.dart project’s matching release. The bindings carry Simon Binder’s MIT notice. The pinned WebAssembly SHA-256 is `e7451780e78c56ff864fe9317a0fbcd6aeb2e8de3beba7f5efd963202f7ec3d9`, checked against the package asset hash list. [Bundled notice](../assets/licenses/SQLite.txt) · [Runtime release](https://github.com/simolus3/sqlite3.dart/releases/tag/sqlite3-3.9.3)
- Flutter, Material icons and the Dart package graph retain their upstream terms. Review notices under **Settings → Sources, Licenses & Attribution → View license notices**. The original code licensing proposal covers only project-owned code.

Keep the browser binary synchronized with the locked sqlite3 package. Check the release digest against the matching published package before replacing the runtime.
