import '../constants.dart';
import 'matching.dart';

/// How well one porutham agrees.
enum PoruthamLevel { match, partial, none }

/// One classical exception the texts allow, and whether it applies here.
class PoruthamException {
  const PoruthamException(this.id, this.applies);

  /// 'lordsFriendly', 'starCountOver14' or 'sameSign'.
  final String id;
  final bool applies;
}

/// One of the ten poruthams for a couple.
///
/// [reason] names the rule that decided the result; [n] is the star or sign
/// count used (from the bride's to the groom's), and [a]/[b] are the bride's
/// and groom's values for the rule (a gana, yoni, rajju, sign, planet or
/// nakshatra index, depending on [id]).
class PoruthamResult {
  const PoruthamResult({
    required this.id,
    required this.level,
    required this.reason,
    this.n = 0,
    this.a = 0,
    this.b = 0,
    this.exceptions = const [],
  });

  /// 'dina', 'gana', 'mahendra', 'streeDeergha', 'yoni', 'rasi',
  /// 'rasiAdhipati', 'vasya', 'rajju', 'vedha'.
  final String id;
  final PoruthamLevel level;
  final String reason;
  final int n;
  final int a;
  final int b;
  final List<PoruthamException> exceptions;

  /// Rajju and Vedha are the two the tradition weighs most.
  bool get isKey => id == 'rajju' || id == 'vedha';
}

class PoruthamMatch {
  const PoruthamMatch(this.items);
  final List<PoruthamResult> items;

  /// Agreeing poruthams, a partial one counting as half.
  double get score => items.fold(0.0, (s, p) => s + _points(p.level));

  int get matches => items.where((p) => p.level == PoruthamLevel.match).length;
  int get partials => items.where((p) => p.level == PoruthamLevel.partial).length;

  PoruthamResult byId(String id) => items.firstWhere((p) => p.id == id);

  /// Both of the two key poruthams agree.
  bool get keyOk => items.where((p) => p.isKey).every((p) => p.level != PoruthamLevel.none);

  static double _points(PoruthamLevel l) => switch (l) {
    PoruthamLevel.match => 1,
    PoruthamLevel.partial => 0.5,
    PoruthamLevel.none => 0,
  };
}

/// The ten poruthams (Dasa Porutham) of South Indian marriage matching.
///
/// Counts run from the bride's nakshatra (or Moon sign) to the groom's, the
/// bride's counted as 1. Tables follow the common Tamil rules as published
/// by Tamil almanacs and summarised by findyourfate.com, hindutone.com and
/// AstroVed (vasya table). Where the rules vary between families and
/// almanacs, the stricter common reading is used and the variation is
/// reported as a partial result or an exception.
class Porutham {
  Porutham._();

  /// Dina: star counts that agree. The mod-9 rule minus the 22nd
  /// (Vainasika) and the 27th star.
  static const dinaGood = {2, 4, 6, 8, 9, 11, 13, 15, 18, 20, 24, 26};

  /// Same birth star: these agree fully...
  static const sameStarGood = {3, 5, 9, 12, 15, 20, 21, 26};

  /// ...and these agree as a second choice. The rest do not agree.
  static const sameStarPartial = {0, 2, 4, 6, 7, 11, 13, 19};

  static const mahendraGood = {4, 7, 10, 13, 16, 19, 22, 25};

  /// Rajju groups: 0 Pada (feet), 1 Kati (waist), 2 Nabhi (navel),
  /// 3 Kantha (neck), 4 Siro (head).
  static const rajjuOf = [0, 1, 2, 3, 4, 3, 2, 1, 0, 0, 1, 2, 3, 4, 3, 2, 1, 0, 0, 1, 2, 3, 4, 3, 2, 1, 0];

  /// Vedha pairs of nakshatras (0 = Ashwini). Mrigashira, Chitra and
  /// Dhanishta are all mutually in vedha.
  static const vedhaPairs = [
    (0, 17), (1, 16), (2, 15), (3, 14), (5, 21), (6, 20), (7, 19), (8, 18), //
    (9, 26), (10, 25), (11, 24), (12, 23), (4, 13), (4, 22), (13, 22),
  ];

  /// Vasya: for the bride's Moon sign, the groom's signs that agree.
  static const vasya = {
    Sign.aries: [Sign.leo, Sign.scorpio],
    Sign.taurus: [Sign.cancer, Sign.libra],
    Sign.gemini: [Sign.virgo],
    Sign.cancer: [Sign.scorpio, Sign.sagittarius],
    Sign.leo: [Sign.libra],
    Sign.virgo: [Sign.gemini, Sign.pisces],
    Sign.libra: [Sign.capricorn],
    Sign.scorpio: [Sign.cancer, Sign.virgo],
    Sign.sagittarius: [Sign.pisces],
    Sign.capricorn: [Sign.aquarius, Sign.aries],
    Sign.aquarius: [Sign.aries],
    Sign.pisces: [Sign.capricorn],
  };

