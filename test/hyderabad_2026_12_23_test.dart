// The app uses package:flutter/material.dart throughout (3
// pre-existing deprecated_member_use infos); this test follows suit.
// ignore_for_file: deprecated_member_use
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'package:daily_muhurta/models/city.dart';
import 'package:daily_muhurta/models/muhurta_item.dart';
import 'package:daily_muhurta/models/panchang.dart';
import 'package:daily_muhurta/services/muhurta_calculator.dart';
import 'package:daily_muhurta/services/panchang_calculator.dart';
import 'package:daily_muhurta/services/sweph_astronomy_engine.dart';
import 'package:daily_muhurta/widgets/panchang_card.dart';
import 'package:daily_muhurta/widgets/time_format.dart';

/// Recorded-reference regression test (Brief 3): Hyderabad,
/// 2026-12-23, verified on device. App-city coordinates
/// (17.3850, 78.4867, presetCities.first), Asia/Kolkata, Lahiri
/// ayanamsa, Swiss Ephemeris Moshier mode, minute rounding for
/// display. The reference coordinates 17.3841, 78.4564 give the same
/// minute-rounded values. These recorded values live in tests/docs
/// only; production code computes everything.
///
/// Moonrise/moonset convention: Hindu day, sunrise to next sunrise
/// (not midnight to midnight). On 2026-12-23 the morning moonset
/// falls before sunrise and the next after the following sunrise,
/// so Moonset is None for this Hindu day.
///
/// The real engine needs the native sweph library, which
/// `flutter test` does not bundle. CI compiles `libsweph.so` from
/// the sweph package sources before running tests (see
/// .github/workflows/build.yml); locally, place a compiled
/// `libsweph.so` in the repository root. Without the library these
/// recorded-value tests skip with a stated reason instead of
/// asserting against a stub.
/// Whether a native sweph library is where Sweph.init() looks for
/// it during `flutter test` (repository root, build output, or
/// SWEPH_DYLIB_PATH). Recorded-value tests skip declaratively when
/// it is absent, rather than asserting against a stub.
bool _nativeSwephAvailable() {
  final envPath = Platform.environment['SWEPH_DYLIB_PATH'];
  if (envPath != null && File(envPath).existsSync()) return true;
  final candidates = [
    'libsweph.so',
    'libsweph.dylib',
    'sweph.dll',
    'build/linux/x64/debug/bundle/lib/libsweph.so',
    'build/linux/x64/release/bundle/lib/libsweph.so',
    'build/windows/x64/runner/Debug/sweph.dll',
    'build/windows/x64/runner/Release/sweph.dll',
  ];
  return candidates.any((path) => File(path).existsSync());
}

