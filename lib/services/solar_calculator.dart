import 'dart:math' as math;

/// Sunrise/sunset calculation in pure Dart, fully offline.
///
/// Implements the well-known NOAA-style sunrise/sunset algorithm
/// (the algorithm published by the US National Oceanic and Atmospheric
/// Administration / Almanac for Computers), using the conventional
/// solar zenith of 90.833 degrees, which accounts for atmospheric
/// refraction and the apparent radius of the sun's disc.
///
/// Accuracy is typically within about a minute for Indian latitudes.
/// No external API or ephemeris data is required.
class SolarCalculator {
  /// Solar zenith angle for sunrise/sunset, in degrees.
  static const double zenithDegrees = 90.833;

  /// Returns sunrise and sunset for [date] at the given location.
  ///
  /// [longitude] is positive east of Greenwich. [utcOffsetHours] is the
  /// local offset from UTC (IST = 5.5). The returned [DateTime] values
  /// are local wall-clock times on [date] (the date part of [date] is
  /// used; its time part is ignored).
  static ({DateTime sunrise, DateTime sunset}) sunriseSunset({
    required DateTime date,
    required double latitude,
    required double longitude,
    required double utcOffsetHours,
  }) {
    final day = DateTime(date.year, date.month, date.day);
    final sunriseHours = _eventLocalHours(
      date: day,
      latitude: latitude,
      longitude: longitude,
      utcOffsetHours: utcOffsetHours,
      isSunrise: true,
    );
    final sunsetHours = _eventLocalHours(
      date: day,
      latitude: latitude,
      longitude: longitude,
      utcOffsetHours: utcOffsetHours,
      isSunrise: false,
    );
    return (
      sunrise: day.add(_hoursToDuration(sunriseHours)),
      sunset: day.add(_hoursToDuration(sunsetHours)),
    );
  }

  static Duration _hoursToDuration(double hours) =>
      Duration(microseconds: (hours * Duration.microsecondsPerHour).round());

  static double _degToRad(double deg) => deg * math.pi / 180.0;
  static double _radToDeg(double rad) => rad * 180.0 / math.pi;

  static double _normalize360(double value) {
    var result = value % 360.0;
    if (result < 0) result += 360.0;
    return result;
  }

  static double _eventLocalHours({
    required DateTime date,
    required double latitude,
    required double longitude,
    required double utcOffsetHours,
    required bool isSunrise,
  }) {
    // 1. Day of the year.
    final startOfYear = DateTime(date.year, 1, 1);
    final dayOfYear = date.difference(startOfYear).inDays + 1;

    // 2. Longitude hour and approximate event time (in days).
    final lngHour = longitude / 15.0;
    final approxHour = isSunrise ? 6.0 : 18.0;
    final t = dayOfYear + ((approxHour - lngHour) / 24.0);

    // 3. Sun's mean anomaly.
    final meanAnomaly = 0.9856 * t - 3.289;

    // 4. Sun's true longitude.
    var trueLongitude = meanAnomaly +
        1.916 * math.sin(_degToRad(meanAnomaly)) +
        0.020 * math.sin(_degToRad(2 * meanAnomaly)) +
        282.634;
    trueLongitude = _normalize360(trueLongitude);

    // 5a. Sun's right ascension.
    var rightAscension =
        _radToDeg(math.atan(0.91764 * math.tan(_degToRad(trueLongitude))));
    rightAscension = _normalize360(rightAscension);

    // 5b. Put right ascension in the same quadrant as true longitude.
    rightAscension +=
        (trueLongitude / 90).floor() * 90 - (rightAscension / 90).floor() * 90;

    // 5c. Convert right ascension to hours.
    rightAscension /= 15.0;

    // 6. Sun's declination.
    final sinDeclination = 0.39782 * math.sin(_degToRad(trueLongitude));
    final cosDeclination = math.cos(math.asin(sinDeclination));

    // 7a. Sun's local hour angle at sunrise/sunset.
    final cosHourAngle = (math.cos(_degToRad(zenithDegrees)) -
            sinDeclination * math.sin(_degToRad(latitude))) /
        (cosDeclination * math.cos(_degToRad(latitude)));
    // Clamp for safety at extreme latitudes/dates.
    final clamped = cosHourAngle.clamp(-1.0, 1.0);
    var hourAngle = _radToDeg(math.acos(clamped));
    if (isSunrise) {
      hourAngle = 360.0 - hourAngle;
    }

    // 7b. Convert hour angle to hours.
    hourAngle /= 15.0;

    // 8. Local mean time of the event.
    final localMeanTime = hourAngle + rightAscension - 0.06571 * t - 6.622;

    // 9. Convert to UTC, then to local time.
    final utcHours = localMeanTime - lngHour;
    var localHours = (utcHours + utcOffsetHours) % 24.0;
    if (localHours < 0) localHours += 24.0;
    return localHours;
  }
}
