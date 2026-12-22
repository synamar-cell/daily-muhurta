# Panchang engine

Moshier offline mode, Lahiri ayanamsa, geocentric apparent longitudes. Tithi/Karana: Moon-Sun tropical difference. Nakshatra/Yoga: sidereal. Transitions: bracketed bisection in UTC. Vara/Hindu day: local sunrise. Calendar conventions (Amanta/Purnimanta, Adhika, Ritu, Ayana) require Drik Ganita validation with location, IANA timezone, ayanamsa and rounding recorded before regional claims. NOAA remains Muhurta fallback.

## Build note: flutter_web_plugins

`pubspec.yaml` declares `flutter_web_plugins` (from the Flutter SDK)
even though app code never imports it. The `sweph` package registers
a web plugin whose generated registrant imports
`package:flutter_web_plugins/flutter_web_plugins.dart`, but sweph does
not declare that dependency itself, so `flutter build web` fails
without it. Remove this line only after sweph declares the dependency
upstream and a web build passes without it.
