import 'package:flutter/material.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/city.dart';
import '../models/panchang.dart';
import '../services/panchang_calculator.dart';
import '../services/sweph_astronomy_engine.dart';

class PanchangCard extends StatefulWidget {
  const PanchangCard({
    super.key,
    required this.date,
    required this.city,
    required this.telugu,
  });

  final DateTime date;
  final City city;
  final bool telugu;

  @override
  State<PanchangCard> createState() => _PanchangCardState();
}

class _PanchangCardState extends State<PanchangCard> {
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

  String _formatTime(DateTime time) {
    final rounded = time.add(const Duration(seconds: 30));
    final hour24 = rounded.hour;
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minute = rounded.minute.toString().padLeft(2, '0');
    final suffix = hour24 < 12 ? 'AM' : 'PM';
    return '$hour12:$minute $suffix';
  }

  Widget _row(String label, String value, [String? until]) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (until != null)
            Text(
              until,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
        ],
      ),
    );
  }

  Widget _shell(Widget child) {
    return Card(
      color: const Color(0xFF142D4B),
      margin: const EdgeInsets.only(top: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.telugu ? 'పంచాంగం' : 'PANCHANG',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }

  Widget _unavailable() {
    return _shell(
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          widget.telugu
              ? 'ఈ తేదీకి పంచాంగం అందుబాటులో లేదు.'
              : 'Panchang is unavailable for this date.',
          style: const TextStyle(color: Colors.white70),
        ),
      ),
    );
  }

  String _limbName(PanchangLimb limb) =>
      widget.telugu ? limb.teluguName : limb.englishName;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SwephAstronomyEngine>(
      future: _engineFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return _shell(
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return _unavailable();
        }
        try {
          final engine = snapshot.data!;
          final location = tz.getLocation(widget.city.timeZoneId);
          final localMidnight = tz.TZDateTime(
            location,
            widget.date.year,
            widget.date.month,
            widget.date.day,
          );
          final sunriseUtc = engine.sunriseUtc(
            localMidnight.toUtc(),
            widget.city.latitude,
            widget.city.longitude,
          );
          if (sunriseUtc == null) return _unavailable();
          final localSunrise = tz.TZDateTime.from(sunriseUtc, location);
          if (localSunrise.year != widget.date.year ||
              localSunrise.month != widget.date.month ||
              localSunrise.day != widget.date.day) {
            return _unavailable();
          }
          final day = PanchangCalculator(engine).atSunrise(
            sunriseUtc: sunriseUtc,
            localWeekday: widget.date.weekday,
          );
          String until(PanchangLimb limb) {
            final end = tz.TZDateTime.from(limb.endUtc, location);
            final time = _formatTime(end);
            return widget.telugu ? '$time వరకు' : 'until $time';
          }

          final nakshatra = day.nakshatra.pada == null
              ? _limbName(day.nakshatra)
              : '${_limbName(day.nakshatra)} (${day.nakshatra.pada})';
          return _shell(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _row(
                  widget.telugu ? 'వారం' : 'Vara',
                  widget.telugu ? day.varaTelugu : day.varaEnglish,
                ),
                _row(
                  widget.telugu ? 'పక్షం' : 'Paksha',
                  widget.telugu ? day.pakshaTelugu : day.pakshaEnglish,
                ),
                _row(
                  widget.telugu ? 'తిథి' : 'Tithi',
                  _limbName(day.tithi),
                  until(day.tithi),
                ),
                _row(
                  widget.telugu ? 'నక్షత్రం' : 'Nakshatra',
                  nakshatra,
                  until(day.nakshatra),
                ),
                _row(
                  widget.telugu ? 'యోగం' : 'Yoga',
                  _limbName(day.yoga),
                  until(day.yoga),
                ),
                _row(
                  widget.telugu ? 'కరణం' : 'Karana',
                  _limbName(day.karana),
                  until(day.karana),
                ),
                _row(
                  widget.telugu ? 'అమాంత మాసం' : 'Amanta Masa',
                  widget.telugu
                      ? day.lunar.amantaTelugu
                      : day.lunar.amantaEnglish,
                ),
                _row(
                  widget.telugu ? 'పూర్ణిమాంత మాసం' : 'Purnimanta Masa',
                  widget.telugu
                      ? day.lunar.purnimantaTelugu
                      : day.lunar.purnimantaEnglish,
                ),
                _row(
                  widget.telugu ? 'ఋతువు' : 'Ritu',
                  widget.telugu ? day.lunar.rituTelugu : day.lunar.rituEnglish,
                ),
                _row(
                  widget.telugu ? 'అయనం' : 'Ayana',
                  widget.telugu
                      ? day.lunar.ayanaTelugu
                      : day.lunar.ayanaEnglish,
                ),
              ],
            ),
          );
        } catch (_) {
          return _unavailable();
        }
      },
    );
  }
}