void main() {
  final selectedDate = DateTime(2026, 12, 23);
  // Skip recorded-value tests when the native library is absent
  // (see file header); CI compiles libsweph.so so they run there.
  final recordedSkip = !_nativeSwephAvailable();
  late final tz.Location location;
  PanchangDay? day;
  String? engineUnavailable;

  setUpAll(() async {
    tzdata.initializeTimeZones();
    location = tz.getLocation('Asia/Kolkata');
    final engine = SwephAstronomyEngine();
    try {
      await engine.initialize();
    } catch (e) {
      engineUnavailable = '$e';
      return;
    }
    final city = presetCities.first; // Hyderabad, as on device.
    DateTime localMidnightUtc(int dayOffset) =>
        tz.TZDateTime(location, 2026, 12, 23 + dayOffset).toUtc();
    final sunriseUtc = engine.sunriseUtc(
      localMidnightUtc(0),
      city.latitude,
      city.longitude,
    )!;
    final sunsetUtc = engine.sunsetUtc(
      sunriseUtc,
      city.latitude,
      city.longitude,
    )!;
    final nextSunriseUtc = engine.sunriseUtc(
      localMidnightUtc(1),
      city.latitude,
      city.longitude,
    )!;
    day = PanchangCalculator(engine).atSunrise(
      sunriseUtc: sunriseUtc,
      sunsetUtc: sunsetUtc,
      nextSunriseUtc: nextSunriseUtc,
      latitude: city.latitude,
      longitude: city.longitude,
      localWeekday: DateTime.wednesday,
    );
  });

  PanchangDay requireDay() {
    expect(
      day,
      isNotNull,
      reason: 'Real engine failed to initialize: $engineUnavailable',
    );
    return day!;
  }

  String localTime(DateTime utc) =>
      formatTimeOfDay(tz.TZDateTime.from(utc, location));

  String localRange(PanchangWindow window) => formatWindowRange(
    tz.TZDateTime.from(window.startUtc, location),
    tz.TZDateTime.from(window.endUtc, location),
    selectedDate,
  );

  group('Hyderabad 2026-12-23 recorded reference (real engine)', () {
    test('Samvat years', () {
      final samvat = requireDay().samvat;
      expect(samvat.vikram, 2083);
      expect(samvat.shaka, 1948);
      expect(samvat.kali, 5127);
    });

    test('moonrise 5:01 PM, moonset None (sunrise-to-sunrise day)', () {
      final panchang = requireDay();
      expect(panchang.moonriseUtc, isNotNull);
      expect(
        formatMoonEvent(
          tz.TZDateTime.from(panchang.moonriseUtc!, location),
          selectedDate,
          telugu: false,
        ),
        '5:01 PM',
      );
      expect(panchang.moonsetUtc, isNull);
      expect(formatMoonEvent(null, selectedDate, telugu: false), 'None');
      expect(formatMoonEvent(null, selectedDate, telugu: true), 'లేదు');
    });

    test('Amrit Kalam 9:12 PM - 10:36 PM', () {
      final amrit = requireDay().amritKalam;
      expect(amrit.length, 1);
      expect(localRange(amrit.single), '9:12 PM – 10:36 PM');
      expect(amrit.single.teluguName, 'అమృత కాలం');
    });

    test('Durmuhurta 11:53 AM - 12:37 PM, overlapping Abhijit', () {
      final durmuhurta = requireDay().durmuhurta;
      expect(durmuhurta.length, 1);
      expect(localRange(durmuhurta.single), '11:53 AM – 12:37 PM');
      expect(durmuhurta.single.teluguName, 'దుర్ముహూర్తం');

      // Wednesday Durmuhurta is day-muhurta 8, the same slot as
      // Abhijit Muhurta, so the two windows overlap by rule. Abhijit
      // comes from the NOAA-based MuhurtaCalculator (as on device),
      // Durmuhurta from the sweph sunrise/sunset; the exact instants
      // differ by seconds, the minute-rounded display is identical.
      final abhijit = MuhurtaCalculator.calculate(
        date: selectedDate,
        city: presetCities.first,
      ).periodById('abhijit');
      expect(
        '${formatTimeOfDay(abhijit.start)} – ${formatTimeOfDay(abhijit.end)}',
        '11:53 AM – 12:37 PM',
      );
      // Compare wall-clock times: Abhijit bounds are naive local
      // DateTimes, Durmuhurta bounds are UTC instants shown in
      // Asia/Kolkata.
      DateTime wallClock(DateTime utc) {
        final local = tz.TZDateTime.from(utc, location);
        return DateTime(
          local.year,
          local.month,
          local.day,
          local.hour,
          local.minute,
          local.second,
          local.millisecond,
        );
      }

      final start = wallClock(durmuhurta.single.startUtc);
      final end = wallClock(durmuhurta.single.endUtc);
      expect(start.isBefore(abhijit.end), isTrue);
      expect(end.isAfter(abhijit.start), isTrue);
      expect(
        localTime(durmuhurta.single.startUtc),
        formatTimeOfDay(abhijit.start),
      );
      expect(localTime(durmuhurta.single.endUtc), formatTimeOfDay(abhijit.end));
    });

    test('Varjyam 12:50 PM - 2:13 PM', () {
      final varjyam = requireDay().varjyam;
      expect(varjyam.length, 1);
      expect(localRange(varjyam.single), '12:50 PM – 2:13 PM');
      expect(varjyam.single.teluguName, 'వర్జ్యం');
    });
  }, skip: recordedSkip);

  group('Telugu labels for the Brief 2 rows', () {
    test('timing-section items carry Telugu names', () {
      MuhurtaItem itemById(String id) =>
          [...auspiciousItems, ...avoidItems].firstWhere((i) => i.id == id);
      expect(itemById('amrit').teluguName, 'అమృత కాలం');
      expect(itemById('durmuhurta').teluguName, 'దుర్ముహూర్తం');
      expect(itemById('varjyam').teluguName, 'వర్జ్యం');
    });

    test('none indicator and next-civil-date suffix are localized', () {
      expect(formatMoonEvent(null, selectedDate, telugu: true), 'లేదు');
      expect(formatMoonEvent(null, selectedDate, telugu: false), 'None');
      // A moon event after midnight is labelled with its civil date;
      // the month name must not fall back to English in Telugu mode.
      expect(
        formatMoonEvent(
          DateTime(2026, 12, 24, 5, 44),
          selectedDate,
          telugu: true,
        ),
        '5:44 AM, 24 డిసెంబర్',
      );
      expect(
        formatWindowRange(
          DateTime(2026, 12, 24, 0, 53),
          DateTime(2026, 12, 24, 2, 18),
          selectedDate,
          telugu: true,
        ),
        '12:53 AM, 24 డిసెంబర్ – 2:18 AM',
      );
      expect(
        formatWindowRange(
          DateTime(2026, 12, 24, 0, 53),
          DateTime(2026, 12, 24, 2, 18),
          selectedDate,
        ),
        '12:53 AM, 24 Dec – 2:18 AM',
      );
    });

    testWidgets('Panchang card renders Samvat/moon rows in Telugu', (
      tester,
    ) async {
      final panchang = requireDay();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: PanchangCard(
                date: selectedDate,
                telugu: true,
                day: panchang,
                location: location,
              ),
            ),
          ),
        ),
      );
      for (final label in [
        'విక్రమ సంవత్సరం',
        'శక సంవత్సరం',
        'కలి యుగం',
        'చంద్రోదయం',
        'చంద్రాస్తమయం',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(find.text('2083'), findsOneWidget);
      expect(find.text('1948'), findsOneWidget);
      expect(find.text('5127'), findsOneWidget);
      expect(find.text('5:01 PM'), findsOneWidget);
      // Moonset is None this Hindu day, localized, not English.
      expect(find.text('లేదు'), findsOneWidget);
      expect(find.text('None'), findsNothing);
      expect(find.text('Vikram Samvat'), findsNothing);
      expect(find.text('Moonrise'), findsNothing);
      expect(find.text('Moonset'), findsNothing);
    }, skip: recordedSkip);

    testWidgets('Panchang card renders Samvat/moon rows in English', (
      tester,
    ) async {
      final panchang = requireDay();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: PanchangCard(
                date: selectedDate,
                telugu: false,
                day: panchang,
                location: location,
              ),
            ),
          ),
        ),
      );
      for (final label in [
        'Vikram Samvat',
        'Shaka Samvat',
        'Kali Yuga',
        'Moonrise',
        'Moonset',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(find.text('2083'), findsOneWidget);
      expect(find.text('5:01 PM'), findsOneWidget);
      expect(find.text('None'), findsOneWidget);
    }, skip: recordedSkip);
  });
}
