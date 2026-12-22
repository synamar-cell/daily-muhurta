import 'package:flutter_test/flutter_test.dart';
import 'package:daily_muhurta/services/astronomy_engine.dart';
import 'package:daily_muhurta/services/panchang_calculator.dart';
import 'package:daily_muhurta/services/panchang_names.dart';

class Fake extends AstronomyEngine {
  double sun = 0, moon = 0;
  @override
  Future<void> initialize() async {}
  @override
  void dispose() {}
  @override
  double sunTropicalLongitude(DateTime t) =>
      norm360(sun + t.difference(DateTime.utc(2026)).inMinutes / 1440);
  @override
  double moonTropicalLongitude(DateTime t) =>
      norm360(moon + t.difference(DateTime.utc(2026)).inMinutes * 0.55 / 60);
  @override
  double ayanamsa(DateTime t) => 24;
  @override
  DateTime? sunriseUtc(DateTime s, double a, double b) => s;
  @override
  DateTime? sunsetUtc(DateTime s, double a, double b) => s;
  @override
  DateTime? moonriseUtc(DateTime s, double a, double b) => s;
  @override
  DateTime? moonsetUtc(DateTime s, double a, double b) => s;
}

void main() {
  test('tables', () {
    expect(tithiNames.length, 30);
    expect(nakshatraNames.length, 27);
    expect(yogaNames.length, 27);
    expect(karanaSequence.length, 60);
    expect(karanaSequence[0][0], 'Kimstughna');
    expect(karanaSequence[57][0], 'Shakuni');
    expect(karanaSequence[59][0], 'Naga');
  });
  test('boundaries', () {
    final f = Fake()..moon = 13;
    final c = PanchangCalculator(f);
    final t = DateTime.utc(2026, 1, 1, 12);
    expect(c.tithiAt(t).index, 1);
    expect(c.karanaAt(t).index, 3);
    expect(c.tithiAt(t).endUtc.isAfter(t), true);
  });
  test('pada', () {
    final f = Fake()..moon = 34;
    final n = PanchangCalculator(f).nakshatraAt(DateTime.utc(2026, 1, 1));
    expect(n.index, 0);
    expect(n.pada, 4);
  });
}
