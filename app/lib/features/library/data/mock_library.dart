import '../../entities/domain/story_entity.dart';
import '../domain/book.dart';

/// Mock dataset standing in for a real Audiobookshelf library + the
/// companion pipeline's output. Structured exactly like the real data will
/// be, so screens don't change when the mocks are replaced.
class MockLibrary {
  MockLibrary._();

  static const saltCartographerId = 'bk-salt-cartographer';

  /// 24 uniform chapters of 2150 s — mirrors the prototype's book shape.
  static const chapterMs = 2150 * 1000;
  static const totalMs = 24 * chapterMs; // 14h 20m

  static final books = <Book>[
    const Book(
      id: saltCartographerId,
      title: 'The Salt Cartographer',
      author: 'Marisol Vane',
      durationMs: totalMs,
      seriesName: 'The Salt Charts',
      seriesNum: 1,
      companionStatus: CompanionStatus.processing,
    ),
    const Book(
      id: 'bk-under-ninety-bridges',
      title: 'Under Ninety Bridges',
      author: 'Marisol Vane',
      durationMs: 46 * 3600 * 250, // 11h 30m
      seriesName: 'The Salt Charts',
      seriesNum: 2,
      companionStatus: CompanionStatus.paused,
    ),
    const Book(
      id: 'bk-harbourlight',
      title: 'Harbourlight',
      author: 'Marisol Vane',
      durationMs: 40200 * 1000, // 11h 10m
      seriesName: 'The Salt Charts',
      seriesNum: 3,
      companionStatus: CompanionStatus.queued,
    ),
    const Book(
      id: 'bk-a-quiet-orbit',
      title: 'A Quiet Orbit',
      author: 'Theo Brandt',
      durationMs: 35280 * 1000, // 9h 48m
      companionStatus: CompanionStatus.queued,
    ),
    const Book(
      id: 'bk-hollow-crown',
      title: 'The Hollow Crown of Ash',
      author: 'Edda Kvist',
      durationMs: 52920 * 1000,
      seriesName: 'Ashworld',
      seriesNum: 1,
      companionStatus: CompanionStatus.ready,
    ),
    const Book(
      id: 'bk-cinder-psalm',
      title: 'Cinder and Psalm',
      author: 'Edda Kvist',
      durationMs: 48600 * 1000,
      seriesName: 'Ashworld',
      seriesNum: 2,
    ),
    const Book(
      id: 'bk-clockmakers-daughter',
      title: "The Clockmaker's Daughter",
      author: 'June Okafor',
      durationMs: 39600 * 1000,
    ),
    const Book(
      id: 'bk-winters-dispatch',
      title: "Winter's Dispatch",
      author: 'Theo Brandt',
      durationMs: 28800 * 1000,
    ),
    const Book(
      id: 'bk-orchard-underground',
      title: 'The Orchard Underground',
      author: 'Priya Chandran',
      durationMs: 31500 * 1000,
      companionStatus: CompanionStatus.ready,
    ),
    const Book(
      id: 'bk-papercut-saints',
      title: 'Papercut Saints',
      author: 'June Okafor',
      durationMs: 26100 * 1000,
    ),
  ];

  static const _chapterTitles = [
    'The Tide Ledger',
    'Smoke Over Saltmark',
    'The Merganser Sails',
    'Ninety Bridges',
    'The Tide-Archive',
    'Soundings',
    "The Smuggler's Meridian",
    'Glass Shoals',
    'Lanternfall',
    'The Drowned Compass',
    'Dead Reckoning',
    'A Letter From Petra',
    'The False Chart',
    'The Chart-Vault of Brume',
    "The Admiral's Table",
    'Storm Glass',
    'The Unmapped Stair',
    'Leeward',
    'The Salt Meridian',
    'Breakwater',
    'The King of Gulls',
    'What the Water Keeps',
    'The Last Sounding',
    'Harbourlight',
  ];

