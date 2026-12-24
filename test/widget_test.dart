import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/models/weather.dart';

void main() {
  test('Weather.fromOpenMeteo lit une réponse Open-Meteo', () {
    final json = {
      'latitude': 5.36,
      'longitude': -4.0,
      'current': {
        'temperature_2m': 28.4,
        'apparent_temperature': 32,
        'relative_humidity_2m': 78,
        'weathercode': 2,
        'wind_speed_10m': 12.5,
        'is_day': 1,
      },
      'daily': {
        'time': ['2026-12-24', '2026-12-25'],
        'weathercode': [2, 61],
        'temperature_2m_max': [31.0, 29],
        'temperature_2m_min': [24.5, 23.0],
        'sunrise': ['2026-12-24T06:12', '2026-12-25T06:13'],
        'sunset': ['2026-12-24T18:05', '2026-12-25T18:06'],
      },
    };

    final w = Weather.fromOpenMeteo(json, 'Abidjan');

    expect(w.cityName, 'Abidjan');
    expect(w.temperature, 28.4);
    expect(w.feelsLike, 32.0); // entier JSON converti en double
    expect(w.humidity, 78);
    expect(w.isDay, isTrue);
    expect(w.sunrise, DateTime(2026, 12, 24, 6, 12));
    expect(w.forecast, hasLength(2));
    expect(w.forecast[1].weatherCode, 61);
    expect(w.forecast[1].maxTemp, 29.0);
  });
}
