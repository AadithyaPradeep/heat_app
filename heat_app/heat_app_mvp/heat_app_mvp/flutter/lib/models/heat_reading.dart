/// Normalized weather response from the Python backend.
class HeatReading {
  final double latitude;
  final double longitude;
  final double? temperatureC;
  final double? humidityPct;
  final double? apparentTemperatureC;
  final double? windSpeedKmh;
  final String? observedAt;
  final String source;
  final String sourceType;
  final String advisory;
  final String advisoryNote;

  const HeatReading({
    required this.latitude,
    required this.longitude,
    this.temperatureC,
    this.humidityPct,
    this.apparentTemperatureC,
    this.windSpeedKmh,
    this.observedAt,
    required this.source,
    required this.sourceType,
    required this.advisory,
    required this.advisoryNote,
  });

  factory HeatReading.fromJson(Map<String, dynamic> json) {
    double? number(String key) {
      final value = json[key];
      return value is num ? value.toDouble() : null;
    }

    return HeatReading(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      temperatureC: number('temperature_c'),
      humidityPct: number('relative_humidity_pct'),
      apparentTemperatureC: number('apparent_temperature_c'),
      windSpeedKmh: number('wind_speed_kmh'),
      observedAt: json['observed_at'] as String?,
      source: json['source'] as String? ?? 'Unknown',
      sourceType: json['source_type'] as String? ?? 'estimate',
      advisory: json['advisory'] as String? ?? 'Unknown',
      advisoryNote: json['advisory_note'] as String? ?? '',
    );
  }
}
