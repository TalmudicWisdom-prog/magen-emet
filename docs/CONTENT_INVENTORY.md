# Phase 2 research inventory

Catalog version 3, December 12, 2026. The package contains **310 native records**, six original document records and 920 structured entities. The 248 new IDs cover 209 comparisons, 36 topical studies and three Jewish messianic expectation studies. Four former demonstrations, 24 directory profiles and 34 council dossiers use their existing IDs. All 316 records have editorial status **Under review**.

The primary column counts distinct native records once. The browse column counts each record once within a module, including cross-listings. Documents, individual verses and personal annotations are excluded from both counts. Tools use the shared library.

| Module | Primary | Browse | Coverage |
| --- | ---: | ---: | --- |
| 01 New Testament Contradictions | 101 | 101 | 100 numbered pairs and the full genealogy. Pairs 7–15 also compare the NT with the Tanakh. |
| 02 Tanakh vs. New Testament | 58 | 119 | Prophecy guide, linked textual issues and NT parallels |
| 03 Messianic Prophecies | 4 | 61 | Three Jewish expectations and a separate collection of Christian claims, including the revised Isaiah study |
| 04 Translation and Linguistic Analysis | 52 | 54 | 51 Hebrew comparisons, emet and linked studies |
| 05 Early Church Fathers | 13 | 13 | Writer profiles, surviving and lost works, transmission |
| 06 External Historical Witnesses | 12 | 15 | Eleven witnesses, Josephus study, reliability and textual evidence |
| 07 Christian Origins | 16 | 22 | Historical Jesus, competing accounts of origins, Paul, Marcion, Gospel development and other early movements |
| 08 Church Councils and Doctrinal Development | 34 | 34 | 21 in the Catholic enumeration and 13 regional gatherings or synods |
| 09 Manuscripts and Textual Criticism | 8 | 11 | P52, spelling corrections, interpolation, disputed authorship, statistical methods |
| 10 Archaeology and Physical Evidence | 6 | 6 | Inscriptions, relics, material dating and provenance claims |
| 11 Apostolic Succession and Martyrdom | 4 | 5 | Successors, disciples, martyrdom traditions and source chains |
| 12 Scripture Library | — | — | 239 edition-specific verses covering three complete chapters across four editions |
| 13 Debate Toolkit | — | — | Local search across native records, recent studies, copy, share and bookmark |
| 14 Academic Research Library | 2 | 10 | Books, software methods, study-guide examples, papers, primary texts, manuscripts and six separate PDF records |
| 15 Personal Research | — | — | Locally created notes, collections, history, favorites and bookmarks |

## Source concordance

Run `python3 tool/check_research.py` with PyMuPDF from the project root. The check validates original PDF hashes and compares all 418 English panels to their page text, locating each heading on the correct side of the page. It checks the Hebrew headwords and transliterations and independently compares the first four pairs to the included KJV texts. Reading order was reconstructed by grouping neighboring headings by vertical position and separating the text blocks by column. Whitespace was normalized. The guide’s verse numbers remain visible even where they differ between columns. Neither extraction nor an English comparison validates a conjectural Hebrew reading.

- **NT guide** records nt.001 through nt.100 follow guide order. The first four pairs match the cited KJV reading. Other pairs carry the guide label because the edition could not be confirmed from every page. Highlights are selective reading aids. No logical conflict follows solely from a highlighted word.
- **Hebrew and prophecy guides** use hebrew.001–051 and prophecy.001–058. KJV and JPS labels follow the guides. The Hebrew terms are transcribed headwords and phrases, sometimes competing readings. Variants, grammar, theological interpretation and Greek textual traditions require different evidence. No complete critical Hebrew text is claimed.
- **Genealogy and scripture** follow the WEB order of names in Matthew 1:1–17 and the reverse of Luke 3:23–38, with independent branches. The display includes God at the head of Luke’s sequence and distinguishes Joseph’s marital relationship to Mary. Matthew and Luke are available in KJV, WEB and Greek Textus Receptus. Isaiah 7 is available in WEB and Brenton Greek. Psalm 119:160 is a WEB excerpt. See [edition terms](LICENSING.md).
- **Council guides** supply the 21 dossiers on pp. 6–26, selected Jewish history on pp. 30–32, and the bibliography on pp. 36–38 of the academic guide. The illustrated guide places regional meetings on pp. 2–3 and 5 and surveys the first seven on p. 4. Its p. 6 points to additional sources. People involved in a dispute were not necessarily present. The legal force and local enforcement of a decree can differ.
- **Mythicism** contributes page links to 33 topical studies and 21 profiles, plus selected comparisons. Arguments are paraphrased and assessed. The longer lists, charts and raw counts remain in the searchable 108-page original. The other three topical studies on Simon, Sethian material and Ebionites cite ancient works directly. They do not attribute those profiles to the PDF.

## Editorial queue

1. Verify textual witnesses, transliteration conventions, patristic fragments, quotations and source locators against the relevant editions. Check page images for diagrams and corrections. The Greek texts are a documented textual tradition, with no claim to reconstruct the autograph.
2. Independently review all historical classifications and proposed harmonizations. Reproduce the computational comparisons with transparent corpora, preprocessing and controls before drawing conclusions. Evaluate the evidence for authorship separately from evidence for a corrected spelling or later reception.
3. Expand the Latin and Aramaic collections beyond the few supported comparisons. Add original-language texts and detailed manuscript provenance for the historical witnesses when supportable. The writer chronology is broad. Full biographies and exhaustive lists of works remain editorial work.
4. No independent dictionary, lexicon or ISBN records are supplied in the academic library. Their categories remain in the schema and are hidden from browsing until populated. There are no complete scripture datasets or newly acquired reference works. Verify each future edition’s redistribution terms.
5. Reassess source rights independently of editorial review. The owner confirmed redistribution rights to the six supplied PDFs. That confirmation does not settle future uses of embedded third-party material or grant a project-wide license.