  /// Star count from the bride's nakshatra to the groom's (1..27).
  static int starCount(MatchInput bride, MatchInput groom) =>
      ((groom.nakshatra.index - bride.nakshatra.index) % 27) + 1;

  static bool isVedha(int a, int b) => vedhaPairs.any((p) => (p.$1 == a && p.$2 == b) || (p.$1 == b && p.$2 == a));

  /// Moon-sign lords are the same planet or natural friends both ways.
  static bool lordsFriendly(Planet a, Planet b) =>
      a == b || (Dignity.naturalRelation(a, b) == 1 && Dignity.naturalRelation(b, a) == 1);

  static PoruthamMatch match({required MatchInput groom, required MatchInput bride}) {
    final n = starCount(bride, groom);
    final bStar = bride.nakshatra.index, gStar = groom.nakshatra.index;
    final bl = bride.sign.lord, gl = groom.sign.lord;
    final friendly = lordsFriendly(bl, gl);
    return PoruthamMatch([
      _dina(n, bStar),
      _gana(bride, groom, n, friendly),
      PoruthamResult(
        id: 'mahendra',
        level: mahendraGood.contains(n) ? PoruthamLevel.match : PoruthamLevel.none,
        reason: mahendraGood.contains(n) ? 'mahendraGood' : 'mahendraBad',
        n: n,
      ),
      _streeDeergha(n),
      _yoni(bStar, gStar, friendly),
      _rasi(bride.sign, groom.sign, friendly),
      _rasiAdhipati(bl, gl),
      _vasya(bride.sign, groom.sign),
      _rajju(bride, groom, friendly),
      PoruthamResult(
        id: 'vedha',
        level: isVedha(bStar, gStar) ? PoruthamLevel.none : PoruthamLevel.match,
        reason: isVedha(bStar, gStar) ? 'vedhaPair' : 'vedhaNone',
        a: bStar,
        b: gStar,
      ),
    ]);
  }

  static PoruthamResult _dina(int n, int star) {
    if (n == 1) {
      final level = sameStarGood.contains(star)
          ? PoruthamLevel.match
          : (sameStarPartial.contains(star) ? PoruthamLevel.partial : PoruthamLevel.none);
      return PoruthamResult(id: 'dina', level: level, reason: 'dinaSameStar', n: n, a: star, b: star);
    }
    final ok = dinaGood.contains(n);
    return PoruthamResult(
      id: 'dina',
      level: ok ? PoruthamLevel.match : PoruthamLevel.none,
      reason: ok ? 'dinaGood' : 'dinaBad',
      n: n,
    );
  }

  /// Same gana agrees (two Rakshasa only partly); Deva with Manushya agrees
  /// partly; Rakshasa with Deva or Manushya does not.
  static PoruthamResult _gana(MatchInput bride, MatchInput groom, int n, bool friendly) {
    final bg = Ashtakoot.gana(bride.nakshatra), gg = Ashtakoot.gana(groom.nakshatra);
    final PoruthamLevel level;
    final String reason;
    if (bg == gg) {
      level = bg == 2 ? PoruthamLevel.partial : PoruthamLevel.match;
      reason = bg == 2 ? 'ganaBothRakshasa' : 'ganaSame';
    } else if (bg != 2 && gg != 2) {
      level = PoruthamLevel.partial;
      reason = 'ganaDevaManushya';
    } else {
      level = PoruthamLevel.none;
      reason = 'ganaRakshasa';
    }
    return PoruthamResult(
      id: 'gana',
      level: level,
      reason: reason,
      n: n,
      a: bg,
      b: gg,
      exceptions: level == PoruthamLevel.none
          ? [
              PoruthamException('lordsFriendly', friendly),
              // A Rakshasa bride with a Manushya groom is accepted by many
              // when the groom's star is more than 14 from hers.
              PoruthamException('starCountOver14', bg == 2 && gg == 1 && n > 14),
            ]
          : const [],
    );
  }

  static PoruthamResult _streeDeergha(int n) {
    final level = n > 13 ? PoruthamLevel.match : (n > 9 ? PoruthamLevel.partial : PoruthamLevel.none);
    return PoruthamResult(
      id: 'streeDeergha',
      level: level,
      reason: switch (level) {
        PoruthamLevel.match => 'streeGood',
        PoruthamLevel.partial => 'streePartial',
        PoruthamLevel.none => 'streeBad',
      },
      n: n,
    );
  }

