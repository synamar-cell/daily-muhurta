import 'package:flutter/material.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/city.dart';
import '../models/muhurta_item.dart';
import '../models/panchang.dart';
import '../services/muhurta_calculator.dart';
import '../services/panchang_calculator.dart';
import '../services/sweph_astronomy_engine.dart';
import '../widgets/panchang_card.dart';
import '../widgets/time_format.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime selectedDate = DateTime.now();
  City selectedCity = presetCities.first;
  bool telugu = false;

  String dateLabel(DateTime d) => '${_month(d.month)} ${d.day}, ${d.year}';

  String _month(int m) => const [
        '',
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December'
      ][m];

  String weekday(DateTime d) => (telugu
      ? const [
          'సోమవారం',
          'మంగళవారం',
          'బుధవారం',
          'గురువారం',
          'శుక్రవారం',
          'శనివారం',
          'ఆదివారం'
        ]
      : const [
          'Monday',
          'Tuesday',
          'Wednesday',
          'Thursday',
          'Friday',
          'Saturday',
          'Sunday'
        ])[d.weekday - 1];

  String formatTime(DateTime time) => formatTimeOfDay(time);

  String formatRange(TimedPeriod period) => formatWindowRange(
      period.start, period.end, selectedDate,
      telugu: telugu);

  // Swiss Ephemeris engine for the Panchang card and the Amrit Kalam /
  // Durmuhurta / Varjyam windows merged into the timing sections.
  // Loaded once; the NOAA-based Muhurta sections render immediately
  // and stay as the fallback if the engine is unavailable.
  static Future<SwephAstronomyEngine>? _engineFuture;

  static Future<SwephAstronomyEngine> _loadEngine() async {
    tzdata.initializeTimeZones();
    final engine = SwephAstronomyEngine();
    await engine.initialize();
    return engine;
  }

  @override
  void initState() {
    super.initState();
    _engineFuture ??= _loadEngine();
  }

  // Cache the computed Panchang day per date/city so language toggles
  // and other rebuilds do not recompute it.
  String? _panchangKey;
  PanchangDay? _panchangDay;
  tz.Location? _panchangLocation;

  PanchangDay? _computePanchang(SwephAstronomyEngine engine) {
    final key =
        '${selectedDate.year}-${selectedDate.month}-${selectedDate.day}'
        '|${selectedCity.name}';
    if (key == _panchangKey) return _panchangDay;
    _panchangKey = key;
    _panchangDay = null;
    _panchangLocation = null;
    try {
      final location = tz.getLocation(selectedCity.timeZoneId);
      DateTime localMidnightUtc(int dayOffset) => tz
          .TZDateTime(
            location,
            selectedDate.year,
            selectedDate.month,
            selectedDate.day + dayOffset,
          )
          .toUtc();
      final sunriseUtc = engine.sunriseUtc(
        localMidnightUtc(0),
        selectedCity.latitude,
        selectedCity.longitude,
      );
      if (sunriseUtc == null) return null;
      final localSunrise = tz.TZDateTime.from(sunriseUtc, location);
      if (localSunrise.year != selectedDate.year ||
          localSunrise.month != selectedDate.month ||
          localSunrise.day != selectedDate.day) {
        return null;
      }
      final sunsetUtc = engine.sunsetUtc(
        sunriseUtc,
        selectedCity.latitude,
        selectedCity.longitude,
      );
      final nextSunriseUtc = engine.sunriseUtc(
        localMidnightUtc(1),
        selectedCity.latitude,
        selectedCity.longitude,
      );
      if (sunsetUtc == null || nextSunriseUtc == null) return null;
      _panchangLocation = location;
      _panchangDay = PanchangCalculator(engine).atSunrise(
        sunriseUtc: sunriseUtc,
        sunsetUtc: sunsetUtc,
        nextSunriseUtc: nextSunriseUtc,
        latitude: selectedCity.latitude,
        longitude: selectedCity.longitude,
        localWeekday: selectedDate.weekday,
      );
    } catch (_) {
      _panchangDay = null;
      _panchangLocation = null;
    }
    return _panchangDay;
  }

  /// Merge Panchang windows into an existing timing section in
  /// chronological position, preserving the existing rows' order.
  List<TimedPeriod> _mergeWindows(
    List<TimedPeriod> periods,
    List<PanchangWindow> windows,
  ) {
    final location = _panchangLocation;
    if (location == null || windows.isEmpty) return periods;
    MuhurtaItem itemById(String id) =>
        [...auspiciousItems, ...avoidItems].firstWhere((i) => i.id == id);
    final merged = [...periods];
    for (final window in windows) {
      final period = TimedPeriod(
        item: itemById(window.id),
        start: tz.TZDateTime.from(window.startUtc, location),
        end: tz.TZDateTime.from(window.endUtc, location),
      );
      final at = merged.indexWhere((p) => p.start.isAfter(period.start));
      if (at < 0) {
        merged.add(period);
      } else {
        merged.insert(at, period);
      }
    }
    return merged;
  }

  bool get _isToday {
    final now = DateTime.now();
    return selectedDate.year == now.year &&
        selectedDate.month == now.month &&
        selectedDate.day == now.day;
  }

  Future<void> chooseDate() async {
    final chosen = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (chosen != null) setState(() => selectedDate = chosen);
  }

  @override
  Widget build(BuildContext context) {
    final green = Theme.of(context).colorScheme.primary;
    final day = MuhurtaCalculator.calculate(
      date: selectedDate,
      city: selectedCity,
    );
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF10183B),
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Daily Muhurta',
              style: TextStyle(
                  color: Color(0xFF19BD91), fontWeight: FontWeight.bold)),
          Text(telugu ? 'దైనందిన ముహూర్తాలు' : 'Daily Panchang timings',
              style: const TextStyle(fontSize: 11, color: Colors.white70)),
        ]),
        actions: [
          TextButton(
            onPressed: () => setState(() => telugu = !telugu),
            child: Text(telugu ? 'English' : 'తెలుగు'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: const Color(0xFF142D4B),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButton<City>(
                      value: selectedCity,
                      isExpanded: true,
                      dropdownColor: const Color(0xFF142D4B),
                      underline: const SizedBox.shrink(),
                      icon: const Icon(Icons.place, color: Color(0xFF19BD91)),
                      items: [
                        for (final city in presetCities)
                          DropdownMenuItem<City>(
                            value: city,
                            child: Text(
                              telugu
                                  ? '${city.teluguName}, ${city.state} · IST'
                                  : '${city.name}, ${city.state} · IST',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                      ],
                      onChanged: (city) {
                        if (city != null) setState(() => selectedCity = city);
                      },
                    ),
                    const SizedBox(height: 8),
                    Text(
                        '${weekday(selectedDate)} · ${dateLabel(selectedDate)}',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 12),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      FilledButton.icon(
                        onPressed: chooseDate,
                        icon: const Icon(Icons.calendar_month),
                        label: Text(telugu ? 'తేదీ ఎంచుకోండి' : 'Choose date'),
                      ),
                      OutlinedButton(
                        onPressed: () =>
                            setState(() => selectedDate = DateTime.now()),
                        child: Text(telugu ? 'ఈరోజు' : 'Today'),
                      ),
                    ]),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _sunTime(
                            icon: Icons.wb_sunny,
                            label: telugu ? 'సూర్యోదయం' : 'Sunrise',
                            time: formatTime(day.sunrise),
                          ),
                        ),
                        Expanded(
                          child: _sunTime(
                            icon: Icons.nights_stay,
                            label: telugu ? 'సూర్యాస్తమయం' : 'Sunset',
                            time: formatTime(day.sunset),
                          ),
                        ),
                      ],
                    ),
                  ]),
            ),
          ),
          FutureBuilder<SwephAstronomyEngine>(
            future: _engineFuture,
            builder: (context, snapshot) {
              final loading =
                  snapshot.connectionState != ConnectionState.done;
              final panchang = (!loading && snapshot.hasData)
                  ? _computePanchang(snapshot.data!)
                  : null;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PanchangCard(
                    date: selectedDate,
                    telugu: telugu,
                    day: panchang,
                    location: _panchangLocation,
                    loading: loading,
                  ),
                  _section(
                    title: telugu ? 'శుభ సమయాలు' : 'AUSPICIOUS TIMINGS',
                    periods: panchang == null
                        ? day.auspicious
                        : _mergeWindows(day.auspicious, panchang.amritKalam),
                    color: green,
                    now: now,
                  ),
                  _section(
                    title: telugu ? 'వర్జించవలసిన సమయాలు' : 'TIMINGS TO AVOID',
                    periods: panchang == null
                        ? day.avoid
                        : _mergeWindows(day.avoid, [
                            ...panchang.durmuhurta,
                            ...panchang.varjyam,
                          ]),
                    color: const Color(0xFFFF777D),
                    panel: const Color(0xFF292044),
                    now: now,
                  ),
                ],
              );
            },
          ),
          Card(
            color: const Color(0xFF142D4B),
            margin: const EdgeInsets.only(top: 14),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                telugu
                    ? 'గమనిక: ఈ సమయాలు సూర్యోదయం/సూర్యాస్తమయం ఆధారంగా లెక్కించబడ్డాయి. ముద్రిత పంచాంగాలతో ఒకటి రెండు నిమిషాల తేడా ఉండవచ్చు.'
                    : 'Note: Timings are calculated from sunrise and sunset for the selected city and may differ by a minute or two from printed panchangams.',
                style: const TextStyle(color: Colors.white70, height: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sunTime({
    required IconData icon,
    required String label,
    required String time,
  }) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF19BD91)),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(color: Colors.white70, fontSize: 12)),
            Text(time,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          ],
        ),
      ],
    );
  }

  Widget _section({
    required String title,
    required List<TimedPeriod> periods,
    required Color color,
    Color panel = const Color(0xFF142D4B),
    required DateTime now,
  }) {
    return Card(
      color: panel,
      margin: const EdgeInsets.only(top: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: TextStyle(
                  color: color, fontWeight: FontWeight.bold, letterSpacing: 1)),
          const SizedBox(height: 8),
          for (final period in periods) _periodTile(period, color, now),
        ]),
      ),
    );
  }

  Widget _periodTile(TimedPeriod period, Color color, DateTime now) {
    final active = _isToday && period.isActiveAt(now);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: active
          ? BoxDecoration(
              border: Border.all(color: color, width: 1.5),
              borderRadius: BorderRadius.circular(10),
              color: color.withValues(alpha: 0.12),
            )
          : null,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
        dense: true,
        title: Row(
          children: [
            Flexible(
              child: Text(
                telugu ? period.item.teluguName : period.item.englishName,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            if (active) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  telugu ? 'ఇప్పుడు' : 'Now',
                  style: const TextStyle(
                    color: Color(0xFF10183B),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
        trailing: Text(
          formatRange(period),
          style: TextStyle(
            color: active ? Colors.white : Colors.white70,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
