# Local content exchange

Use **Settings → Import and export** to choose a UTF-8 JSON file or paste a bundle. Export to a file or copy the full installed editorial catalog. Export includes source attribution, rights metadata, entities, entry fields and links. It excludes personal data and device preferences. There is no server or automatic importer.

[starter.json](../assets/content/starter.json) is a complete sample. [modules.json](../assets/content/modules.json) supplies the permitted category IDs. [content_import.dart](../lib/core/data/content_import.dart) performs runtime schema validation. [models.dart](../lib/core/data/models.dart) lists supported types, field names and exact controlled vocabulary.

## Small import example

This independent package uses the built-in Biblical Hebrew category and references a starter entry. Paste it into the import screen on a fresh installation.

```json
{
  "format": 1,
  "packages": [{
    "id": "example.exercise",
    "version": 1,
    "sources": [{
      "id": "example.source",
      "title": "Original exercise",
      "attribution": "Example contributor",
      "license": "Review pending",
      "status": "Pending",
      "verification": "Pending verification"
    }],
    "entities": [{
      "id": "example.question",
      "kind": "claim",
      "title": "How should a lexical gloss be checked?",
      "source": "example.source",
      "fields": {"Claim": "Compare usage across contexts."},
      "links": []
    }],
    "entries": [{
      "id": "example.entry",
      "category": "m04.c1",
      "title": "Comparing contexts",
      "summary": "An illustration of the import format.",
      "kind": "Demonstration",
      "source": "example.source",
      "evidence": "Pending verification",
      "status": "Draft",
      "updated": "2026-12-09",
      "fields": {"Quick response": "Record the context of each occurrence."},
      "refs": [{"entity": "example.question", "role": "Editorial conclusions"}],
      "tags": ["lexical study"],
      "related": ["study.emet"]
    }]
  }]
}
```

## Rules

- A bundle contains format 1 and a nonempty packages array. Each package has a stable ID, a positive integer version, and sources, entities and entries arrays. Supply empty arrays when appropriate.
- IDs consist of a lowercase ASCII letter followed by up to 95 lowercase letters, digits, dots, underscores or hyphens. Prefix IDs to avoid collisions. Each table enforces unique IDs and package ownership. Keep category and record IDs independent of display wording.
- A source requires its ID, title, attribution, license text, rights status and verification. The optional URL uses HTTP or HTTPS. Rights status accepts **Pending**, **Permission documented**, or **Public domain documented**. Verification accepts **Pending verification** or **Verified**. Import checks the structure. Human reviewers establish the accuracy of a rights statement.
- Entity kinds include `claim`, `passage`, `translation`, `word`, `individual`, `event`, `manuscript`, `writing`, `publication`, `citation`, `assessment`, and `counterargument`. Supply title, ID, source, fields and links. Each link contains a target entity ID and a role. The reserved role **Text edition** connects a passage to a translation. Source fields and bibliographic locators can be shared.
- Entry kind accepts **Demonstration**, **Directory profile**, or **Research**. The example shows all required keys. Use a calendar date in YYYY-MM-DD form. Omit inapplicable fields from the fields object. Values are nonempty strings, including numeric text such as a chapter, verse or sort year. Unrecognized keys are rejected.
- Reference roles, editorial states and classifications are defined in [the editorial guide](CONTENT_GUIDELINES.md). Each related ID represents an outgoing entry link. Tags are nonempty strings. Duplicate links and unknown targets fail the transaction.
- A reader passage uses `Book`, `Chapter`, `Verse`, optional `End verse`, `Language` and whichever original or translation fields apply. Set a **Text edition** link to a registered edition such as `edition.jps` only for content from that identified edition. References without edition text stay outside the reader.
- Use `Sort year` for chronological ordering and `Date` or `Directory period` for an accurate reader-facing description of uncertainty. Links from an entry to the event or individual make the entry sortable.

## Versioning

To update a package, include its complete snapshot with the same IDs and a larger version. Keep all existing source, entity and entry IDs and preserve entity kinds. The importer can add records and replace metadata or links. In-place updates preserve personal data. Removal of published records needs a future archival policy.

An identical version and payload is idempotent. Object key order is ignored. Array order remains significant. A duplicate ID, an older update, conflicting same-version content or an invalid reference rejects the whole transaction. A bundle may use forward references between packages. Validation and index rebuild happen together. The current importer holds the snapshot in memory and targets small reviewed packages.

## Native presentation

The optional entry array `also` holds additional category IDs. The primary `category` stays mandatory. Use distinct IDs and omit the primary category from that array. A replacement snapshot rebuilds these links without duplicating personal data.

For a comparison, reference two passage entities. Each supplies Book, Chapter, Verse, Edition, a quoted English translation or original-language text, and Panel A or B. A Focus string must occur in the quotation to be highlighted. Omit Focus where a difference cannot be reduced to a word. Keep cross-edition numbering intact. Link complete reader verses to translation entities using Text edition. Only full chapters shipped with this release are identified by the verse ID prefix.

A lineage entity has Matthew and/or Luke fields with a numbered segment title. Separate branches remain separate strings. Preserve the direction note. For historical records use Participants, Decisions and decrees, Consequences, Source argument, Academic references and other keys defined in models.dart. See [the inventory](CONTENT_INVENTORY.md) for evidence checks.

## PDF release assets

The bundled magen.starter version 3 preserves previous IDs. The six document entries use document.<id> and the timeline uses event and citation entities. Their records travel with the research JSON. Binary files, the page index and local reading positions stay outside that exchange.

To change a document edition, first check its redistribution terms. Place the approved file in assets/papers, review its SHA-256 digest, page count, locations, links and section titles in assets/content/documents.json, and update the corresponding source, publication and entry. Maintain the stable IDs and bump the package version. Run `python3 tool/prepare_documents.py` with PyMuPDF and WebP-enabled Pillow to rebuild the page images and text. Review the extracted order, page links, and visual layout against the original. Remove obsolete images from the generated directories when replacing a shorter edition. Prebuilt reading assets are checked in, so ordinary Flutter builds need neither PDF conversion tool.
