import '../chart.dart';
import '../constants.dart';
import 'dasha.dart';

/// One malefic counted for Papasamya.
class PapaPoint {
  const PapaPoint(this.planet, this.from, this.house, this.points);
  final Planet planet;

  /// 'lagna', 'moon' or 'venus': the point the house is counted from.
  final String from;

  /// 1, 2, 4, 7, 8 or 12.
  final int house;
  final double points;
}

class PapaSide {
  const PapaSide(this.points);
  final List<PapaPoint> points;
  double get total => points.fold(0.0, (s, p) => s + p.points);
}

class PapasamyaResult {
  const PapasamyaResult({required this.groom, required this.bride, required this.withLagna});
  final PapaSide groom;
  final PapaSide bride;

  /// False when either birth time is unknown: the Lagna is then left out for
  /// both, so the two totals stay comparable.
  final bool withLagna;

  /// The traditional rule: the groom's total should equal or exceed the
  /// bride's.
  bool get balanced => groom.total >= bride.total;
}

/// Papasamya (Papa Samyam): the malefic "weight" of both charts compared.
///
/// Weighting used here (one common South Indian convention, also used in
/// PyJHora's reference weights): each of Mars, Saturn, the Sun, Rahu and
/// Ketu in the 1st, 2nd, 4th, 7th, 8th or 12th house counts 1 point from the
/// Lagna, 1/2 from the Moon and 1/4 from Venus. Houses are whole signs.
/// Other almanacs weight houses or planets differently (for example Mars or
/// the 7th and 8th houses more heavily).
class Papasamya {
  Papasamya._();

  static const malefics = [Planet.mars, Planet.saturn, Planet.sun, Planet.rahu, Planet.ketu];
  static const houses = {1, 2, 4, 7, 8, 12};
  static const weights = {'lagna': 1.0, 'moon': 0.5, 'venus': 0.25};

  static PapaSide side(Chart c, {required bool withLagna}) {
    final refs = <String, Sign>{
      if (withLagna && c.ascendantSign != null) 'lagna': c.ascendantSign!,
      'moon': c.moon.sign,
      'venus': c[Planet.venus].sign,
    };
    return PapaSide([
      for (final r in refs.entries)
        for (final p in malefics)
          if (houses.contains(r.value.countTo(c[p].sign)))
            PapaPoint(p, r.key, r.value.countTo(c[p].sign), weights[r.key]!),
    ]);
  }

  static PapasamyaResult compare({required Chart groom, required Chart bride}) {
    final withLagna = groom.hasHouses && bride.hasHouses;
    return PapasamyaResult(
      groom: side(groom, withLagna: withLagna),
      bride: side(bride, withLagna: withLagna),
      withLagna: withLagna,
    );
  }
}

/// A Mahadasha change: one period ends and the next begins.
class DashaChange {
  const DashaChange(this.at, this.from, this.to);
  final DateTime at;
  final Planet from;
  final Planet to;
}

class DashaSandhiResult {
  const DashaSandhiResult({required this.groomChanges, required this.brideChanges, required this.close});

  /// Upcoming Mahadasha changes of each person.
  final List<DashaChange> groomChanges;
  final List<DashaChange> brideChanges;

  /// Pairs of changes (groom, bride) that fall within [DashaSandhi.window]
  /// of each other.
  final List<(DashaChange, DashaChange)> close;

  bool get flagged => close.isNotEmpty;
}

/// Dasha Sandhi: both people change Vimshottari Mahadasha at about the same
/// time. Tradition treats a shared "junction" of periods as a time of
/// change worth noting; it is not a bar to marriage.
class DashaSandhi {
  DashaSandhi._();

  /// "Within about a year".
  static const window = Duration(days: 365);

  /// How far ahead changes are compared.
  static const years = 40;

  static List<DashaChange> changes(DateTime birthUtc, double moonLongitude, DateTime from, DateTime to) {
    final m = Vimshottari().mahadashas(birthUtc, moonLongitude);
    return [
      for (var i = 1; i < m.length; i++)
        if (!m[i].start.isBefore(from) && m[i].start.isBefore(to)) DashaChange(m[i].start, m[i - 1].lord, m[i].lord),
    ];
  }

  static DashaSandhiResult check({
    required DateTime groomBirthUtc,
    required double groomMoon,
    required DateTime brideBirthUtc,
    required double brideMoon,
    required DateTime now,
  }) {
    final to = now.add(const Duration(days: 365 * years));
    final g = changes(groomBirthUtc, groomMoon, now, to);
    final b = changes(brideBirthUtc, brideMoon, now, to);
    return DashaSandhiResult(
      groomChanges: g,
      brideChanges: b,
      close: [
        for (final x in g)
          for (final y in b)
            if (x.at.difference(y.at).abs() <= window) (x, y),
      ],
    );
  }
}
