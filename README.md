# Daily Muhurta

A bilingual (English / Telugu) Flutter app that shows daily panchang
timings — sunrise, sunset, auspicious muhurtas and timings to avoid —
calculated entirely offline on the device. No internet connection or
external API is needed.

## Features

- Sunrise and sunset for the selected date and city
- Auspicious timings: Brahma Muhurta, Pratah Sandhya, Abhijit Muhurta,
  Vijaya Muhurta, Godhuli Bela and Sayam Sandhya
- Timings to avoid: Rahu Kala, Yamaganda, Gulika Kala and Nishita Kala
- Preset cities: Hyderabad (default), Vijayawada, Visakhapatnam,
  Chennai, Bengaluru, Mumbai and Delhi — all in IST (UTC+5:30)
- Date picker and a Today button
- English / Telugu language toggle
- The period active right now is highlighted with a "Now" badge when
  viewing today's date
- Dark navy/green Material 3 theme
- Works fully offline; no location permission required

## Install (Android)

**Easiest — Komi Store:** install [Komi Store](https://komistore.app/),
search for **Daily Muhurta** (by `synamar-cell`), and tap Install.
Updates arrive through Komi Store automatically.

**Direct APK:** download `Daily-Muhurta-<version>.apk` from this repo's
[Releases](../../releases) page and open it. Your phone may warn about
installing outside the Play Store — only continue if the file came from
this official release page.

The app works fully offline and requests no Android permissions.

Release APKs are signed with this certificate (SHA-256):
`C4:CE:C2:EF:55:68:A8:7E:24:16:8F:93:B4:E4:8E:59:51:03:43:D3:D8:36:9D:C2:7D:2E:14:13:29:EF:25:4A`

## How the timings are calculated

Sunrise and sunset are computed with the NOAA-style astronomical
algorithm (solar zenith 90.833°, accounting for atmospheric refraction
and the sun's apparent disc) in pure Dart — see
`lib/services/solar_calculator.dart`.

All muhurta timings are then derived from sunrise and sunset
(`lib/services/muhurta_calculator.dart`):

| Timing | Rule |
| --- | --- |
| Brahma Muhurta | 14th of 15 muhurtas of the night before (previous sunset → sunrise) |
| Pratah Sandhya | 15th of 15 muhurtas of the night before |
| Abhijit Muhurta | 8th of 15 muhurtas of the day (sunrise → sunset) |
| Vijaya Muhurta | 11th of 15 muhurtas of the day |
| Godhuli Bela | Sunset ± 12 minutes |
| Sayam Sandhya | Sunset −24 to +24 minutes |
| Rahu Kala | Traditional weekday eighth-of-daylight segment |
| Yamaganda | Traditional weekday eighth-of-daylight segment |
| Gulika Kala | Traditional weekday eighth-of-daylight segment |
| Nishita Kala | 8th of 15 muhurtas of the coming night (sunset → next sunrise) |

> **Disclaimer:** Timings are calculated astronomically for the
> selected city's coordinates and may differ by a minute or two from
> printed panchangams, which may use slightly different locations,
> conventions or rounding. For important religious decisions, please
> cross-check with your family panchangam or priest.

Example (Hyderabad, Monday 21 December 2026): sunrise 6:41 AM,
sunset 5:47 PM, Brahma Muhurta ≈ 4:58–5:50 AM,
Abhijit ≈ 11:52 AM–12:36 PM, Rahu Kala ≈ 8:04–9:28 AM.

## Building

### Android APK via GitHub Actions (no computer needed)

1. Put this project at the root of your GitHub repository
   (`pubspec.yaml`, `lib/`, `test/`, `android/`, `web/` and
   `.github/workflows/build.yml` at the top level).
2. Push to the `main` branch, or open the repository's **Actions** tab,
   select **Build Daily Muhurta** and tap **Run workflow**.
3. Wait for the green success tick, open the completed run, and under
   **Artifacts** download `daily-muhurta-android-apk`.
4. Unzip it on your phone and tap `app-release.apk` to install
   (approve installation from your browser/files app if Android asks).

The workflow also runs the tests and builds the web version, uploaded
as the `daily-muhurta-web` artifact.

### Locally

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release   # Android
flutter build web --release   # Web
```

## Project structure

- `lib/main.dart` — app entry point and theme
- `lib/screens/home_screen.dart` — main screen
- `lib/models/city.dart` — preset cities with coordinates
- `lib/models/muhurta_item.dart` — timing names (English/Telugu)
- `lib/services/solar_calculator.dart` — sunrise/sunset algorithm
- `lib/services/muhurta_calculator.dart` — muhurta rules
- `lib/services/daylight_segment_calculator.dart` — Rahu/Yamaganda/
  Gulika eighth-segment rules
- `test/` — unit tests, including Hyderabad reference values

Version 1.0.0+1.
