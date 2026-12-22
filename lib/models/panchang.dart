class PanchangLimb {
  const PanchangLimb({
    required this.index,
    required this.englishName,
    required this.teluguName,
    required this.startUtc,
    required this.endUtc,
    this.pada,
  });
  final int index;
  final String englishName;
  final String teluguName;
  final DateTime startUtc;
  final DateTime endUtc;
  final int? pada;
}

/// How the Amanta lunation relates to Sankranti (sidereal solar ingress):
/// [normal] contains exactly one ingress, [adhika] contains none and is
/// named after the following month, [kshaya] contains two ingresses and
/// one month name is skipped that year.
enum MasaKind { normal, adhika, kshaya }

/// Lunar-calendar (masa/ritu/ayana) values for the lunation containing a
/// given instant. Month indices are 0-based into `masaNames`
/// (0 = Chaitra ... 11 = Phalguna) and equal the sidereal sign entered at
/// the naming Sankranti. Names already carry any Adhika/Kshaya prefix.
class LunarCalendar {
  const LunarCalendar({
    required this.amantaIndex,
    required this.purnimantaIndex,
    required this.kind,
    required this.amantaEnglish,
    required this.amantaTelugu,
    required this.purnimantaEnglish,
    required this.purnimantaTelugu,
    required this.rituIndex,
    required this.rituEnglish,
    required this.rituTelugu,
    required this.isUttarayana,
    required this.ayanaEnglish,
    required this.ayanaTelugu,
    required this.lunationStartUtc,
    required this.lunationEndUtc,
    required this.sankrantiIngressUtc,
  });

  final int amantaIndex;
  final int purnimantaIndex;
  final MasaKind kind;
  final String amantaEnglish;
  final String amantaTelugu;
  final String purnimantaEnglish;
  final String purnimantaTelugu;

  /// 0-based into `rituNames` (0 = Vasanta ... 5 = Shishira), derived
  /// from the Amanta month pair.
  final int rituIndex;
  final String rituEnglish;
  final String rituTelugu;

  /// Sidereal convention: Makara through Mithuna is Uttarayana, Karka
  /// through Dhanu is Dakshinayana.
  final bool isUttarayana;
  final String ayanaEnglish;
  final String ayanaTelugu;

  /// Exact Amavasya instants bounding the Amanta lunation (UTC).
  final DateTime lunationStartUtc;
  final DateTime lunationEndUtc;

  /// Exact Sankranti instants strictly inside the lunation (UTC):
  /// empty for Adhika, two entries for Kshaya, otherwise one.
  final List<DateTime> sankrantiIngressUtc;
}

class PanchangDay {
  const PanchangDay({
    required this.sunriseUtc,
    required this.tithi,
    required this.nakshatra,
    required this.yoga,
    required this.karana,
    required this.varaEnglish,
    required this.varaTelugu,
    required this.pakshaEnglish,
    required this.pakshaTelugu,
    required this.ayanamsa,
    required this.lunar,
  });
  final DateTime sunriseUtc;
  final PanchangLimb tithi;
  final PanchangLimb nakshatra;
  final PanchangLimb yoga;
  final PanchangLimb karana;
  final String varaEnglish;
  final String varaTelugu;
  final String pakshaEnglish;
  final String pakshaTelugu;
  final double ayanamsa;
  final LunarCalendar lunar;
}
