/// The 66 books of the Protestant canon, in order (index + 1 = book id).
///
/// Names: Malagasy from the Mg1865 module, French from Louis Segond 1910,
/// English from the World English Bible. Chapter counts follow LSG/WEB
/// (identical, 1189 chapters).
// shortcut: Mg1865 uses German versification (e.g. Joel has 4 chapters),
// so per-translation chapter counts must come from content data in Phase 3.
library;

class BibleBook {
  const BibleBook(this.id, this._names, this.chapters);

  final int id;
  final (String mg, String fr, String en) _names;
  final int chapters;

  bool get isOldTestament => id <= 39;

  String name(String languageCode) => switch (languageCode) {
    'fr' => _names.$2,
    'en' => _names.$3,
    _ => _names.$1,
  };
}

final List<BibleBook> bibleBooks = [
  for (final (i, b) in _data.indexed)
    BibleBook(i + 1, (b.$1, b.$2, b.$3), b.$4),
];

const _data = <(String, String, String, int)>[
  ('Genesisy', 'Genèse', 'Genesis', 50), // 1 GEN
  ('Eksodosy', 'Exode', 'Exodus', 40), // 2 EXO
  ('Levitikosy', 'Lévitique', 'Leviticus', 27), // 3 LEV
  ('Nomery', 'Nombres', 'Numbers', 36), // 4 NUM
  ('Deotoronomia', 'Deutéronome', 'Deuteronomy', 34), // 5 DEU
  ('Josoa', 'Josué', 'Joshua', 24), // 6 JOS
  ('Mpitsara', 'Juges', 'Judges', 21), // 7 JDG
  ('Rota', 'Ruth', 'Ruth', 4), // 8 RUT
  ('1 Samoela', '1 Samuel', '1 Samuel', 31), // 9 1SA
  ('2 Samoela', '2 Samuel', '2 Samuel', 24), // 10 2SA
  ('1 Mpanjaka', '1 Rois', '1 Kings', 22), // 11 1KI
  ('2 Mpanjaka', '2 Rois', '2 Kings', 25), // 12 2KI
  ('1 Tantara', '1 Chroniques', '1 Chronicles', 29), // 13 1CH
  ('2 Tantara', '2 Chroniques', '2 Chronicles', 36), // 14 2CH
  ('Ezra', 'Esdras', 'Ezra', 10), // 15 EZR
  ('Nehemia', 'Néhémie', 'Nehemiah', 13), // 16 NEH
  ('Estera', 'Esther', 'Esther', 10), // 17 EST
  ('Joba', 'Job', 'Job', 42), // 18 JOB
  ('Salamo', 'Psaumes', 'Psalms', 150), // 19 PSA
  ('Ohabolana', 'Proverbes', 'Proverbs', 31), // 20 PRO
  ('Mpitoriteny', 'Ecclésiaste', 'Ecclesiastes', 12), // 21 ECC
  (
    'Tonon-kiran’ i Solomona',
    'Cantique des cantiques',
    'Song of Songs',
    8,
  ), // 22 SOL
  ('Isaia', 'Ésaïe', 'Isaiah', 66), // 23 ISA
  ('Jeremia', 'Jérémie', 'Jeremiah', 52), // 24 JER
  ('Fitomaniana', 'Lamentations', 'Lamentations', 5), // 25 LAM
  ('Ezekiela', 'Ézéchiel', 'Ezekiel', 48), // 26 EZE
  ('Daniela', 'Daniel', 'Daniel', 12), // 27 DAN
  ('Hosea', 'Osée', 'Hosea', 14), // 28 HOS
  ('Joela', 'Joël', 'Joel', 3), // 29 JOE
  ('Amosa', 'Amos', 'Amos', 9), // 30 AMO
  ('Obadia', 'Abdias', 'Obadiah', 1), // 31 OBA
  ('Jona', 'Jonas', 'Jonah', 4), // 32 JON
  ('Mika', 'Michée', 'Micah', 7), // 33 MIC
  ('Nahoma', 'Nahum', 'Nahum', 3), // 34 NAH
  ('Habakoka', 'Habacuc', 'Habakkuk', 3), // 35 HAB
  ('Zefania', 'Sophonie', 'Zephaniah', 3), // 36 ZEP
  ('Hagay', 'Aggée', 'Haggai', 2), // 37 HAG
  ('Zakaria', 'Zacharie', 'Zechariah', 14), // 38 ZEC
  ('Malakia', 'Malachie', 'Malachi', 4), // 39 MAL
  ('Matio', 'Matthieu', 'Matthew', 28), // 40 MAT
  ('Marka', 'Marc', 'Mark', 16), // 41 MAR
  ('Lioka', 'Luc', 'Luke', 24), // 42 LUK
  ('Jaona', 'Jean', 'John', 21), // 43 JOH
  ('Asan’ ny Apostoly', 'Actes', 'Acts', 28), // 44 ACT
  ('Romana', 'Romains', 'Romans', 16), // 45 ROM
  ('1 Korintiana', '1 Corinthiens', '1 Corinthians', 16), // 46 1CO
  ('2 Korintiana', '2 Corinthiens', '2 Corinthians', 13), // 47 2CO
  ('Galatiana', 'Galates', 'Galatians', 6), // 48 GAL
  ('Efesiana', 'Éphésiens', 'Ephesians', 6), // 49 EPH
  ('Filipiana', 'Philippiens', 'Philippians', 4), // 50 PHI
  ('Kolosiana', 'Colossiens', 'Colossians', 4), // 51 COL
  ('1 Tesaloniana', '1 Thessaloniciens', '1 Thessalonians', 5), // 52 1TH
  ('2 Tesaloniana', '2 Thessaloniciens', '2 Thessalonians', 3), // 53 2TH
  ('1 Timoty', '1 Timothée', '1 Timothy', 6), // 54 1TI
  ('2 Timoty', '2 Timothée', '2 Timothy', 4), // 55 2TI
  ('Titosy', 'Tite', 'Titus', 3), // 56 TIT
  ('Filemona', 'Philémon', 'Philemon', 1), // 57 PHM
  ('Hebreo', 'Hébreux', 'Hebrews', 13), // 58 HEB
  ('Jakoba', 'Jacques', 'James', 5), // 59 JAM
  ('1 Petera', '1 Pierre', '1 Peter', 5), // 60 1PE
  ('2 Petera', '2 Pierre', '2 Peter', 3), // 61 2PE
  ('1 Jaona', '1 Jean', '1 John', 5), // 62 1JO
  ('2 Jaona', '2 Jean', '2 John', 1), // 63 2JO
  ('3 Jaona', '3 Jean', '3 John', 1), // 64 3JO
  ('Joda', 'Jude', 'Jude', 1), // 65 JUD
  ('Apokalypsy', 'Apocalypse', 'Revelation', 22), // 66 REV
];
