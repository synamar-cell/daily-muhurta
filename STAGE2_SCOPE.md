# Stage 2 scope

This starter establishes the Flutter Android/Web project and a testable daylight-segment rule module.

## Included
- Flutter Material 3 app shell
- English/Telugu labels for requested Muhurta items
- Date selection and Today action
- Hyderabad display default
- Daylight eighth-segment calculation helper
- Unit tests for segment math
- GitHub Actions workflow for tests, APK and web artifacts
- Phone-only setup instructions

## Not included
- Sunrise/sunset astronomical computation
- Tithi, Nakshatra, Yoga, Karana or Telugu masa
- Verified Brahma, Abhijit, Vijaya, Sandhya, Godhuli or Nishita rules
- Actual timing output
- Notifications, ads, Supabase, location permissions or home-screen widget

## Next required engineering decision
Select a legally usable ephemeris/astronomy implementation and obtain a verified Telugu Panchang reference dataset. Complete calculation QA before showing times as authoritative.
