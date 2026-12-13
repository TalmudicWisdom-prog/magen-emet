# Local database

The authoritative DDL is in [schema.dart](../lib/core/data/schema.dart). One SQLite file per native installation or browser origin holds both the editorial catalog and personal records. All connections enable foreign keys and use a five-second busy timeout. The application owns a single long-lived connection.

## Catalog

| Table | Identity and relationships |
| --- | --- |
| modules | Stable module ID and title |
| categories | Stable ID, module foreign key and title |
| content_versions | Package ID, installed integer version and canonical JSON snapshot |
| sources | Stable ID, owning package, title, attribution, license text, rights status, verification and optional URL |
| entries | Stable ID, owner, category, title, summary, kind, source, evidence classification, editorial review status, updated date and optional fields |
| entry_categories | Additional category memberships with a unique entry/category pair and an index for category lookup |
| entities | Stable ID, owner, kind, display title, source and kind-specific validated fields |
| entry_refs | Composite key of entry, entity and evidentiary role |
| entities_related | Directed entity pair and relationship label, such as an attributed author or text edition |
| related_entries | Directed pair of research IDs |
| tags, entry_tags | Tag text is the stable key. A join allows each tag to describe multiple entries |
| search_documents | One normalized search document per entry |
| search_fts | Optional FTS5 virtual table containing the entry ID and indexed text |

The shared entity model represents claims, passages, genealogy segments (lineage), translations, words, individuals, events, manuscripts, writings, publications, citations, evidence assessments and counterarguments. Each kind has a separate allowed field list in [models.dart](../lib/core/data/models.dart). Research content can evolve without a separate table and migration for each editorial field. Foreign keys and join tables handle record identity, reuse, and relationships. The importer validates the optional JSON fields before storing them.

A passage can be referenced by several studies. A passage with a **Text edition** link to a translation appears in that edition’s reader. A word may link to its occurrences, a citation to a publication, and a writing to its author. The two messianic collections have distinct category IDs. Interpretations, evidence, and fulfillment assessments can be recorded separately.

The six ordered genealogy segments group the two lists without aligning unrelated names. Passage fields can identify a panel, a short focus phrase and an edition. A guide excerpt and a separately sourced chapter verse retain distinct identifiers even at the same reference.

## Personal data

- Bookmarks and favorites are independent sets keyed by entry ID.
- Notes use one editable text body per entry. Saving an empty body removes the note.
- Collections have generated integer IDs and unique names. Collection membership uses a composite key of collection and entry.
- History records each visit with a local integer ID and UTC timestamp. Recently viewed deduplicates by entry and shows up to twelve.
- Settings hold user preferences and search-index bookkeeping. Editorial exports exclude these tables.

## Upgrades and recovery

The database uses SQLite `user_version`. Version 1 establishes the catalog and personal schema. Version 2 adds the search documents and the category index. Version 3 adds entry_categories and its reverse index without replacing any existing table. Browsing takes the union of primary and additional categories with stable entry IDs. The v3 starter import refreshes category memberships and the local search index. Startup probes FTS5 and rebuilds search data when coverage changes. A newer, unsupported database version stops opening with a recovery message.

Add future migrations in version order and increment the schema version in the same transaction. Exercise both a fresh install and an upgrade with existing personal records. Keep package versions independent from schema versions. Imports run under `BEGIN IMMEDIATE`, defer foreign key checks to commit, and roll back the entire bundle on failure. Immutable IDs and in-place updates preserve personal links. The package snapshot supports export and duplicate checking. The database retains the latest installed snapshot for each package.
