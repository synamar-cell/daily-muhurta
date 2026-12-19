import 'package:flutter_test/flutter_test.dart';
import 'package:daily_muhurta/services/daylight_segment_calculator.dart';

void main() {
  test('splits daylight into eight equal segments', () {
    final sunrise = DateTime.utc(2026, 12, 15, 1, 0);
    final sunset = DateTime.utc(2026, 12, 15, 13, 0);
    final result = DaylightSegmentCalculator.calculate(
      sunrise: sunrise,
      sunset: sunset,
      segment: 1,
    );
    expect(result.start, sunrise);
    expect(result.end, DateTime.utc(2026, 12, 15, 2, 30));
  });

  test('rejects segment outside 1 to 8', () {
    expect(
      () => DaylightSegmentCalculator.calculate(
        sunrise: DateTime.utc(2026, 1, 1, 1),
        sunset: DateTime.utc(2026, 1, 1, 13),
        segment: 9,
      ),
      throwsArgumentError,
    );
  });
}
