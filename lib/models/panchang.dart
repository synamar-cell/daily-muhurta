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
}
