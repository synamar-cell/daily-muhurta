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

  PanchangDay atSunrise({
    required DateTime sunriseUtc,
    required int localWeekday,
  }) {
    final ti = tithiAt(sunriseUtc);
    final sh = ti.index < 15;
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
    );
  }
}
