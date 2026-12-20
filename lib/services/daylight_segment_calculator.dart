/// Daylight segment rules commonly used for Rahu Kala, Yamaganda and Gulika.
/// Weekday uses DateTime.weekday: Monday=1 ... Sunday=7.
/// Times are DateTime values supplied by a future verified astronomy service.
/// This class deliberately does not invent sunrise/sunset values.
class DaylightSegmentCalculator {
  static const rahuSegment = <int, int>{
    DateTime.sunday: 8,
    DateTime.monday: 2,
    DateTime.tuesday: 7,
    DateTime.wednesday: 5,
    DateTime.thursday: 6,
    DateTime.friday: 4,
    DateTime.saturday: 3,
  };

  static const yamaSegment = <int, int>{
    DateTime.sunday: 5,
    DateTime.monday: 4,
    DateTime.tuesday: 3,
    DateTime.wednesday: 2,
    DateTime.thursday: 1,
    DateTime.friday: 7,
    DateTime.saturday: 6,
  };

  static const gulikaSegment = <int, int>{
    DateTime.sunday: 7,
    DateTime.monday: 6,
    DateTime.tuesday: 5,
    DateTime.wednesday: 4,
    DateTime.thursday: 3,
    DateTime.friday: 2,
    DateTime.saturday: 1,
  };

  static ({DateTime start, DateTime end}) calculate({
    required DateTime sunrise,
    required DateTime sunset,
    required int segment,
  }) {
    if (segment < 1 || segment > 8) {
      throw ArgumentError.value(segment, 'segment', 'Must be between 1 and 8');
    }
    if (!sunset.isAfter(sunrise)) {
      throw ArgumentError('Sunset must be after sunrise.');
    }

    final daylight = sunset.difference(sunrise);
    final start = sunrise.add(Duration(
      microseconds: (daylight.inMicroseconds * (segment - 1) / 8).round(),
    ));
    final end = sunrise.add(Duration(
      microseconds: (daylight.inMicroseconds * segment / 8).round(),
    ));
    return (start: start, end: end);
  }
}
