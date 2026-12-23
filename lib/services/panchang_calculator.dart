import '../models/panchang.dart';
import 'astronomy_engine.dart';
import 'panchang_names.dart';

class PanchangCalculator {
  PanchangCalculator(this.engine);
  final AstronomyEngine engine;

  /// Signed smallest angular difference `a - b`, in (-180, 180].
  double _d(double a, double b) {
    final x = norm360(a - b);
    return x > 180 ? x - 360 : x;
  }

  /// Bisect a chronological interval [lo, hi] that brackets an upward
  /// crossing of [boundary] by the increasing angle [v]:
  /// `_d(v(lo), boundary) < 0 <= _d(v(hi), boundary)`. Refines to a
  /// one-second bracket and returns its midpoint, so month determination
  /// uses exact instants rather than minute-rounded display times.
  DateTime _bisectCrossing(
    double Function(DateTime) v,
    double boundary,
    DateTime lo,
    DateTime hi,
  ) {
    while (hi.difference(lo).inSeconds > 1) {
      final mid = lo.add(
        Duration(microseconds: hi.difference(lo).inMicroseconds ~/ 2),
      );
      if (_d(v(mid), boundary) < 0) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    return lo.add(
      Duration(microseconds: hi.difference(lo).inMicroseconds ~/ 2),
    );
  }

  /// Bracketed scan plus bisection for the nearest upward crossing of
  /// [boundary] by the increasing angle [v], searching [step] at a time
  /// from [t] in the given direction. Only a negative-to-non-negative
  /// signed difference counts, so the antipodal sign flip 180 degrees
  /// from the boundary is never mistaken for a crossing on long scans.
  DateTime _findCrossing(
    double Function(DateTime) v,
    double boundary,
    DateTime t, {
    required bool forward,
    required Duration step,
    required int maxSteps,
  }) {
    var prev = t;
    var pf = _d(v(prev), boundary);
    if (pf == 0 && !forward) return t;
    for (var i = 1; i <= maxSteps; i++) {
      final cur = forward ? t.add(step * i) : t.subtract(step * i);
      final cf = _d(v(cur), boundary);
      if (forward && pf < 0 && cf >= 0) {
        return _bisectCrossing(v, boundary, prev, cur);
      }
      if (!forward && cf < 0 && pf >= 0) {
        return _bisectCrossing(v, boundary, cur, prev);
      }
      prev = cur;
      pf = cf;
    }
    throw StateError('Transition not bracketed');
  }

  DateTime _cross(
    double Function(DateTime) v,
    double boundary,
    DateTime t,
    bool fwd,
  ) => _findCrossing(
    v,
    boundary,
    t,
    forward: fwd,
    step: const Duration(hours: 1),
    maxSteps: 96,
  );

  PanchangLimb _limb(
    double Function(DateTime) v,
    double seg,
    List<List<String>> names,
    DateTime utc, {
    int? pada,
  }) {
    final raw = (v(utc) / seg).floor();
    final idx = raw % names.length;
    return PanchangLimb(
      index: idx,
      englishName: names[idx][0],
      teluguName: names[idx][1],
      startUtc: _cross(v, norm360(raw * seg), utc, false),
      endUtc: _cross(v, norm360((raw + 1) * seg), utc, true),
      pada: pada,
    );
  }

  double tithiAngle(DateTime t) =>
      norm360(engine.moonTropicalLongitude(t) - engine.sunTropicalLongitude(t));
  PanchangLimb tithiAt(DateTime t) => _limb(tithiAngle, 12, tithiNames, t);
  PanchangLimb karanaAt(DateTime t) => _limb(tithiAngle, 6, karanaSequence, t);
  PanchangLimb nakshatraAt(DateTime t) {
    final lon = engine.moonSiderealLongitude(t);
    return _limb(
      engine.moonSiderealLongitude,
      360 / 27,
      nakshatraNames,
      t,
      pada: ((lon % (360 / 27)) / (360 / 108)).floor() + 1,
    );
  }

  PanchangLimb yogaAt(DateTime t) => _limb(
    (x) => norm360(
      engine.sunSiderealLongitude(x) + engine.moonSiderealLongitude(x),
    ),
    360 / 27,
    yogaNames,
    t,
  );

  /// Sankranti ingresses of the sidereal Sun in (start, end), each with
  /// the sign entered (0 = Mesha ... 11 = Meena). Scans in 12-hour steps
  /// tracking the unwrapped longitude, then bisects each 30-degree
  /// boundary crossing. The month index equals the sign entered:
  /// Mesha = Chaitra, Vrishabha = Vaishakha, Mithuna = Jyeshtha,
  /// Karka = Ashadha, Simha = Shravana, Kanya = Bhadrapada,
  /// Tula = Ashvina, Vrischika = Kartika, Dhanu = Margashira,
  /// Makara = Pushya, Kumbha = Magha, Meena = Phalguna.
  List<({DateTime utc, int sign})> _sankrantiIngress(
    DateTime start,
    DateTime end,
  ) {
    const step = Duration(hours: 12);
    final ingress = <({DateTime utc, int sign})>[];
    var prevTime = start;
    var prevLon = engine.sunSiderealLongitude(start);
    var unwrapped = prevLon;
    var prevFloor = (unwrapped / 30).floor();
    var time = start;
    while (time.isBefore(end)) {
      final next = time.add(step);
      time = next.isAfter(end) ? end : next;
      final lon = engine.sunSiderealLongitude(time);
      unwrapped += _d(lon, prevLon);
      final floor = (unwrapped / 30).floor();
      for (var k = prevFloor + 1; k <= floor; k++) {
        final utc = _bisectCrossing(
          engine.sunSiderealLongitude,
          norm360(k * 30.0),
          prevTime,
          time,
        );
        if (utc.isAfter(start) && utc.isBefore(end)) {
          ingress.add((utc: utc, sign: k % 12));
        }
      }
      prevTime = time;
      prevLon = lon;
      prevFloor = floor;
    }
    return ingress;
  }

  /// Sign entered at the first Sankranti strictly after [t]; names the
  /// month following an Adhika lunation.
  int _nextIngressSign(DateTime t) {
    final ingress = _sankrantiIngress(t, t.add(const Duration(days: 90)));
    if (ingress.isEmpty) {
      throw StateError('Sankranti not bracketed');
    }
    return ingress.first.sign;
  }

  String _masaName(int index, MasaKind kind, bool telugu, bool prefix) {
    final name = masaNames[index][telugu ? 1 : 0];
    if (!prefix || kind == MasaKind.normal) return name;
    final p = kind == MasaKind.adhika ? adhikaPrefix : kshayaPrefix;
    return '${p[telugu ? 1 : 0]} $name';
  }

  /// Amanta/Purnimanta masa, Adhika/Kshaya kind, ritu and ayana for the
  /// lunation containing [utc], computed offline from AstronomyEngine
  /// longitudes only.
  ///
  /// Amanta month runs Amavasya to Amavasya (Moon-Sun elongation 0) and
  /// is named by the Sankranti inside it. No ingress means Adhika, named
  /// after the following month; two ingresses means Kshaya, named by the
  /// first ingress with the second month name skipped. Purnimanta name
  /// equals the Amanta name in Shukla Paksha and is one month ahead in
  /// Krishna Paksha. Ritu comes from the Amanta month pair. Ayana uses
  /// the sidereal convention: Makara to Mithuna Uttarayana, Karka to
  /// Dhanu Dakshinayana.
  LunarCalendar lunarAt(DateTime utc) {
    const step = Duration(hours: 12);
    // A lunation is under 30 days; 100 half-day steps brackets the
    // neighbouring Amavasya crossings on both sides with margin.
    final start = _findCrossing(
      tithiAngle,
      0,
      utc,
      forward: false,
      step: step,
      maxSteps: 100,
    );
    final end = _findCrossing(
      tithiAngle,
      0,
      utc,
      forward: true,
      step: step,
      maxSteps: 100,
    );
    final ingress = _sankrantiIngress(start, end);
    final MasaKind kind;
    final int amantaIndex;
    if (ingress.isEmpty) {
      kind = MasaKind.adhika;
      amantaIndex = _nextIngressSign(end);
    } else if (ingress.length == 1) {
      kind = MasaKind.normal;
      amantaIndex = ingress.first.sign;
    } else {
      kind = MasaKind.kshaya;
      amantaIndex = ingress.first.sign;
    }
    final shukla = tithiAngle(utc) < 180;
    final purnimantaIndex = shukla ? amantaIndex : (amantaIndex + 1) % 12;
    final rituIndex = amantaIndex ~/ 2;
    final sunSign = (engine.sunSiderealLongitude(utc) / 30).floor() % 12;
    // Makara (9), Kumbha (10), Meena (11), Mesha (0), Vrishabha (1),
    // Mithuna (2) are Uttarayana; Karka (3) to Dhanu (8) Dakshinayana.
    final uttarayana = sunSign >= 9 || sunSign <= 2;
    final ayana = ayanaNames[uttarayana ? 0 : 1];
    return LunarCalendar(
      amantaIndex: amantaIndex,
      purnimantaIndex: purnimantaIndex,
      kind: kind,
      amantaEnglish: _masaName(amantaIndex, kind, false, true),
      amantaTelugu: _masaName(amantaIndex, kind, true, true),
      purnimantaEnglish: _masaName(
        purnimantaIndex,
        kind,
        false,
        purnimantaIndex == amantaIndex,
      ),
      purnimantaTelugu: _masaName(
        purnimantaIndex,
        kind,
        true,
        purnimantaIndex == amantaIndex,
      ),
      rituIndex: rituIndex,
      rituEnglish: rituNames[rituIndex][0],
      rituTelugu: rituNames[rituIndex][1],
      isUttarayana: uttarayana,
      ayanaEnglish: ayana[0],
      ayanaTelugu: ayana[1],
      lunationStartUtc: start,
      lunationEndUtc: end,
      sankrantiIngressUtc: [for (final i in ingress) i.utc],
    );
  }

  /// Samvat era years at [sunriseUtc]. The year changes on Chaitra
  /// Shukla Pratipada: the start of the Amanta lunation containing
  /// Mesha Sankranti (normally Chaitra). Scanning back lunation by
  /// lunation to that lunation means a January date still uses the
  /// previous Samvat, an Adhika Chaitra (no ingress, so not the
  /// year-start lunation) does not increment early or twice, and no
  /// fixed Gregorian date is involved. Conventions: Chaitra-based
  /// (not Gujarati Kartika-based, not the Indian national calendar
  /// 22 March Shaka); Kali is the current/expired count as printed by
  /// Panchangas. After Chaitra Shukla Pratipada in Gregorian year Y:
  /// Vikram = Y + 57, Shaka = Y - 78, Kali = Y + 3101; before it, one
  /// less each, which the scan back to the previous Chaitra gives.
  SamvatYears samvatAt(DateTime sunriseUtc) {
    var t = sunriseUtc;
    // A year has 12 or 13 lunations; 24 steps also covers a Kshaya
    // year in which the Chaitra name is skipped, because the
    // year-start lunation is identified by its Mesha ingress, not by
    // its month name.
    for (var i = 0; i < 24; i++) {
      final lunar = lunarAt(t);
      final containsMesha = lunar.sankrantiIngressUtc.any((ingress) {
        final after = ingress.add(const Duration(minutes: 30));
        return (engine.sunSiderealLongitude(after) / 30).floor() % 12 == 0;
      });
      if (containsMesha) {
        // Mesha Sankranti falls in April, so the lunation start's UTC
        // year is its local Gregorian year in every time zone.
        final base = lunar.lunationStartUtc.year;
        return SamvatYears(
          vikram: base + 57,
          shaka: base - 78,
          kali: base + 3101,
          baseGregorianYear: base,
        );
      }
      t = lunar.lunationStartUtc.subtract(const Duration(hours: 1));
    }
    throw StateError('Chaitra lunation not bracketed');
  }

  /// First event from [nextEvent] inside the Hindu day
  /// [sunriseUtc, nextSunriseUtc), or null if none occurs there.
  /// [nextEvent] returns the next event strictly after its argument
  /// (Swiss Ephemeris rise/transit behaviour), or null.
  ///
  /// Day convention for moonrise/moonset: sunrise-to-sunrise (the
  /// Hindu day), NOT midnight-to-midnight. An event before sunrise
  /// belongs to the previous Hindu day even when it falls on the
  /// selected civil date, and an event after midnight but before
  /// next sunrise belongs to this Hindu day and is labelled with
  /// its civil date when displayed. Some Hindu days therefore have
  /// no moonrise or no moonset at all; that is shown as a localized
  /// none indicator, never a fabricated time.
  DateTime? _eventInHinduDay(
    DateTime? Function(DateTime searchFromUtc) nextEvent,
    DateTime sunriseUtc,
    DateTime nextSunriseUtc,
  ) {
    var searchFrom = sunriseUtc.subtract(const Duration(minutes: 1));
    for (var i = 0; i < 4; i++) {
      final event = nextEvent(searchFrom);
      if (event == null) return null;
      if (event.isBefore(sunriseUtc)) {
        searchFrom = event.add(const Duration(minutes: 1));
        continue;
      }
      return event.isBefore(nextSunriseUtc) ? event : null;
    }
    return null;
  }

  /// Moonrise inside the Hindu day starting at [sunriseUtc], or null
  /// when no moonrise occurs before [nextSunriseUtc]. Sunrise-to-
  /// sunrise convention (see [_eventInHinduDay]), not midnight-to-
  /// midnight. No fabricated fallback time is ever substituted.
  DateTime? moonriseInHinduDay({
    required DateTime sunriseUtc,
    required DateTime nextSunriseUtc,
    required double latitude,
    required double longitude,
  }) => _eventInHinduDay(
    (from) => engine.moonriseUtc(from, latitude, longitude),
    sunriseUtc,
    nextSunriseUtc,
  );

  /// Moonset inside the Hindu day starting at [sunriseUtc], or null
  /// when no moonset occurs before [nextSunriseUtc].
  /// Sunrise-to-sunrise convention (see [_eventInHinduDay]), not
  /// midnight-to-midnight.
  DateTime? moonsetInHinduDay({
    required DateTime sunriseUtc,
    required DateTime nextSunriseUtc,
    required double latitude,
    required double longitude,
  }) => _eventInHinduDay(
    (from) => engine.moonsetUtc(from, latitude, longitude),
    sunriseUtc,
    nextSunriseUtc,
  );

  /// Durmuhurta windows for the Hindu day: day muhurta is daylight/15
  /// from sunrise, night muhurta is night/15 from sunset, and the
  /// weekday of the Hindu day selects the parts (see
  /// [durmuhurtaParts]). Saturday's adjacent parts stay two rows.
  List<PanchangWindow> durmuhurtaWindows({
    required DateTime sunriseUtc,
    required DateTime sunsetUtc,
    required DateTime nextSunriseUtc,
    required int localWeekday,
  }) {
    PanchangWindow part(DateTime start, DateTime end, int n) {
      final span = end.difference(start);
      return PanchangWindow(
        id: 'durmuhurta',
        englishName: 'Durmuhurta',
        teluguName: 'దుర్ముహూర్తం',
        startUtc: start.add(
          Duration(microseconds: (span.inMicroseconds * (n - 1) / 15).round()),
        ),
        endUtc: start.add(
          Duration(microseconds: (span.inMicroseconds * n / 15).round()),
        ),
      );
    }

    final windows = [
      for (final p in durmuhurtaParts[localWeekday]!)
        p.night
            ? part(sunsetUtc, nextSunriseUtc, p.part)
            : part(sunriseUtc, sunsetUtc, p.part),
    ]..sort((a, b) => a.startUtc.compareTo(b.startUtc));
    return windows;
  }

  /// Amrit Kalam and Varjyam windows beginning inside the Hindu day
  /// [sunriseUtc, nextSunriseUtc). Every nakshatra intersecting the
  /// Hindu day is considered, not only the sunrise nakshatra, so
  /// windows after a nakshatra change are not missed. Each nakshatra
  /// is 60 ghatis scaled to its real duration (Moon entry to exit);
  /// each window is 4 ghatis from its starting ghati in
  /// [amritVarjyamGhatis] (Mula has two Varjyam windows). A window may
  /// end after next sunrise; it is still shown if it begins inside.
  ({List<PanchangWindow> amrit, List<PanchangWindow> varjyam})
  nakshatraWindows({
    required DateTime sunriseUtc,
    required DateTime nextSunriseUtc,
  }) {
    final amrit = <PanchangWindow>[];
    final varjyam = <PanchangWindow>[];
    var nakshatra = nakshatraAt(sunriseUtc);
    while (nakshatra.startUtc.isBefore(nextSunriseUtc)) {
      final duration = nakshatra.endUtc.difference(nakshatra.startUtc);
      PanchangWindow window(String id, String en, String te, int ghati) {
        final start = nakshatra.startUtc.add(
          Duration(
            microseconds: (duration.inMicroseconds * ghati / 60).round(),
          ),
        );
        return PanchangWindow(
          id: id,
          englishName: en,
          teluguName: te,
          startUtc: start,
          endUtc: start.add(
            Duration(microseconds: (duration.inMicroseconds * 4 / 60).round()),
          ),
          nakshatraIndex: nakshatra.index,
        );
      }

      bool beginsInside(PanchangWindow w) =>
          !w.startUtc.isBefore(sunriseUtc) &&
          w.startUtc.isBefore(nextSunriseUtc);
      final ghatis = amritVarjyamGhatis[nakshatra.index];
      final amritWindow = window(
        'amrit',
        'Amrit Kalam',
        'అమృత కాలం',
        ghatis.amrit,
      );
      if (beginsInside(amritWindow)) amrit.add(amritWindow);
      for (final ghati in ghatis.varjyam) {
        final varjyamWindow = window('varjyam', 'Varjyam', 'వర్జ్యం', ghati);
        if (beginsInside(varjyamWindow)) varjyam.add(varjyamWindow);
      }
      if (!nakshatra.endUtc.isBefore(nextSunriseUtc)) break;
      nakshatra = nakshatraAt(nakshatra.endUtc.add(const Duration(minutes: 1)));
    }
    amrit.sort((a, b) => a.startUtc.compareTo(b.startUtc));
    varjyam.sort((a, b) => a.startUtc.compareTo(b.startUtc));
    return (amrit: amrit, varjyam: varjyam);
  }

  PanchangDay atSunrise({
    required DateTime sunriseUtc,
    required DateTime sunsetUtc,
    required DateTime nextSunriseUtc,
    required double latitude,
    required double longitude,
    required int localWeekday,
  }) {
    final ti = tithiAt(sunriseUtc);
    final sh = ti.index < 15;
    final windows = nakshatraWindows(
      sunriseUtc: sunriseUtc,
      nextSunriseUtc: nextSunriseUtc,
    );
    return PanchangDay(
      sunriseUtc: sunriseUtc,
      tithi: ti,
      nakshatra: nakshatraAt(sunriseUtc),
      yoga: yogaAt(sunriseUtc),
      karana: karanaAt(sunriseUtc),
      varaEnglish: varaNames[localWeekday % 7][0],
      varaTelugu: varaNames[localWeekday % 7][1],
      pakshaEnglish: sh ? 'Shukla Paksha' : 'Krishna Paksha',
      pakshaTelugu: sh ? 'శుక్ల పక్షం' : 'కృష్ణ పక్షం',
      ayanamsa: engine.ayanamsa(sunriseUtc),
      lunar: lunarAt(sunriseUtc),
      samvat: samvatAt(sunriseUtc),
      moonriseUtc: moonriseInHinduDay(
        sunriseUtc: sunriseUtc,
        nextSunriseUtc: nextSunriseUtc,
        latitude: latitude,
        longitude: longitude,
      ),
      moonsetUtc: moonsetInHinduDay(
        sunriseUtc: sunriseUtc,
        nextSunriseUtc: nextSunriseUtc,
        latitude: latitude,
        longitude: longitude,
      ),
      amritKalam: windows.amrit,
      durmuhurta: durmuhurtaWindows(
        sunriseUtc: sunriseUtc,
        sunsetUtc: sunsetUtc,
        nextSunriseUtc: nextSunriseUtc,
        localWeekday: localWeekday,
      ),
      varjyam: windows.varjyam,
    );
  }
}
