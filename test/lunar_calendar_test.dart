import 'package:flutter_test/flutter_test.dart';
import 'package:daily_muhurta/models/panchang.dart';
import 'package:daily_muhurta/services/astronomy_engine.dart';
import 'package:daily_muhurta/services/panchang_calculator.dart';
import 'package:daily_muhurta/services/panchang_names.dart';

/// Fake linear AstronomyEngine: Sun and Moon longitudes advance at fixed
/// rates from fixed offsets at an arbitrary epoch, ayanamsa zero, so
/// sidereal equals tropical. No real Panchang dates are hardcoded; every
/// case is synthetic geometry.
class LinearFake extends AstronomyEngine {
  LinearFake({
    required this.sun0,
    required this.elongation0,
    this.sunRatePerDay = 1,
    this.elongationRatePerDay = 12,
  });

  static final epoch = DateTime.utc(2000);

  /// Sidereal (= tropical, ayanamsa 0) Sun longitude at [epoch].
  final double sun0;

  /// Moon-Sun elongation at [epoch].
  final double elongation0;
  final double sunRatePerDay;
  final double elongationRatePerDay;

  double _days(DateTime t) =>
      t.difference(epoch).inMicroseconds / Duration.microsecondsPerDay;

  @override
  Future<void> initialize() async {}
  @override
  void dispose() {}
  @override
  double sunTropicalLongitude(DateTime t) =>
      norm360(sun0 + sunRatePerDay * _days(t));
  @override
  double moonTropicalLongitude(DateTime t) => norm360(
    sun0 + elongation0 + (sunRatePerDay + elongationRatePerDay) * _days(t),
  );
  @override
  double ayanamsa(DateTime t) => 0;
  @override
  DateTime? sunriseUtc(DateTime s, double a, double b) => s;
  @override
  DateTime? sunsetUtc(DateTime s, double a, double b) => s;
  @override
  DateTime? moonriseUtc(DateTime s, double a, double b) => s;
  @override
  DateTime? moonsetUtc(DateTime s, double a, double b) => s;
}

LunarCalendar lunarAtEpoch(LinearFake fake) =>
    PanchangCalculator(fake).lunarAt(LinearFake.epoch);

