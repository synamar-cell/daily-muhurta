import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;

import '../models/panchang.dart';
import 'time_format.dart';

/// Five-limb Panchang card plus lunar calendar, Samvat and
/// moonrise/moonset rows. The home screen computes [day] with the
/// Swiss Ephemeris engine (and merges the Amrit Kalam / Durmuhurta /
/// Varjyam windows into its timing sections); this card only renders.
/// A null [day] shows the unavailable message unless [loading].
class PanchangCard extends StatelessWidget {
  const PanchangCard({
    super.key,
    required this.date,
    required this.telugu,
    this.day,
    this.location,
    this.loading = false,
  });

  /// Selected civil date the Hindu day starts on.
  final DateTime date;
  final bool telugu;
  final PanchangDay? day;
  final tz.Location? location;
  final bool loading;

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
              telugu ? 'పంచాంగం' : 'PANCHANG',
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

  String _limbName(PanchangLimb limb) =>
      telugu ? limb.teluguName : limb.englishName;

  @override
  Widget build(BuildContext context) {
    if (loading) {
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
    final day = this.day;
    final location = this.location;
    if (day == null || location == null) {
      return _shell(
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            telugu
                ? 'ఈ తేదీకి పంచాంగం అందుబాటులో లేదు.'
                : 'Panchang is unavailable for this date.',
            style: const TextStyle(color: Colors.white70),
          ),
        ),
      );
    }
    String until(PanchangLimb limb) {
      final end = tz.TZDateTime.from(limb.endUtc, location);
      final time = formatTimeOfDay(end);
      return telugu ? '$time వరకు' : 'until $time';
    }

    String moonEvent(DateTime? eventUtc) => formatMoonEvent(
      eventUtc == null ? null : tz.TZDateTime.from(eventUtc, location),
      date,
      telugu: telugu,
    );

    final nakshatra = day.nakshatra.pada == null
        ? _limbName(day.nakshatra)
        : '${_limbName(day.nakshatra)} (${day.nakshatra.pada})';
    return _shell(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _row(
            telugu ? 'వారం' : 'Vara',
            telugu ? day.varaTelugu : day.varaEnglish,
          ),
          _row(
            telugu ? 'పక్షం' : 'Paksha',
            telugu ? day.pakshaTelugu : day.pakshaEnglish,
          ),
          _row(
            telugu ? 'తిథి' : 'Tithi',
            _limbName(day.tithi),
            until(day.tithi),
          ),
          _row(
            telugu ? 'నక్షత్రం' : 'Nakshatra',
            nakshatra,
            until(day.nakshatra),
          ),
          _row(telugu ? 'యోగం' : 'Yoga', _limbName(day.yoga), until(day.yoga)),
          _row(
            telugu ? 'కరణం' : 'Karana',
            _limbName(day.karana),
            until(day.karana),
          ),
          _row(
            telugu ? 'అమాంత మాసం' : 'Amanta Masa',
            telugu ? day.lunar.amantaTelugu : day.lunar.amantaEnglish,
          ),
          _row(
            telugu ? 'పూర్ణిమాంత మాసం' : 'Purnimanta Masa',
            telugu ? day.lunar.purnimantaTelugu : day.lunar.purnimantaEnglish,
          ),
          _row(
            telugu ? 'ఋతువు' : 'Ritu',
            telugu ? day.lunar.rituTelugu : day.lunar.rituEnglish,
          ),
          _row(
            telugu ? 'అయనం' : 'Ayana',
            telugu ? day.lunar.ayanaTelugu : day.lunar.ayanaEnglish,
          ),
          _row(
            telugu ? 'విక్రమ సంవత్సరం' : 'Vikram Samvat',
            '${day.samvat.vikram}',
          ),
          _row(telugu ? 'శక సంవత్సరం' : 'Shaka Samvat', '${day.samvat.shaka}'),
          _row(telugu ? 'కలి యుగం' : 'Kali Yuga', '${day.samvat.kali}'),
          _row(telugu ? 'చంద్రోదయం' : 'Moonrise', moonEvent(day.moonriseUtc)),
          _row(telugu ? 'చంద్రాస్తమయం' : 'Moonset', moonEvent(day.moonsetUtc)),
        ],
      ),
    );
  }
}
