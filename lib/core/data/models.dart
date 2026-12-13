import 'dart:convert';

typedef Json = Map<String, dynamic>;

class Category {
  const Category(this.id, this.title);
  final String id, title;
}

class ResearchModule {
  ResearchModule(Json json)
    : id = json['id'],
      title = json['title'],
      description = json['description'],
      group = json['group'],
      categories = [
        for (final c in json['categories']) Category(c['id'], c['title']),
      ];
  final String id, title, description, group;
  final List<Category> categories;
  String get number => id.substring(1);
}

class Entry {
  Entry(Json row)
    : id = row['id'],
      title = row['title'],
      summary = row['summary'],
      category = row['category'],
      kind = row['kind'],
      source = row['source'],
      evidence = row['evidence'],
      status = row['status'],
      updated = row['updated'],
      fields = Map<String, String>.from(jsonDecode(row['fields']));
  final String id,
      title,
      summary,
      category,
      kind,
      source,
      evidence,
      status,
      updated;
  final Map<String, String> fields;
}

const classifications = [
  'Established',
  'Disputed',
  'Majority scholarly position',
  'Minority scholarly position',
  'Hypothesis',
  'Unsupported',
  'Pending verification',
];
const editorialStatuses = [
  'Draft',
  'Under review',
  'Verified',
  'Requires revision',
];
const evidenceRoles = [
  'Primary-source evidence',
  'Secondary academic research',
  'Religious interpretation',
  'Historical inference',
  'Scholarly hypotheses',
  'Editorial conclusions',
];
const entryFields = [
  'Issue',
  'Textual evidence',
  'Participants',
  'Decisions and decrees',
  'Consequences',
  'Effects on Jewish communities',
  'Academic references',
  'Source argument',
  'Reading context',
  'Textual question',
  'Original claim',
  'Primary source',
  'Original-language text',
  'English translation',
  'Historical context',
  'Jewish interpretation',
  'Christian interpretation',
  'Critical analysis',
  'Counterarguments',
  'Scholarly disagreements',
  'Quick response',
  'Academic response',
  'Critical response',
  'Fulfillment assessment',
];
// Subtype fields are optional strings. Links reference other typed entities by ID.
const entityFields = <String, List<String>>{
  'lineage': ['Matthew', 'Luke'],
  'claim': ['Claim', 'Interpretation'],
  'passage': [
    'Panel',
    'Focus',
    'Edition',
    'Book',
    'Chapter',
    'Verse',
    'End verse',
    'Original-language text',
    'English translation',
    'Language',
  ],
  'translation': ['Abbreviation', 'Language', 'Direction', 'Edition'],
  'word': [
    'Original word',
    'Transliteration',
    'Pronunciation',
    'Root',
    'Grammar',
    'Etymology',
    'Definitions',
    'Contextual meanings',
    'Translation comparisons',
    'Language',
  ],
  'individual': [
    'Biography',
    'Estimated lifetime',
    'Traditional dating',
    'Alternative scholarly dating',
    'Directory period',
    'Sort year',
    'Surviving writings',
    'Lost writings',
    'Manuscript evidence',
    'Authorship disputes',
    'Potential interpolations',
    'References to Jesus',
    'References to Paul',
    'Christians and Chrestians',
    'References to apostles',
    'Apostolic succession claims',
    'Historical reliability',
  ],
  'event': [
    'Sort year',
    'Date',
    'Place',
    'Historical context',
    'Decision',
    'Creed',
    'Dispute',
  ],
  'manuscript': [
    'Provenance',
    'Dating',
    'Language',
    'Shelfmark',
    'Variant',
    'Image asset',
    'Annotation reference',
  ],
  'writing': [
    'Authorship',
    'Date',
    'Transmission',
    'Original-language text',
    'English translation',
    'Historical context',
    'Disputed interpretations',
    'Reliability assessment',
  ],
  'publication': [
    'Author',
    'Year',
    'Publisher',
    'Resource type',
    'DOI',
    'ISBN',
    'URL',
    'Bibliography',
  ],
  'citation': ['Locator', 'Bibliographic reference', 'DOI', 'ISBN', 'URL'],
  'assessment': ['Classification', 'Rationale'],
  'counterargument': ['Argument', 'Response'],
};

class ResearchEntity {
  ResearchEntity(Json row)
    : id = row['id'],
      kind = row['kind'],
      title = row['title'],
      source = row['source'],
      fields = Map<String, String>.from(jsonDecode(row['fields']));
  final String id, kind, title, source;
  final Map<String, String> fields;
  String get citationText {
    final parts = <String>{
      fields['Bibliographic reference'] ?? title,
      ?fields['Edition'],
    };
    for (final key in [
      'Author',
      'Year',
      'Publisher',
      'Locator',
      'DOI',
      'ISBN',
      'URL',
    ]) {
      final value = fields[key];
      if (value != null) {
        parts.add(['DOI', 'ISBN'].contains(key) ? '$key $value' : value);
      }
    }
    return parts.join(' · ');
  }
}
