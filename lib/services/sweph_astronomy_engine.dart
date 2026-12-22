import 'package:sweph/sweph.dart';
import 'astronomy_engine.dart';

/// Swiss Ephemeris, Moshier offline mode, Lahiri default, AGPL-3.0-only.
class SwephAstronomyEngine extends AstronomyEngine {
  bool _ready = false;
  @override
  Future<void> initialize() async {
    if (_ready) return;
    await Sweph.init();
    Sweph.swe_set_sid_mode(
      SiderealMode.SE_SIDM_LAHIRI,
      SiderealModeFlag.SE_SIDBIT_NONE,
      0,
    );
    _ready = true;
  }

  @override
  void dispose() {}
  double _jd(DateTime utc) {
    final u = utc.toUtc();
    return Sweph.swe_julday(
      u.year,
      u.month,
      u.day,
      u.hour + u.minute / 60 + u.second / 3600 + u.millisecond / 3600000,
      CalendarType.SE_GREG_CAL,
    );
  }

  DateTime _fromJd(double jd) => DateTime.fromMillisecondsSinceEpoch(
    ((jd - 2440587.5) * 86400000).round(),
    isUtc: true,
  );
  double _lon(DateTime utc, HeavenlyBody b) =>
      norm360(Sweph.swe_calc_ut(_jd(utc), b, SwephFlag.SEFLG_MOSEPH).longitude);
  @override
  double sunTropicalLongitude(DateTime utc) => _lon(utc, HeavenlyBody.SE_SUN);
  @override
  double moonTropicalLongitude(DateTime utc) => _lon(utc, HeavenlyBody.SE_MOON);
  @override
  double ayanamsa(DateTime utc) => Sweph.swe_get_ayanamsa_ut(_jd(utc));
  DateTime? _rs(
    DateTime s,
    HeavenlyBody b,
    RiseSetTransitFlag f,
    double lat,
    double lon,
  ) {
    final jd = Sweph.swe_rise_trans(
      _jd(s),
      b,
      SwephFlag.SEFLG_MOSEPH,
      f,
      GeoPosition(lon, lat),
      0,
      0,
    );
    return jd == null ? null : _fromJd(jd);
  }

  @override
  DateTime? sunriseUtc(DateTime s, double lat, double lon) =>
      _rs(s, HeavenlyBody.SE_SUN, RiseSetTransitFlag.SE_CALC_RISE, lat, lon);
  @override
  DateTime? sunsetUtc(DateTime s, double lat, double lon) =>
      _rs(s, HeavenlyBody.SE_SUN, RiseSetTransitFlag.SE_CALC_SET, lat, lon);
  @override
  DateTime? moonriseUtc(DateTime s, double lat, double lon) =>
      _rs(s, HeavenlyBody.SE_MOON, RiseSetTransitFlag.SE_CALC_RISE, lat, lon);
  @override
  DateTime? moonsetUtc(DateTime s, double lat, double lon) =>
      _rs(s, HeavenlyBody.SE_MOON, RiseSetTransitFlag.SE_CALC_SET, lat, lon);
}
