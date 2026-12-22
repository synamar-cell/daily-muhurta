double norm360(double x) {
  final r = x % 360;
  return r < 0 ? r + 360 : r;
}

abstract class AstronomyEngine {
  Future<void> initialize();
  void dispose();
  double sunTropicalLongitude(DateTime utc);
  double moonTropicalLongitude(DateTime utc);
  double ayanamsa(DateTime utc);
  double sunSiderealLongitude(DateTime utc) =>
      norm360(sunTropicalLongitude(utc) - ayanamsa(utc));
  double moonSiderealLongitude(DateTime utc) =>
      norm360(moonTropicalLongitude(utc) - ayanamsa(utc));
  DateTime? sunriseUtc(DateTime s, double lat, double lon);
  DateTime? sunsetUtc(DateTime s, double lat, double lon);
  DateTime? moonriseUtc(DateTime s, double lat, double lon);
  DateTime? moonsetUtc(DateTime s, double lat, double lon);
}
