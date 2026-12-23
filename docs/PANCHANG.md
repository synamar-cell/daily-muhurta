# Panchang engine

Moshier offline mode, Lahiri ayanamsa (default, configurable in the
engine), geocentric apparent longitudes. Tithi/Karana: Moon-Sun tropical
difference. Nakshatra/Yoga: sidereal. Transitions: bracketed scan plus
bisection in UTC. Vara/Hindu day: local sunrise. All Panchang
calculations are offline and support worldwide latitude, longitude and
IANA time zones. NOAA remains the Muhurta fallback. Swiss Ephemeris via
`sweph` is AGPL-3.0-only; see `NOTICE.md` and preserve third-party
notices when distributing.

## Lunar calendar stage

Amanta Masa, Purnimanta Masa, Adhika/Kshaya detection, Ritu and Ayana
are computed from AstronomyEngine longitudes only (Swiss Ephemeris
Moshier mode) and shown on the Panchang card in English and Telugu.

- Amanta month runs Amavasya to Amavasya and is named by the Sankranti
  (sidereal Sun ingress) inside it. Month index equals the sidereal
  sign entered: Mesha = Chaitra, Vrishabha = Vaishakha,
  Mithuna = Jyeshtha, Karka = Ashadha, Simha = Shravana,
  Kanya = Bhadrapada, Tula = Ashvina, Vrischika = Kartika,
  Dhanu = Margashira, Makara = Pushya, Kumbha = Magha,
  Meena = Phalguna.
- A lunation with no Sankranti ingress is Adhika Masa, named after the
  following month (the sign entered at the next ingress). A lunation
  with two ingresses is Kshaya Masa, named by the first ingress with
  the second month name skipped; traditions vary on Kshaya naming, so
  this convention is recorded here and remains open to Drik validation
  below.
- Purnimanta name equals the Amanta name in Shukla Paksha and is one
  month ahead in Krishna Paksha.
- Ritu comes from Amanta month pairs: Chaitra-Vaishakha Vasanta,
  Jyeshtha-Ashadha Grishma, Shravana-Bhadrapada Varsha,
  Ashvina-Kartika Sharad, Margashira-Pushya Hemanta,
  Magha-Phalguna Shishira.
- Ayana uses the sidereal convention: Makara to Mithuna is
  Uttarayana, Karka to Dhanu is Dakshinayana.
- Amavasya crossings (Moon-Sun elongation 0) and Sankranti crossings
  (sidereal Sun crossing multiples of 30 degrees) are found by
  bracketed scan plus bisection. Month determination uses exact
  instants; minute rounding is for display only. No Panchang values
  are fabricated or hardcoded for any date or city.
- Unit tests use a fake linear AstronomyEngine (normal naming,
  Krishna Paksha Purnimanta shift, synthetic Adhika with no ingress,
  synthetic Kshaya with two ingresses, Uttarayana/Dakshinayana, Ritu
  mapping) with no hardcoded real Panchang dates.

## Samvat, moonrise/moonset, Durmuhurta, Varjyam, Amrit Kalam

### Samvat

Vikram Samvat, Shaka Samvat and Kali Yuga year are shown on the
Panchang card in English and Telugu (విక్రమ సంవత్సరం, శక సంవత్సరం,
కలి యుగం). The year changes on Chaitra Shukla Pratipada — the start
of the Amanta lunation containing Mesha Sankranti (normally Chaitra)
— determined from the lunar calendar calculation above, not a fixed
Gregorian date. After Chaitra Shukla Pratipada in Gregorian year Y:
Vikram = Y + 57, Shaka = Y - 78, Kali = Y + 3101; before it, one
less each (so January dates use the previous Samvat). An Adhika
Chaitra contains no Mesha ingress and is not the year-start
lunation, so it neither increments early nor twice; the following
normal Chaitra increments exactly once.

