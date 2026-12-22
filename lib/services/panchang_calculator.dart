import '../models/panchang.dart';
import 'astronomy_engine.dart';
import 'panchang_names.dart';

class PanchangCalculator {
  PanchangCalculator(this.engine);
  final AstronomyEngine engine;
  double _d(double a, double b) {
    final x = norm360(a - b);
    return x > 180 ? x - 360 : x;
  }

  DateTime _cross(
    double Function(DateTime) v,
    double boundary,
    DateTime t,
    bool fwd,
  ) {
    var prev = t;
    var pf = _d(v(prev), boundary);
    for (var h = 1; h <= 96; h++) {
      final cur = fwd
          ? t.add(Duration(hours: h))
          : t.subtract(Duration(hours: h));
      final cf = _d(v(cur), boundary);
      if (cf == 0) return cur;
      if ((pf < 0) != (cf < 0)) {
        var lo = fwd ? prev : cur;
        var hi = fwd ? cur : prev;
        var flo = _d(v(lo), boundary);
        while (hi.difference(lo).inSeconds > 1) {
          final mid = lo.add(
            Duration(microseconds: hi.difference(lo).inMicroseconds ~/ 2),
          );
          final fm = _d(v(mid), boundary);
          if ((flo < 0) == (fm < 0)) {
            lo = mid;
            flo = fm;
          } else {
            hi = mid;
          }
        }
        return lo;
      }
      prev = cur;
      pf = cf;
    }
    throw StateError('Transition not bracketed');
  }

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
    );
  }
}