void main() {
  test('name tables', () {
    expect(masaNames.length, 12);
    expect(rituNames.length, 6);
    expect(ayanaNames.length, 2);
  });

  test('normal month naming by Sankranti inside the lunation', () {
    // Sun at 235 (Vrischika), Shukla elongation 10, Sun 1 deg/day,
    // lunation 30 days: the only ingress inside is Dhanu (240), so the
    // Amanta month is Margashira (index 8), Ritu Hemanta, and Vrischika
    // is Dakshinayana. Purnimanta equals Amanta in Shukla Paksha.
    final lunar = lunarAtEpoch(LinearFake(sun0: 235, elongation0: 10));
    expect(lunar.kind, MasaKind.normal);
    expect(lunar.sankrantiIngressUtc.length, 1);
    expect(lunar.amantaIndex, 8);
    expect(lunar.amantaEnglish, 'Margashira');
    expect(lunar.amantaTelugu, 'మార్గశిరం');
    expect(lunar.purnimantaIndex, 8);
    expect(lunar.purnimantaEnglish, 'Margashira');
    expect(lunar.rituEnglish, 'Hemanta');
    expect(lunar.rituTelugu, 'హేమంత');
    expect(lunar.isUttarayana, isFalse);
    expect(lunar.ayanaEnglish, 'Dakshinayana');
    expect(lunar.ayanaTelugu, 'దక్షిణాయనం');
    expect(lunar.lunationStartUtc.isBefore(LinearFake.epoch), isTrue);
    expect(lunar.lunationEndUtc.isAfter(LinearFake.epoch), isTrue);
    expect(
      lunar.sankrantiIngressUtc.single.isAfter(lunar.lunationStartUtc) &&
          lunar.sankrantiIngressUtc.single.isBefore(lunar.lunationEndUtc),
      isTrue,
    );
  });

  test('Krishna Paksha Purnimanta name is one month ahead', () {
    // Same geometry as above but elongation 200 (Krishna Paksha): the
    // lunation still contains only the Dhanu ingress, so Amanta stays
    // Margashira while Purnimanta advances to Pushya. Ritu still comes
    // from the Amanta month.
    final lunar = lunarAtEpoch(LinearFake(sun0: 235, elongation0: 200));
    expect(lunar.kind, MasaKind.normal);
    expect(lunar.amantaEnglish, 'Margashira');
    expect(lunar.purnimantaIndex, 9);
    expect(lunar.purnimantaEnglish, 'Pushya');
    expect(lunar.purnimantaTelugu, 'పుష్యం');
    expect(lunar.rituEnglish, 'Hemanta');
  });

  test('synthetic Adhika: no ingress, named after following month', () {
    // Slow Sun (0.5 deg/day) moves 15 degrees in the 30-day lunation,
    // from about 244.6 to 259.6 sidereal: no Sankranti inside. The next
    // ingress is Makara (270), so this is Adhika Pushya.
    final lunar = lunarAtEpoch(
      LinearFake(sun0: 245, elongation0: 10, sunRatePerDay: 0.5),
    );
    expect(lunar.kind, MasaKind.adhika);
    expect(lunar.sankrantiIngressUtc, isEmpty);
    expect(lunar.amantaIndex, 9);
    expect(lunar.amantaEnglish, 'Adhika Pushya');
    expect(lunar.amantaTelugu, 'అధిక పుష్యం');
    expect(lunar.purnimantaEnglish, 'Adhika Pushya');
    expect(lunar.rituEnglish, 'Hemanta');
  });

  test('synthetic Kshaya: two ingresses in one lunation', () {
    // Fast Sun (2.5 deg/day) moves 75 degrees in the 30-day lunation,
    // crossing Makara (270) and Kumbha (300): Kshaya, named by the
    // first ingress (Pushya), Magha skipped.
    final lunar = lunarAtEpoch(
      LinearFake(sun0: 250, elongation0: 10, sunRatePerDay: 2.5),
    );
    expect(lunar.kind, MasaKind.kshaya);
    expect(lunar.sankrantiIngressUtc.length, 2);
    expect(lunar.amantaIndex, 9);
    expect(lunar.amantaEnglish, 'Kshaya Pushya');
    expect(lunar.amantaTelugu, 'క్షయ పుష్యం');
    expect(lunar.purnimantaEnglish, 'Kshaya Pushya');
  });

  test('Uttarayana from Makara, Dakshinayana from Karka', () {
    // Sun at 285 (Makara): Uttarayana; the ingress inside the lunation
    // is Kumbha (300), Amanta Magha, Ritu Shishira.
    final uttara = lunarAtEpoch(LinearFake(sun0: 285, elongation0: 10));
    expect(uttara.isUttarayana, isTrue);
    expect(uttara.ayanaEnglish, 'Uttarayana');
    expect(uttara.ayanaTelugu, 'ఉత్తరాయణం');
    expect(uttara.amantaEnglish, 'Magha');
    expect(uttara.rituEnglish, 'Shishira');
    expect(uttara.rituTelugu, 'శిశిర ఋతువు');

    // Sun at 75 (Mithuna) is still Uttarayana; at 95 (Karka) it flips
    // to Dakshinayana.
    expect(
      lunarAtEpoch(LinearFake(sun0: 75, elongation0: 10)).isUttarayana,
      isTrue,
    );
    expect(
      lunarAtEpoch(LinearFake(sun0: 95, elongation0: 10)).isUttarayana,
      isFalse,
    );
  });

  test('Ritu mapping for every Amanta month', () {
    const expectedRitu = [
      'Vasanta', 'Vasanta', // Chaitra, Vaishakha
      'Grishma', 'Grishma', // Jyeshtha, Ashadha
      'Varsha', 'Varsha', // Shravana, Bhadrapada
      'Sharad', 'Sharad', // Ashvina, Kartika
      'Hemanta', 'Hemanta', // Margashira, Pushya
      'Shishira', 'Shishira', // Magha, Phalguna
    ];
    for (var month = 0; month < 12; month++) {
      // Sun 5 degrees before the ingress into sign `month`, Shukla
      // elongation 10: that ingress is the only one in the lunation.
      final lunar = lunarAtEpoch(
        LinearFake(sun0: month * 30.0 - 5, elongation0: 10),
      );
      expect(lunar.kind, MasaKind.normal, reason: 'month $month');
      expect(lunar.amantaIndex, month, reason: 'month $month');
      expect(lunar.amantaEnglish, masaNames[month][0]);
      expect(lunar.rituIndex, month ~/ 2, reason: 'month $month');
      expect(lunar.rituEnglish, expectedRitu[month]);
      expect(lunar.rituTelugu, rituNames[month ~/ 2][1]);
    }
  });
}
