import 'package:flutter_test/flutter_test.dart';
import 'package:daily_muhurta/services/solar_calculator.dart';

void main() {
  group('SolarCalculator', () {
    test('Hyderabad 21 Dec 2026 sunrise/sunset within 3 minutes of reference',
        () {
      final result = SolarCalculator.sunriseSunset(
        date: DateTime(2026, 12, 21),
        latitude: 17.3850,
        longitude: 78.4867,
        utcOffsetHours: 5.5,
      );

      final expectedSunrise = DateTime(2026, 12, 21, 6, 41);
      final expectedSunset = DateTime(2026, 12, 21, 17, 47);

      expect(
        result.sunrise.difference(expectedSunrise).inMinutes.abs(),
        lessThanOrEqualTo(3),
        reason: 'Sunrise was ${result.sunrise}, expected about 06:41 IST',
      );
      expect(
        result.sunset.difference(expectedSunset).inMinutes.abs(),
        lessThanOrEqualTo(3),
        reason: 'Sunset was ${result.sunset}, expected about 17:47 IST',
      );
    });

    test('sunset is after sunrise and day length is seasonal', () {
      final winter = SolarCalculator.sunriseSunset(
        date: DateTime(2026, 12, 21),
        latitude: 17.3850,
        longitude: 78.4867,
        utcOffsetHours: 5.5,
      );
      final summer = SolarCalculator.sunriseSunset(
        date: DateTime(2026, 6, 21),
        latitude: 17.3850,
        longitude: 78.4867,
        utcOffsetHours: 5.5,
      );

      expect(winter.sunset.isAfter(winter.sunrise), isTrue);
      expect(
        summer.sunset.difference(summer.sunrise),
        greaterThan(winter.sunset.difference(winter.sunrise)),
      );
    });
  });
}