Conventions: Chaitra-based (not Gujarati Kartika-based, not the
Indian national calendar 22 March Shaka); the Kali year is the
current/expired count as printed by Panchangas (5127 in 2026-27).

### Moonrise and moonset

Moonrise (చంద్రోదయం) and moonset (చంద్రాస్తమయం) are computed with
the AstronomyEngine rise/set support (Swiss Ephemeris Moshier) for
the Hindu day: sunrise to next sunrise, local time zone. The event
shown is the one inside that window; if it falls on the next civil
date it is labelled with that date (for example "5:39 AM, 23 Dec").
If no moonrise or moonset occurs in the Hindu day, a clear none
indicator is shown in both languages (None / లేదు) instead of a
made-up time; there is no fabricated fallback.

This differs from civil-date references by design: for Hyderabad,
civil-date listings give moonset 4:35 AM on 22 Dec 2026, which
belongs to the previous Hindu day; the Hindu day starting at
sunrise on 22 Dec 2026 contains moonrise about 3:56 PM on 22 Dec
and moonset about 5:39 AM on 23 Dec. The difference is the
convention, not an error.

### Durmuhurta

Durmuhurta (దుర్ముహూర్తం) is shown in the avoid timings. Day
muhurta is daylight/15 from sunrise; night muhurta is night/15 from
sunset. The weekday of the Hindu day selects the parts (1-indexed):

- Sunday: day 14
- Monday: day 9, day 12
- Tuesday: day 4, night 7
- Wednesday: day 8
- Thursday: day 6, day 12
- Friday: day 4, day 9
- Saturday: day 1, day 2 (adjacent; displayed as two rows)

Windows are computed exactly from the app's own sunrise, sunset and
next sunrise; minute rounding is for display only, so small minute
differences from references using rounded sunrise/sunset are
expected. For Hyderabad on Tuesday 22 Dec 2026 (sunrise 6:42 AM,
sunset 5:47 PM) this gives about 8:55-9:39 AM and about
10:57-11:49 PM.

### Varjyam and Amrit Kalam

Amrit Kalam (అమృత కాలం) is shown in the auspicious timings and
Varjyam (వర్జ్యం) in the avoid timings. Each nakshatra is reckoned
as 60 ghatis scaled to its real duration (Moon entry to Moon exit,
from the nakshatra transition calculation); each window is 4
ghatis. Starting ghati by nakshatra (Amrit, Varjyam):

Ashwini 42,50; Bharani 48,24; Krittika 54,30; Rohini 52,40;
Mrigashira 38,14; Ardra 35,21; Punarvasu 54,30; Pushya 44,20;
Ashlesha 56,32; Magha 54,30; Purva Phalguni 44,20;
Uttara Phalguni 42,18; Hasta 45,21; Chitra 44,20; Swati 38,14;
Vishakha 38,14; Anuradha 34,10; Jyeshtha 38,14;
Mula 44,20 and 56 (two Varjyam windows); Purva Ashadha 48,24;
Uttara Ashadha 44,20; Shravana 34,10; Dhanishta 34,10;
Shatabhisha 42,18; Purva Bhadrapada 40,16;
Uttara Bhadrapada 48,24; Revati 54,30.

Source note: Amrita/Tyajya ghati tables as printed in Prashnamarga
and almanacs; Anuradha Amrit 34 (almanac value), Ardra/Hasta/Mula
Varjyam almanac values, Mula has two Varjyam windows. These
traditional lookup tables are rules, not hardcoded results.

Every nakshatra intersecting the Hindu day is considered, not only
the sunrise nakshatra, so windows after a nakshatra change are not
missed. Every window beginning inside the Hindu day (sunrise to
next sunrise) is shown, labelled with its civil date if it begins
after midnight; a window may end after next sunrise and is still
shown if it begins inside. For Hyderabad, Hindu day starting
22 Dec 2026, the recorded reference is Amrit Kalam about
8:36-10:02 AM (Krittika) and about 5:07-6:32 AM on 23 Dec
(Rohini), and Varjyam about 12:53-2:17 AM on 23 Dec (Rohini),
allowing a few minutes tolerance for the nakshatra duration
method.

