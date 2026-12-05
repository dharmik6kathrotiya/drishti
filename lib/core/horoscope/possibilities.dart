import '../astro/constants.dart';
import '../models/profile.dart';
import 'horoscope_generator.dart';
import 'interpretations.dart' show stableHash;
import 'possibility_texts_bn.dart';
import 'possibility_texts_en.dart';
import 'possibility_texts_hi.dart';
import 'possibility_texts_kn.dart';
import 'possibility_texts_ml.dart';
import 'possibility_texts_mr.dart';
import 'possibility_texts_ta.dart';
import 'possibility_texts_te.dart';

/// Which part of life a possibility depends on.
enum SituationKind { relationship, work }

/// Groups a line can be written for. Readings use the exact statuses; dasha
/// and dosha lines use broader groups ([unmarried], [home]).
enum SituationGroup {
  married({RelationshipStatus.married}),
  partnered({RelationshipStatus.partnered}),
  single({RelationshipStatus.single}),
  unmarried({RelationshipStatus.partnered, RelationshipStatus.single}),
  job(null, {WorkStatus.job}),
  business(null, {WorkStatus.business}),
  student(null, {WorkStatus.student}),
  homemaker(null, {WorkStatus.homemaker}),
  retired(null, {WorkStatus.retired}),
  seeking(null, {WorkStatus.seeking}),
  home(null, {WorkStatus.homemaker, WorkStatus.retired});

  const SituationGroup([this.relationships, this.works]);
  final Set<RelationshipStatus>? relationships;
  final Set<WorkStatus>? works;

  SituationKind get kind => relationships != null ? SituationKind.relationship : SituationKind.work;
}

/// One "if this is your situation" line.
class Possibility {
  const Possibility(this.group, this.text);
  final SituationGroup group;
  final String text;
  SituationKind get kind => group.kind;
}

/// What is known about a person's situation. Null parts are unknown, and
/// then every line of that kind is shown.
class LifeSituation {
  const LifeSituation({this.relationship, this.work, this.minor = false});

  /// From a profile. A recorded marriage counts as married when the status
  /// was not set. Minors (by birth date, or the teen app user's own
  /// profile) never get relationship lines and default to student.
  factory LifeSituation.of(Profile? p, {bool teenUser = false, DateTime? now}) {
    if (p == null) return LifeSituation(minor: teenUser);
    final minor = p.isMinorAt(now ?? DateTime.now()) || (p.isSelf && teenUser);
    final married = p.lifeEvents.any((e) => e.type == LifeEventType.marriage);
    return LifeSituation(
      relationship: minor ? null : (p.relationship ?? (married ? RelationshipStatus.married : null)),
      work: p.work ?? (minor ? WorkStatus.student : null),
      minor: minor,
    );
  }

  final RelationshipStatus? relationship;
  final WorkStatus? work;
  final bool minor;

  bool knows(SituationKind k) => switch (k) {
    SituationKind.relationship => relationship != null,
    SituationKind.work => work != null,
  };

  bool fits(Possibility p) => switch (p.kind) {
    SituationKind.relationship => !minor && (relationship == null || p.group.relationships!.contains(relationship)),
    SituationKind.work => work == null || p.group.works!.contains(work),
  };

  List<Possibility> filter(Iterable<Possibility> all) => all.where(fits).toList();
}

/// Looks up possibility lines, falling back to English.
class PossibilityTexts {
  const PossibilityTexts._(this.entries);
  final Map<String, List<String>> entries;

  static PossibilityTexts of(String languageCode) => PossibilityTexts._(_packs[languageCode] ?? possibilityTextsEn);

  static const _packs = <String, Map<String, List<String>>>{
    'en': possibilityTextsEn,
    'hi': possibilityTextsHi,
    'mr': possibilityTextsMr,
    'bn': possibilityTextsBn,
    'ta': possibilityTextsTa,
    'te': possibilityTextsTe,
    'kn': possibilityTextsKn,
    'ml': possibilityTextsMl,
  };

  /// Language packs, for tests.
  static Map<String, Map<String, List<String>>> get packs => _packs;

  String? line(String key, [int hash = 0]) {
    final v = entries[key] ?? possibilityTextsEn[key];
    if (v == null || v.isEmpty) return null;
    return v[hash.abs() % v.length];
  }

  List<Possibility> _lines(String prefix, List<SituationGroup> groups, [String suffix = '', int hash = 0]) => [
    for (final g in groups)
      if (line('$prefix.${g.name}$suffix', hash) case final text?) Possibility(g, text),
  ];

  static const _relationshipGroups = [SituationGroup.married, SituationGroup.partnered, SituationGroup.single];
  static const _workGroups = [
    SituationGroup.job,
    SituationGroup.business,
    SituationGroup.student,
    SituationGroup.homemaker,
    SituationGroup.retired,
    SituationGroup.seeking,
  ];
  static const _broadGroups = [
    SituationGroup.married,
    SituationGroup.unmarried,
    SituationGroup.job,
    SituationGroup.business,
    SituationGroup.student,
    SituationGroup.seeking,
    SituationGroup.home,
  ];

  static String tone(int score) => score <= 2 ? 'low' : (score == 3 ? 'mid' : 'high');

  /// Lines for one life area of a reading with the given 1-5 [score].
  List<Possibility> forArea(LifeArea area, int score, int hash) => switch (area) {
    LifeArea.love => _lines('love', _relationshipGroups, '.${tone(score)}', hash),
    LifeArea.career => _lines('career', _workGroups, '.${tone(score)}', hash),
    LifeArea.money => _lines('money', _workGroups, '.${tone(score)}', hash),
    LifeArea.health || LifeArea.mind => const [],
  };

  String? carefulFor(LifeArea area, int score, int hash) => line('careful.${area.name}.${tone(score)}', hash >> 2);

  /// Lines for a dasha period ruled by [lord].
  List<Possibility> forDasha(Planet lord) => _lines('dasha.${lord.name}', _broadGroups);
  String? dashaCareful(Planet lord) => line('dasha.${lord.name}.careful');

  List<Possibility> forManglik() => _lines('manglik', const [SituationGroup.married, SituationGroup.unmarried]);
  List<Possibility> forSadeSati() => _lines('sadesati', _broadGroups);
  String? sadeSatiCareful() => line('sadesati.careful');
  String? kaalSarpCareful() => line('kaalsarp.careful');

  /// Stable per-day variant choice for a reading.
  static int hashFor(String subjectId, String startKey, String period, LifeArea area) =>
      stableHash('poss|$subjectId|$startKey|$period|${area.name}');
}
