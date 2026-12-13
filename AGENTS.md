# Working on Magen Emet

Preserve free access, offline operation, privacy, and local ownership. Keep research content in versioned JSON. Store stable content IDs independently of titles, category labels, or display order. Read the architecture and import guides before changing persistence.

## Development

- Use the locked Flutter/Dart package graph. Start with `flutter pub get`.
- Put UI behavior in the relevant feature and shared widgets in `lib/core/design`. Keep platform APIs in `lib/core/platform`.
- Route content updates through the transactional importer. Protect bookmarks, favorites, notes, history, and collection membership when updating a research record.
- For a schema change, increment the database version and implement an ordered migration. Test it on an existing database. For a content change, increment the owning package version and keep its established IDs.
- Format changed Dart files, run `flutter analyze` and `flutter test`, and update the documents affected by a behavioral change.
- When changing the browser adapter, build with `./tool/build_web.sh`. Check the release with the network disabled after its first cache install.

## Editorial work

Separate primary evidence, religious interpretation, and editorial inference. Cite an identifiable work and locator for each quotation. Mark uncertainty explicitly. Keep the traditional Jewish messianic requirements collection distinct from Christian claims. Record the edition and permission evidence for third-party text before distributing it. Use the native records in the starter catalog and the immutable v2 upgrade fixture in test/fixtures. Run the page concordance check and update docs/CONTENT_INVENTORY.md after changing research. Keep the original guide numbers and preserve the distinction between a source argument and an editorial conclusion. Exercise the two-tap genealogy path, tutorial, and offline PDF download before publishing.

See [content guidelines](docs/CONTENT_GUIDELINES.md) and [licensing](docs/LICENSING.md).