  static const _chapterSummaries = [
    'Ines inherits her mother’s unfinished tide ledger and a debt she didn’t know about.',
    'A warehouse fire on the quay erases the only copy of the northern charts.',
    'The Merganser leaves harbour with a crew that doesn’t trust its new cartographer.',
    'The city of bridges demands a toll Ines can’t pay in coin.',
    'Sister Calla opens the tide-archive — and one drawer that should have stayed shut.',
    'Depth soundings refuse to match any chart Ines has ever drawn.',
    'Tobin Rasp offers a shortcut through waters that officially don’t exist.',
    'The Glass Shoals show Ines her first glimpse of the drowned road.',
    'At Lanternfall, every light on the quay goes out at once.',
    'A compass recovered from a wreck points somewhere that isn’t north.',
    'With no stars and no soundings, the crew navigates by memory alone.',
    'Petra’s letter finally catches up with the ship — three ports too late.',
    'Someone has been selling false charts with Ines’s mother’s signature.',
    'The Chart-Vault of Brume keeps maps of places that no longer exist.',
    'Admiral Lorn sets a table with twelve chairs and eleven guests.',
    'A storm glass breaks, and with it the last of the crew’s patience.',
    'A stair uncovered at low tide leads below the waterline — and keeps going.',
    'Running leeward, the Merganser is finally faster than its pursuers.',
    'The salt meridian is real, and it runs straight through Saltmark Harbour.',
    'The breakwater holds. The agreement behind it doesn’t.',
    'The Gull King calls in every favour he’s ever been owed at once.',
    'What the water kept, it now returns — all of it, all at once.',
    'The last sounding comes back with no bottom.',
    'Harbourlight: every lamp relit, every chart redrawn, one name missing.',
  ];

  static final chapters = List<Chapter>.generate(
    24,
    (i) => Chapter(
      bookId: saltCartographerId,
      idx: i,
      title: _chapterTitles[i],
      startMs: i * chapterMs,
      endMs: (i + 1) * chapterMs,
      summary: _chapterSummaries[i],
    ),
  );

  static int _chMs(int chapterIdx, [int offsetSec = 0]) =>
      chapterIdx * chapterMs + offsetSec * 1000;