  /// The seven enemy pairs (horse–buffalo, elephant–lion, sheep–monkey,
  /// serpent–mongoose, dog–deer, cat–rat, cow–tiger) do not agree.
  static PoruthamResult _yoni(int bStar, int gStar, bool friendly) {
    final by = Ashtakoot.yoniOfNakshatra[bStar], gy = Ashtakoot.yoniOfNakshatra[gStar];
    final enemy = enemyYoni(by, gy);
    return PoruthamResult(
      id: 'yoni',
      level: enemy ? PoruthamLevel.none : PoruthamLevel.match,
      reason: enemy ? 'yoniEnemy' : (by == gy ? 'yoniSame' : 'yoniOk'),
      a: by,
      b: gy,
      exceptions: enemy ? [PoruthamException('lordsFriendly', friendly)] : const [],
    );
  }

  static bool enemyYoni(int a, int b) => const {
    (0, 8), (1, 13), (2, 11), (3, 12), (4, 10), (5, 6), (7, 9), //
  }.any((p) => (p.$1 == a && p.$2 == b) || (p.$1 == b && p.$2 == a));

  /// Sign count from the bride's Moon sign to the groom's: same sign, the
  /// 7th and 9th to 11th agree; 3rd to 5th partly; 2nd, 6th, 8th and 12th
  /// (the 2/12 and 6/8 relations) do not. The 7th does not agree for the
  /// Cancer–Capricorn and Leo–Aquarius pairs, whose lords are enemies.
  static PoruthamResult _rasi(Sign bride, Sign groom, bool friendly) {
    final n = bride.countTo(groom);
    final badSeventh = n == 7 && {Sign.cancer, Sign.capricorn, Sign.leo, Sign.aquarius}.contains(bride);
    final PoruthamLevel level;
    final String reason;
    if (n == 1) {
      (level, reason) = (PoruthamLevel.match, 'rasiSame');
    } else if (n == 7) {
      (level, reason) = badSeventh ? (PoruthamLevel.none, 'rasiSeventhBad') : (PoruthamLevel.match, 'rasiSeventh');
    } else if (const {9, 10, 11}.contains(n)) {
      (level, reason) = (PoruthamLevel.match, 'rasiGood');
    } else if (const {3, 4, 5}.contains(n)) {
      (level, reason) = (PoruthamLevel.partial, 'rasiPartial');
    } else {
      (level, reason) = (PoruthamLevel.none, n == 6 || n == 8 ? 'rasiSixEight' : 'rasiTwoTwelve');
    }
    return PoruthamResult(
      id: 'rasi',
      level: level,
      reason: reason,
      n: n,
      a: bride.index,
      b: groom.index,
      exceptions: level == PoruthamLevel.none && !badSeventh
          ? [PoruthamException('lordsFriendly', friendly)]
          : const [],
    );
  }

  /// Moon-sign lords: same planet or friends both ways agree; an enemy
  /// either way with no friendship back does not; the rest agree partly.
  static PoruthamResult _rasiAdhipati(Planet bride, Planet groom) {
    final r1 = Dignity.naturalRelation(bride, groom), r2 = Dignity.naturalRelation(groom, bride);
    final PoruthamLevel level;
    final String reason;
    if (bride == groom) {
      (level, reason) = (PoruthamLevel.match, 'lordSame');
    } else if (r1 == 1 && r2 == 1) {
      (level, reason) = (PoruthamLevel.match, 'lordFriends');
    } else if ((r1 == -1 || r2 == -1) && r1 + r2 < 1) {
      (level, reason) = (PoruthamLevel.none, 'lordEnemies');
    } else {
      (level, reason) = (PoruthamLevel.partial, 'lordNeutral');
    }
    return PoruthamResult(id: 'rasiAdhipati', level: level, reason: reason, a: bride.index, b: groom.index);
  }

  static PoruthamResult _vasya(Sign bride, Sign groom) {
    final forward = vasya[bride]!.contains(groom);
    final back = vasya[groom]!.contains(bride);
    return PoruthamResult(
      id: 'vasya',
      level: forward ? PoruthamLevel.match : (back ? PoruthamLevel.partial : PoruthamLevel.none),
      reason: forward ? 'vasyaGood' : (back ? 'vasyaReverse' : 'vasyaNone'),
      a: bride.index,
      b: groom.index,
    );
  }

  static PoruthamResult _rajju(MatchInput bride, MatchInput groom, bool friendly) {
    final br = rajjuOf[bride.nakshatra.index], gr = rajjuOf[groom.nakshatra.index];
    final same = br == gr;
    return PoruthamResult(
      id: 'rajju',
      level: same ? PoruthamLevel.none : PoruthamLevel.match,
      reason: same ? 'rajjuSame' : 'rajjuDifferent',
      a: br,
      b: gr,
      exceptions: same
          ? [
              PoruthamException('sameSign', bride.sign == groom.sign && bride.nakshatra.index != groom.nakshatra.index),
              PoruthamException('lordsFriendly', friendly),
            ]
          : const [],
    );
  }
}
