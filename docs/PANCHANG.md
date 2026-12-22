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

## Open validation

The following are open until each is checked against a Drik reference,
with location, IANA timezone, ayanamsa and rounding recorded. Do not
invent reference values:

- Adhika Masa naming and boundaries.
- Kshaya Masa naming (including the first-ingress convention above)
  and boundaries.
- Krishna Paksha Purnimanta shift, including in Adhika/Kshaya months.
- Non-India location validation.

## Build note: flutter_web_plugins

`pubspec.yaml` declares `flutter_web_plugins` (from the Flutter SDK)
even though app code never imports it. The `sweph` package registers
a web plugin whose generated registrant imports
`package:flutter_web_plugins/flutter_web_plugins.dart`, but sweph does
not declare that dependency itself, so `flutter build web` fails
without it. Remove this line only after sweph declares the dependency
upstream and a web build passes without it.
