import 'package:flutter_test/flutter_test.dart';
import 'package:daily_muhurta/services/astronomy_engine.dart';
import 'package:daily_muhurta/services/panchang_calculator.dart';
import 'package:daily_muhurta/services/panchang_names.dart';
import 'package:daily_muhurta/widgets/time_format.dart';

/// Fake linear AstronomyEngine: Sun/Moon longitudes advance at fixed
/// rates from fixed offsets at [epoch], ayanamsa zero. Moonrise/moonset
/// return the first listed event strictly after the search start,
/// matching Swiss Ephemeris rise/transit behaviour. No real Panchang
/// dates are hardcoded; every case is synthetic geometry.
class LinearFake extends AstronomyEngine {
  LinearFake({
    required this.epoch,
    required this.sun0,
    required this.elongation0,
    this.sunRatePerDay = 1,
    this.elongationRatePerDay = 12,
    this.moonriseEvents = const [],
    this.moonsetEvents = const [],
  });

  final DateTime epoch;

  /// Sidereal (= tropical, ayanamsa 0) Sun longitude at [epoch].
  final double sun0;

  /// Moon-Sun elongation at [epoch].
  final double elongation0;
  final double sunRatePerDay;
  final double elongationRatePerDay;
  final List<DateTime> moonriseEvents;
  final List<DateTime> moonsetEvents;

  double _days(DateTime t) =>
      t.difference(epoch).inMicroseconds / Duration.microsecondsPerDay;

  DateTime? _nextEvent(List<DateTime> events, DateTime s) {
    for (final event in events) {
      if (event.isAfter(s)) return event;
    }
    return null;
  }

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
  DateTime? moonriseUtc(DateTime s, double a, double b) =>
      _nextEvent(moonriseEvents, s);
  @override
  DateTime? moonsetUtc(DateTime s, double a, double b) =>
      _nextEvent(moonsetEvents, s);
}

/// Realistic rates: Sun in Dhanu on 1 Jan, Mesha Sankranti in
/// mid-April, Chaitra lunation starting in early April.
LinearFake realisticFake() => LinearFake(
  epoch: DateTime.utc(2026),
  sun0: 256,
  elongation0: 214,
  sunRatePerDay: 0.9856,
  elongationRatePerDay: 12.19,
);