  static final entities = <StoryEntity>[
    StoryEntity(
      id: 'ch-ines',
      bookId: saltCartographerId,
      kind: EntityKind.character,
      name: 'Ines Varga',
      role: 'Cartographer',
      firstHeardMs: _chMs(0, 30),
      firstChapterIdx: 0,
      chapterIdxs: const [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14],
      versions: const [
        EntityVersion(
          asOfChapter: 0,
          descriptor: 'A harbour cartographer with her mother’s ledger',
          description:
              'Ines Varga maps the tides of Saltmark Harbour the way her mother '
              'did — by hand, by lamplight, and a season behind on the rent. The '
              'ledger she inherits is unfinished in a way that looks deliberate.',
        ),
        EntityVersion(
          asOfChapter: 5,
          descriptor: 'Ship’s cartographer of the Merganser',
          description:
              'Aboard the Merganser, Ines has learned that her soundings disagree '
              'with every official chart — and that the disagreement is the point. '
              'She keeps two ledgers now: one for the captain, one for herself.',
        ),
        EntityVersion(
          asOfChapter: 11,
          descriptor: 'Keeper of the true charts',
          description:
              'Petra’s letter confirms what Ines suspected: their mother drew two '
              'sets of charts, and the false ones carry her signature. Ines no '
              'longer trusts ink — only water, and what it keeps.',
        ),
      ],
    ),
    StoryEntity(
      id: 'ch-wren',
      bookId: saltCartographerId,
      kind: EntityKind.character,
      name: 'Wren Halloway',
      role: 'Lighthouse keeper',
      firstHeardMs: _chMs(1, 412),
      firstChapterIdx: 1,
      chapterIdxs: const [1, 2, 7, 8, 9, 13, 14],
      versions: const [
        EntityVersion(
          asOfChapter: 1,
          descriptor: 'Keeper of the Saltmark light',
          description:
              'Wren Halloway has kept the Saltmark light for eleven years and '
              'claims to have missed a night only once. Nobody asks about the once. '
              'They saw the warehouse fire start — from the wrong side.',
        ),
        EntityVersion(
          asOfChapter: 8,
          descriptor: 'The one who put the lights out',
          description:
              'At Lanternfall, it was Wren’s hand on the master valve. Every lamp '
              'on the quay went dark on their signal — a signal someone taught '
              'them long before Ines ever climbed the lighthouse stair.',
        ),
      ],
    ),
    StoryEntity(
      id: 'ch-brack',
      bookId: saltCartographerId,
      kind: EntityKind.character,
      name: 'Captain Odel Brack',
      role: 'Captain of the Merganser',
      firstHeardMs: _chMs(2, 95),
      firstChapterIdx: 2,
      chapterIdxs: const [2, 3, 5, 6, 9, 10, 14],
      versions: const [
        EntityVersion(
          asOfChapter: 2,
          descriptor: 'A captain who sails by old charts',
          description:
              'Odel Brack captains the Merganser with a courtesy that stops at the '
              'chart table. He sails by charts two decades old and gets away with '
              'it, which should be impossible, and is.',
        ),
        EntityVersion(
          asOfChapter: 10,
          descriptor: 'Navigating from memory',
          description:
              'With the stars hidden and the soundings useless, Brack navigates '
              'from memory — and his memory contains passages that were never on '
              'any chart Ines has seen. He knew the drowned road before it drowned.',
        ),
      ],
    ),
    StoryEntity(
      id: 'ch-calla',
      bookId: saltCartographerId,
      kind: EntityKind.character,
      name: 'Sister Calla Mord',
      role: 'Tide-archivist',
      firstHeardMs: _chMs(4, 210),
      firstChapterIdx: 4,
      chapterIdxs: const [4, 5, 12, 13],
      versions: const [
        EntityVersion(
          asOfChapter: 4,
          descriptor: 'Archivist of the tide-records',
          description:
              'Sister Calla Mord files every tide Saltmark has ever had, in a '
              'basement that floods on schedule. She opens one drawer for Ines '
              'that the order sealed a generation ago.',
        ),
      ],
    ),
    StoryEntity(
      id: 'ch-tobin',
      bookId: saltCartographerId,
      kind: EntityKind.character,
      name: 'Tobin Rasp',
      role: 'Smuggler',
      firstHeardMs: _chMs(6, 58),
      firstChapterIdx: 6,
      chapterIdxs: const [6, 7, 8, 17, 19],
      versions: const [
        EntityVersion(
          asOfChapter: 6,
          descriptor: 'A smuggler with a meridian of his own',
          description:
              'Tobin Rasp runs cargo through waters that officially don’t exist, '
              'navigating by a meridian he refuses to show anyone. His prices are '
              'honest, which in Saltmark counts as a character flaw.',
        ),
      ],
    ),
    StoryEntity(
      id: 'ch-gull-king',
      bookId: saltCartographerId,
      kind: EntityKind.character,
      name: 'The Gull King',
      role: 'Harbour fixer',
      firstHeardMs: _chMs(8, 1340),
      firstChapterIdx: 8,
      chapterIdxs: const [8, 9, 20],
      versions: const [
        EntityVersion(
          asOfChapter: 8,
          descriptor: 'The man who owns every favour on the quay',
          description:
              'They call him the Gull King because nothing lands on the quay '
              'without him noticing. He appears at Lanternfall in the dark between '
              'the lamps — which is exactly where he does business.',
        ),
      ],
    ),
    StoryEntity(
      id: 'ch-petra',
      bookId: saltCartographerId,
      kind: EntityKind.character,
      name: 'Petra Varga',
      role: 'Ines’s sister',
      firstHeardMs: _chMs(11, 25),
      firstChapterIdx: 11,
      chapterIdxs: const [11, 12],
      versions: const [
        EntityVersion(
          asOfChapter: 11,
          descriptor: 'The sister who stayed ashore',
          description:
              'Petra Varga kept the shop, the rent, and the family’s respectable '
              'half. Her letter has chased the Merganser through three ports, and '
              'it was written in their mother’s cipher.',
        ),
      ],
    ),
    StoryEntity(
      id: 'ch-lorn',
      bookId: saltCartographerId,
      kind: EntityKind.character,
      name: 'Admiral Sefa Lorn',
      role: 'Fleet admiral',
      firstHeardMs: _chMs(14, 480),
      firstChapterIdx: 14,
      chapterIdxs: const [14, 15],
      versions: const [
        EntityVersion(
          asOfChapter: 14,
          descriptor: 'An admiral who sets one chair too many',
          description:
              'Admiral Sefa Lorn commands the fleet that keeps Saltmark’s sea '
              'lanes honest. She sets a table with twelve chairs for eleven '
              'guests, and watches who looks at the empty one.',
        ),
      ],
    ),
    // Places
    StoryEntity(
      id: 'pl-saltmark',
      bookId: saltCartographerId,
      kind: EntityKind.place,
      name: 'Saltmark Harbour',
      role: 'Harbour city',
      firstHeardMs: _chMs(0, 112),
      firstChapterIdx: 0,
      chapterIdxs: const [0, 1, 18, 19, 23],
      versions: const [
        EntityVersion(
          asOfChapter: 0,
          descriptor: 'A harbour that keeps two sets of books',
          description:
              'Saltmark Harbour is where the tide ledgers are kept and where, if '
              'the rumours hold, a second harbour lies beneath the first — '
              'charted once, then deliberately forgotten.',
        ),
      ],
    ),
    StoryEntity(
      id: 'pl-undertow',
      bookId: saltCartographerId,
      kind: EntityKind.place,
      name: 'The Undertow Tavern',
      role: 'Quayside tavern',
      firstHeardMs: _chMs(1, 870),
      firstChapterIdx: 1,
      chapterIdxs: const [1, 6, 20],
      versions: const [
        EntityVersion(
          asOfChapter: 1,
          descriptor: 'Where the quay does its real business',
          description:
              'The Undertow pours thin beer and thick rumours. Its cellar floods '
              'at spring tide, which is somehow never a problem for the casks '
              'that matter.',
        ),
      ],
    ),
    StoryEntity(
      id: 'pl-ninety-bridges',
      bookId: saltCartographerId,
      kind: EntityKind.place,
      name: 'Ninety Bridges',
      role: 'River city',
      firstHeardMs: _chMs(3, 45),
      firstChapterIdx: 3,
      chapterIdxs: const [3, 4],
      versions: const [
        EntityVersion(
          asOfChapter: 3,
          descriptor: 'A city that tolls in secrets',
          description:
              'Ninety Bridges spans its delta with exactly eighty-nine bridges. '
              'Asking where the ninetieth is costs more than the toll.',
        ),
      ],
    ),
    StoryEntity(
      id: 'pl-glass-shoals',
      bookId: saltCartographerId,
      kind: EntityKind.place,
      name: 'The Glass Shoals',
      role: 'Shoal waters',
      firstHeardMs: _chMs(7, 310),
      firstChapterIdx: 7,
      chapterIdxs: const [7, 8],
      versions: const [
        EntityVersion(
          asOfChapter: 7,
          descriptor: 'Water clear enough to show the drowned road',
          description:
              'At the Glass Shoals the water turns clear as window glass, and in '
              'the right light you can see paving stones forty feet down, running '
              'in a straight line toward the open sea.',
        ),
      ],
    ),
    StoryEntity(
      id: 'pl-lanternfall',
      bookId: saltCartographerId,
      kind: EntityKind.place,
      name: 'Lanternfall Quay',
      role: 'Harbour quay',
      firstHeardMs: _chMs(8, 120),
      firstChapterIdx: 8,
      chapterIdxs: const [8, 9, 20],
      versions: const [
        EntityVersion(
          asOfChapter: 8,
          descriptor: 'The quay where the lights went out',
          description:
              'Lanternfall earned its name the night every lamp on the quay went '
              'dark at once. The lamps were relit by morning. The name stayed.',
        ),
      ],
    ),
    StoryEntity(
      id: 'pl-chart-vault',
      bookId: saltCartographerId,
      kind: EntityKind.place,
      name: 'The Chart-Vault of Brume',
      role: 'Archive vault',
      firstHeardMs: _chMs(13, 64),
      firstChapterIdx: 13,
      chapterIdxs: const [13, 14],
      versions: const [
        EntityVersion(
          asOfChapter: 13,
          descriptor: 'Maps of places that no longer exist',
          description:
              'The Chart-Vault of Brume archives every chart ever withdrawn from '
              'circulation — including, its keepers insist, several of places '
              'that were never built, only drowned.',
        ),
      ],
    ),
  ];

  /// Line pool for synthesized transcript segments.
  static const transcriptLines = [
    'The tide ledger opened to a page her mother had dog-eared twice.',
    'Salt had gotten into the ink, the way it got into everything here.',
    'Below the waterline, the stones kept their own count of the years.',
    'She drew the sounding again, and again the chart disagreed.',
    '“A harbour remembers,” Wren said, “longer than the people in it.”',
    'The lamplighter’s bell rang twice, which meant fog by midnight.',
    'Brack read the water the way other men read a ledger — for debts.',
    'Whatever the drowned road carried, it had carried it somewhere.',
    'The compass needle settled on a bearing that wasn’t on the card.',
    'Low tide uncovered the first stair, and the second, and kept going.',
    'Every chart is a promise, her mother had written. Keep fewer of them.',
    'The gulls went up off the quay all at once, like a thrown net.',
  ];
}