## Recorded reference

Recorded from on-device verification, Hyderabad 17.3841, 78.4564,
Asia/Kolkata, Lahiri ayanamsa, minute rounding for display, exact
instants for month determination:

- 22 Dec 2026: sunrise 6:42 AM, sunset 5:47 PM, Shukla Trayodashi
  until 2:24 PM, Krittika (4) until 10:46 AM, Sadhya Yoga, Taitila
  Karana; Telugu rendering verified on device.
- Rahu Kala 3:01-4:24 PM, Yamaganda 9:28-10:51 AM,
  Gulika Kala 12:14-1:38 PM, verified against independent calculation.
- Amanta month Margashira, Purnimanta month Margashira, Ritu Hemanta,
  Ayana Dakshinayana (sidereal convention).
- Samvat: Vikram 2083, Shaka 1948, Kali 5127.
- Moonrise about 3:56 PM on 22 Dec; moonset about 5:39 AM on
  23 Dec (Hindu-day window; civil-date moonset 4:35 AM on 22 Dec
  belongs to the previous Hindu day).
- Durmuhurta about 8:55-9:39 AM and about 10:57-11:49 PM.
- Amrit Kalam about 8:36-10:02 AM (Krittika) and about
  5:07-6:32 AM on 23 Dec (Rohini); Varjyam about 12:53-2:17 AM on
  23 Dec (Rohini).

Recorded from on-device verification, Hyderabad (app-city
coordinates 17.3850, 78.4867; the 17.3841, 78.4564 reference gives
the same minute-rounded values), Asia/Kolkata, Lahiri ayanamsa,
minute rounding for display, Hindu day sunrise to next sunrise
(not midnight to midnight) for moonrise/moonset:

- 23 Dec 2026: Vikram Samvat 2083, Shaka Samvat 1948, Kali Yuga
  5127.
- Moonrise 5:01 PM; Moonset None (the morning moonset falls before
  sunrise and the next after the following sunrise, so no moonset
  occurs in this Hindu day).
- Amrit Kalam 9:12-10:36 PM.
- Durmuhurta 11:53 AM-12:37 PM, overlapping Abhijit Muhurta
  (Wednesday Durmuhurta is day-muhurta 8, the Abhijit slot).
- Varjyam 12:50-2:13 PM.

These values are locked in by
`test/hyderabad_2026_12_23_test.dart`, which runs the real Swiss
Ephemeris engine. `flutter test` does not bundle the native sweph
library, so CI compiles `libsweph.so` from the sweph package
sources before running tests; locally, place a compiled
`libsweph.so` in the repository root or those recorded-value tests
skip with a stated reason. Telugu labels for the Samvat,
moonrise/moonset, Amrit Kalam, Durmuhurta and Varjyam rows
(including the localized none indicator లేదు and Telugu month
names in next-civil-date suffixes) are asserted in the same test
file.

## Open validation

The following are open until each is checked against a Drik reference,
with location, IANA timezone, ayanamsa and rounding recorded. Do not
invent reference values:

- Kshaya Masa naming (including the first-ingress convention above)
  and boundaries, including real-date Kshaya validation.
- Non-India location validation.

Adhika Masa (Adhika Shravana, 25 Jul 2023) and the Krishna Paksha
Purnimanta shift (28 Dec 2026, Margashira/Pushya) were verified on
device and are no longer open.

## Build note: flutter_web_plugins

`pubspec.yaml` declares `flutter_web_plugins` (from the Flutter SDK)
even though app code never imports it. The `sweph` package registers
a web plugin whose generated registrant imports
`package:flutter_web_plugins/flutter_web_plugins.dart`, but sweph does
not declare that dependency itself, so `flutter build web` fails
without it. Remove this line only after sweph declares the dependency
upstream and a web build passes without it.