void main() {
  group('Samvat', () {
    test('increments by exactly one on Chaitra Shukla Pratipada', () {
      final calc = PanchangCalculator(realisticFake());
      // Use the calculator to find the first sunrise-time instant in
      // spring whose Amanta month is normal Chaitra and whose tithi
      // is Shukla Pratipada.
      DateTime? pratipada;
      for (var d = 0; d < 92 && pratipada == null; d++) {
        final t = DateTime.utc(2026, 3, 1, 1).add(Duration(days: d));
        final lunar = calc.lunarAt(t);
        if (lunar.amantaIndex == 0 &&
            lunar.kind.name == 'normal' &&
            calc.tithiAt(t).index == 0) {
          pratipada = t;
        }
      }
      expect(pratipada, isNotNull);
      final before = calc.samvatAt(
        pratipada!.subtract(const Duration(days: 1)),
      );
      final onDay = calc.samvatAt(pratipada);
      expect(onDay.vikram, before.vikram + 1);
      expect(onDay.shaka, before.shaka + 1);
      expect(onDay.kali, before.kali + 1);
      // Chaitra begins in Gregorian 2026 in this geometry.
      expect(onDay.vikram, 2083);
      expect(onDay.shaka, 1948);
      expect(onDay.kali, 5127);
    });

    test('January date uses the previous Samvat', () {
      final samvat = PanchangCalculator(
        realisticFake(),
      ).samvatAt(DateTime.utc(2026, 1, 15, 1));
      expect(samvat.vikram, 2082);
      expect(samvat.shaka, 1947);
      expect(samvat.kali, 5126);
    });

    test('Adhika Chaitra does not increment, normal Chaitra does once', () {
      // Slow Sun: the lunation containing the epoch starts at sidereal
      // Sun 331 and ends at 357.6, containing no Sankranti, and the
      // next ingress is Mesha, so it is Adhika Chaitra.
      final fake = LinearFake(
        epoch: DateTime.utc(2026, 4, 1, 1),
        sun0: 331.74,
        elongation0: 10,
        sunRatePerDay: 0.9,
        elongationRatePerDay: 12.19,
      );
      final calc = PanchangCalculator(fake);
      final lunar = calc.lunarAt(fake.epoch);
      expect(lunar.kind.name, 'adhika');
      expect(lunar.amantaIndex, 0);
      final previous = calc.samvatAt(
        fake.epoch.subtract(const Duration(days: 30)),
      );
      final adhika = calc.samvatAt(fake.epoch);
      final normalChaitra = calc.samvatAt(
        lunar.lunationEndUtc.add(const Duration(hours: 2)),
      );
      expect(adhika.vikram, previous.vikram);
      expect(normalChaitra.vikram, adhika.vikram + 1);
      expect(normalChaitra.shaka, adhika.shaka + 1);
      expect(normalChaitra.kali, adhika.kali + 1);
    });
  });

  group('Moonrise/moonset Hindu-day window', () {
    final sunrise = DateTime.utc(2026, 12, 22, 1, 12);
    final nextSunrise = DateTime.utc(2026, 12, 23, 1, 12);

    test('event inside window, previous Hindu day event skipped', () {
      final fake = LinearFake(
        epoch: sunrise,
        sun0: 0,
        elongation0: 0,
        moonriseEvents: [DateTime.utc(2026, 12, 22, 10, 26)],
        moonsetEvents: [
          // 4:35 AM IST on 22 Dec: previous Hindu day.
          DateTime.utc(2026, 12, 21, 23, 5),
          // 5:39 AM IST on 23 Dec: inside this Hindu day.
          DateTime.utc(2026, 12, 23, 0, 9),
        ],
      );
      final calc = PanchangCalculator(fake);
      expect(
        calc.moonriseInHinduDay(
          sunriseUtc: sunrise,
          nextSunriseUtc: nextSunrise,
          latitude: 17.3841,
          longitude: 78.4564,
        ),
        DateTime.utc(2026, 12, 22, 10, 26),
      );
      expect(
        calc.moonsetInHinduDay(
          sunriseUtc: sunrise,
          nextSunriseUtc: nextSunrise,
          latitude: 17.3841,
          longitude: 78.4564,
        ),
        DateTime.utc(2026, 12, 23, 0, 9),
      );
    });

    test('event just before sunrise does not hide the next one', () {
      final fake = LinearFake(
        epoch: sunrise,
        sun0: 0,
        elongation0: 0,
        moonriseEvents: [
          sunrise.subtract(const Duration(seconds: 30)),
          DateTime.utc(2026, 12, 22, 10, 26),
        ],
      );
      expect(
        PanchangCalculator(fake).moonriseInHinduDay(
          sunriseUtc: sunrise,
          nextSunriseUtc: nextSunrise,
          latitude: 0,
          longitude: 0,
        ),
        DateTime.utc(2026, 12, 22, 10, 26),
      );
    });

    test('no event in window returns null without crashing', () {
      final fake = LinearFake(
        epoch: sunrise,
        sun0: 0,
        elongation0: 0,
        moonriseEvents: [DateTime.utc(2026, 12, 23, 2)],
        moonsetEvents: const [],
      );
      final calc = PanchangCalculator(fake);
      expect(
        calc.moonriseInHinduDay(
          sunriseUtc: sunrise,
          nextSunriseUtc: nextSunrise,
          latitude: 0,
          longitude: 0,
        ),
        isNull,
      );
      expect(
        calc.moonsetInHinduDay(
          sunriseUtc: sunrise,
          nextSunriseUtc: nextSunrise,
          latitude: 0,
          longitude: 0,
        ),
        isNull,
      );
    });

    test('next-civil-date labelling and none indicator', () {
      final selected = DateTime(2026, 12, 22);
      expect(
        formatMoonEvent(DateTime(2026, 12, 23, 5, 39), selected, telugu: false),
        '5:39 AM, 23 Dec',
      );
      expect(
        formatMoonEvent(
          DateTime(2026, 12, 22, 15, 56),
          selected,
          telugu: false,
        ),
        '3:56 PM',
      );
      expect(formatMoonEvent(null, selected, telugu: false), 'None');
      expect(formatMoonEvent(null, selected, telugu: true), 'లేదు');
    });
  });

  group('Durmuhurta', () {
    // 12-hour day and night: each muhurta is exactly 48 minutes.
    final sunrise = DateTime.utc(2026, 12, 20, 6);
    final sunset = DateTime.utc(2026, 12, 20, 18);
    final nextSunrise = DateTime.utc(2026, 12, 21, 6);
    final calc = PanchangCalculator(
      LinearFake(epoch: sunrise, sun0: 0, elongation0: 0),
    );

    List<String> starts(int weekday) => [
      for (final w in calc.durmuhurtaWindows(
        sunriseUtc: sunrise,
        sunsetUtc: sunset,
        nextSunriseUtc: nextSunrise,
        localWeekday: weekday,
      ))
        '${w.startUtc.hour}:${w.startUtc.minute.toString().padLeft(2, '0')}'
            '-${w.endUtc.hour}:${w.endUtc.minute.toString().padLeft(2, '0')}',
    ];

    test('part selection for all seven weekdays', () {
      expect(starts(DateTime.sunday), ['16:24-17:12']); // day 14
      expect(starts(DateTime.monday), ['12:24-13:12', '14:48-15:36']);
      expect(starts(DateTime.wednesday), ['11:36-12:24']); // day 8
      expect(starts(DateTime.thursday), ['10:00-10:48', '14:48-15:36']);
      expect(starts(DateTime.friday), ['8:24-9:12', '12:24-13:12']);
    });

    test('Tuesday has a day part and a night part', () {
      expect(starts(DateTime.tuesday), ['8:24-9:12', '22:48-23:36']);
    });

    test('Saturday adjacent parts are two rows', () {
      final windows = calc.durmuhurtaWindows(
        sunriseUtc: sunrise,
        sunsetUtc: sunset,
        nextSunriseUtc: nextSunrise,
        localWeekday: DateTime.saturday,
      );
      expect(windows.length, 2);
      expect(windows[0].startUtc, sunrise);
      expect(windows[0].endUtc, windows[1].startUtc);
      expect(starts(DateTime.saturday), ['6:00-6:48', '6:48-7:36']);
    });
  });

  group('Varjyam and Amrit Kalam', () {
    test('ghati table covers 27 nakshatras, Mula has two Varjyam', () {
      expect(amritVarjyamGhatis.length, 27);
      expect(amritVarjyamGhatis[18].varjyam, [20, 56]); // Mula
    });

    test('ghati scaling with a fake 24-hour nakshatra, Mula windows', () {
      // Moon at Mula start (240 sidereal), advancing one nakshatra
      // (13.333 degrees) per day, so each ghati is 24 minutes and
      // each 4-ghati window is 96 minutes.
      final epoch = DateTime.utc(2026, 1, 1);
      final calc = PanchangCalculator(
        LinearFake(
          epoch: epoch,
          sun0: 0,
          elongation0: 240,
          sunRatePerDay: 0,
          elongationRatePerDay: 40 / 3,
        ),
      );
      final windows = calc.nakshatraWindows(
        sunriseUtc: epoch,
        nextSunriseUtc: epoch.add(const Duration(hours: 24)),
      );
      expect(windows.varjyam.length, 2);
      expect(windows.varjyam[0].nakshatraIndex, 18);
      // Bisection resolves transitions to a one-second bracket, so
      // window starts are checked to within a few seconds.
      expect(
        windows.varjyam[0].startUtc.difference(epoch).inSeconds,
        closeTo(const Duration(hours: 8).inSeconds, 5), // ghati 20
      );
      expect(
        windows.varjyam[1].startUtc.difference(epoch).inSeconds,
        closeTo(
          const Duration(hours: 22, minutes: 24).inSeconds,
          5,
        ), // ghati 56
      );
      expect(
        windows.varjyam[0].endUtc
            .difference(windows.varjyam[0].startUtc)
            .inSeconds,
        closeTo(const Duration(minutes: 96).inSeconds, 5),
      );
      expect(windows.amrit.length, 1);
      expect(
        windows.amrit.single.startUtc.difference(epoch).inSeconds,
        closeTo(
          const Duration(hours: 17, minutes: 36).inSeconds,
          5,
        ), // ghati 44
      );
    });

    test('window from the second nakshatra of the day is included', () {
      // Moon in Krittika ending 4 hours after sunrise, nakshatra
      // duration 20 hours (16 degrees/day). Rohini then runs to
      // next sunrise; its Varjyam (ghati 40) and Amrit (ghati 52)
      // begin inside the Hindu day.
      final epoch = DateTime.utc(2026, 1, 1, 1);
      final calc = PanchangCalculator(
        LinearFake(
          epoch: epoch,
          sun0: 0,
          elongation0: 37.3333333,
          sunRatePerDay: 0,
          elongationRatePerDay: 16,
        ),
      );
      final windows = calc.nakshatraWindows(
        sunriseUtc: epoch,
        nextSunriseUtc: epoch.add(const Duration(hours: 24)),
      );
      expect(windows.amrit.map((w) => w.nakshatraIndex), [2, 3]);
      expect(windows.varjyam.map((w) => w.nakshatraIndex), [3]);
      expect(
        windows.varjyam.single.startUtc.difference(epoch).inMinutes,
        closeTo(17 * 60 + 20, 2),
      );
    });

    test('window crossing midnight and after-midnight date label', () {
      // Ashwini from 3:30 AM, 24-hour nakshatra: Varjyam (ghati 50)
      // starts 11:30 PM and ends after midnight. Bharani Varjyam
      // (ghati 24) begins the next civil date inside the Hindu day.
      final epoch = DateTime.utc(2026, 1, 1, 3, 30);
      final calc = PanchangCalculator(
        LinearFake(
          epoch: epoch,
          sun0: 0,
          elongation0: 0,
          sunRatePerDay: 0,
          elongationRatePerDay: 40 / 3,
        ),
      );
      final windows = calc.nakshatraWindows(
        sunriseUtc: epoch,
        nextSunriseUtc: epoch.add(const Duration(hours: 36)),
      );
      expect(windows.varjyam.length, 2);
      final crossing = windows.varjyam.first;
      expect(
        crossing.startUtc
            .difference(DateTime.utc(2026, 1, 1, 23, 30))
            .inSeconds
            .abs(),
        lessThanOrEqualTo(5),
      );
      expect(crossing.endUtc.day, 2);
      final afterMidnight = windows.varjyam[1];
      expect(afterMidnight.nakshatraIndex, 1); // Bharani
      expect(
        formatWindowRange(
          afterMidnight.startUtc,
          afterMidnight.endUtc,
          DateTime(2026, 1, 1),
        ),
        startsWith('1:06 PM, 2 Jan'),
      );
    });
  });
}
