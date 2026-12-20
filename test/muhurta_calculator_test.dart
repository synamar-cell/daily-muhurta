import 'package:flutter_test/flutter_test.dart';
import 'package:daily_muhurta/models/city.dart';
import 'package:daily_muhurta/services/muhurta_calculator.dart';

void main() {
  // Monday 21 December 2026, Hyderabad.
  // Reference: sunrise 6:41 AM, sunset 5:47 PM IST.
  final day = MuhurtaCalculator.calculate(
    date: DateTime(2026, 12, 21),
    city: presetCities.first,
  );

  int minutesFrom(DateTime actual, DateTime expected) =>
      actual.difference(expected).inMinutes.abs();

  group('MuhurtaCalculator Hyderabad 21 Dec 2026', () {
    test('Abhijit is the 8th day muhurta, centred near solar noon', () {
      final abhijit = day.periodById('abhijit');
      final solarNoon = day.sunrise.add(
        Duration(
          microseconds: day.sunset.difference(day.sunrise).inMicroseconds ~/ 2,
        ),
      );
      final abhijitMid = abhijit.start.add(
        Duration(
          microseconds:
              abhijit.end.difference(abhijit.start).inMicroseconds ~/ 2,
        ),
      );
      // Centre of the 8th of 15 muhurtas is close to solar noon.
      expect(minutesFrom(abhijitMid, solarNoon), lessThanOrEqualTo(25));
      // Reference Abhijit: about 11:51 AM - 12:36 PM.
      expect(minutesFrom(abhijit.start, DateTime(2026, 12, 21, 11, 51)),
          lessThanOrEqualTo(3));
      expect(minutesFrom(abhijit.end, DateTime(2026, 12, 21, 12, 36)),
          lessThanOrEqualTo(3));
    });

    test('Brahma Muhurta ends before sunrise', () {
      final brahma = day.periodById('brahma');
      expect(brahma.end.isBefore(day.sunrise), isTrue);
      // Reference Brahma: about 4:58 - 5:50 AM.
      expect(minutesFrom(brahma.start, DateTime(2026, 12, 21, 4, 58)),
          lessThanOrEqualTo(3));
      expect(minutesFrom(brahma.end, DateTime(2026, 12, 21, 5, 50)),
          lessThanOrEqualTo(3));

      final pratah = day.periodById('pratah');
      expect(pratah.start, brahma.end);
      expect(minutesFrom(pratah.end, day.sunrise), lessThanOrEqualTo(1));
    });

    test('Rahu Kala on Monday is the 2nd eighth of daylight', () {
      final rahu = day.periodById('rahu');
      // Reference Rahu: about 8:04 - 9:27 AM.
      expect(minutesFrom(rahu.start, DateTime(2026, 12, 21, 8, 4)),
          lessThanOrEqualTo(3));
      expect(minutesFrom(rahu.end, DateTime(2026, 12, 21, 9, 27)),
          lessThanOrEqualTo(3));
    });

    test('Yamaganda and Gulika Monday reference timings', () {
      final yama = day.periodById('yama');
      final gulika = day.periodById('gulika');
      // Reference: Yamaganda 10:50 AM - 12:14 PM, Gulika 1:37 - 3:00 PM.
      expect(minutesFrom(yama.start, DateTime(2026, 12, 21, 10, 50)),
          lessThanOrEqualTo(3));
      expect(minutesFrom(yama.end, DateTime(2026, 12, 21, 12, 14)),
          lessThanOrEqualTo(3));
      expect(minutesFrom(gulika.start, DateTime(2026, 12, 21, 13, 37)),
          lessThanOrEqualTo(3));
      expect(minutesFrom(gulika.end, DateTime(2026, 12, 21, 15, 0)),
          lessThanOrEqualTo(3));
    });

    test('Godhuli and Sayam Sandhya are centred on sunset', () {
      final godhuli = day.periodById('godhuli');
      final sayam = day.periodById('sayam');
      expect(
          godhuli.end.difference(godhuli.start), const Duration(minutes: 24));
      expect(sayam.end.difference(sayam.start), const Duration(minutes: 48));
      expect(godhuli.start.isBefore(day.sunset), isTrue);
      expect(godhuli.end.isAfter(day.sunset), isTrue);
    });

    test('Nishita Kala is around midnight', () {
      final nishita = day.periodById('nishita');
      expect(nishita.start.hour, 23);
      expect(nishita.end.day, 22);
    });

    test('all periods have start before end', () {
      for (final period in [...day.auspicious, ...day.avoid]) {
        expect(period.end.isAfter(period.start), isTrue,
            reason: period.item.id);
      }
    });
  });
}
