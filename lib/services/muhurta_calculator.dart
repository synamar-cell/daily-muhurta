import '../models/city.dart';
import '../models/muhurta_item.dart';
import 'daylight_segment_calculator.dart';
import 'solar_calculator.dart';

/// One calculated timing period (for example Abhijit Muhurta).
class TimedPeriod {
  const TimedPeriod({
    required this.item,
    required this.start,
    required this.end,
  });

  final MuhurtaItem item;
  final DateTime start;
  final DateTime end;

  bool isActiveAt(DateTime moment) =>
      !moment.isBefore(start) && moment.isBefore(end);
}

/// All calculated timings for one day in one city.
class DayMuhurtas {
  const DayMuhurtas({
    required this.date,
    required this.city,
    required this.sunrise,
    required this.sunset,
    required this.auspicious,
    required this.avoid,
  });

  final DateTime date;
  final City city;
  final DateTime sunrise;
  final DateTime sunset;
  final List<TimedPeriod> auspicious;
  final List<TimedPeriod> avoid;

  TimedPeriod periodById(String id) =>
      [...auspicious, ...avoid].firstWhere((p) => p.item.id == id);
}

/// Calculates daily muhurta timings from sunrise and sunset.
///
/// Rules used (see README for the full description and disclaimer):
/// - The night before (previous sunset to sunrise) is divided into 15
///   muhurtas: Brahma Muhurta is the 14th and Pratah Sandhya the 15th.
/// - The day (sunrise to sunset) is divided into 15 muhurtas:
///   Abhijit Muhurta is the 8th and Vijaya Muhurta the 11th.
/// - Godhuli Bela is sunset +/- 12 minutes.
/// - Sayam Sandhya is sunset -24 to +24 minutes.
/// - Nishita Kala is the 8th of 15 muhurtas of the coming night
///   (sunset to next sunrise).
/// - Rahu Kala, Yamaganda and Gulika Kala use the traditional
///   eighth-of-daylight weekday segment rules.
class MuhurtaCalculator {
  static DayMuhurtas calculate({
    required DateTime date,
    required City city,
  }) {
    final day = DateTime(date.year, date.month, date.day);

    final today = SolarCalculator.sunriseSunset(
      date: day,
      latitude: city.latitude,
      longitude: city.longitude,
      utcOffsetHours: city.utcOffsetHours,
    );
    final previousDay = day.subtract(const Duration(days: 1));
    final previousSunset = SolarCalculator.sunriseSunset(
      date: previousDay,
      latitude: city.latitude,
      longitude: city.longitude,
      utcOffsetHours: city.utcOffsetHours,
    ).sunset;
    final nextDay = day.add(const Duration(days: 1));
    final nextSunrise = SolarCalculator.sunriseSunset(
      date: nextDay,
      latitude: city.latitude,
      longitude: city.longitude,
      utcOffsetHours: city.utcOffsetHours,
    ).sunrise;

    final sunrise = today.sunrise;
    final sunset = today.sunset;

    TimedPeriod nthMuhurta(
      MuhurtaItem item,
      DateTime start,
      DateTime end,
      int n,
      int total,
    ) {
      final span = end.difference(start);
      return TimedPeriod(
        item: item,
        start: start.add(Duration(
          microseconds: (span.inMicroseconds * (n - 1) / total).round(),
        )),
        end: start.add(Duration(
          microseconds: (span.inMicroseconds * n / total).round(),
        )),
      );
    }

    TimedPeriod daylightSegment(MuhurtaItem item, Map<int, int> segments) {
      final segment = segments[day.weekday]!;
      final result = DaylightSegmentCalculator.calculate(
        sunrise: sunrise,
        sunset: sunset,
        segment: segment,
      );
      return TimedPeriod(item: item, start: result.start, end: result.end);
    }

    MuhurtaItem itemById(String id) =>
        [...auspiciousItems, ...avoidItems].firstWhere((i) => i.id == id);

    final auspicious = <TimedPeriod>[
      nthMuhurta(itemById('brahma'), previousSunset, sunrise, 14, 15),
      nthMuhurta(itemById('pratah'), previousSunset, sunrise, 15, 15),
      nthMuhurta(itemById('abhijit'), sunrise, sunset, 8, 15),
      nthMuhurta(itemById('vijaya'), sunrise, sunset, 11, 15),
      TimedPeriod(
        item: itemById('godhuli'),
        start: sunset.subtract(const Duration(minutes: 12)),
        end: sunset.add(const Duration(minutes: 12)),
      ),
      TimedPeriod(
        item: itemById('sayam'),
        start: sunset.subtract(const Duration(minutes: 24)),
        end: sunset.add(const Duration(minutes: 24)),
      ),
    ];

    final avoid = <TimedPeriod>[
      daylightSegment(itemById('rahu'), DaylightSegmentCalculator.rahuSegment),
      daylightSegment(itemById('yama'), DaylightSegmentCalculator.yamaSegment),
      daylightSegment(
          itemById('gulika'), DaylightSegmentCalculator.gulikaSegment),
      nthMuhurta(itemById('nishita'), sunset, nextSunrise, 8, 15),
    ];

    return DayMuhurtas(
      date: day,
      city: city,
      sunrise: sunrise,
      sunset: sunset,
      auspicious: auspicious,
      avoid: avoid,
    );
  }
}
