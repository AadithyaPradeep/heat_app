import 'package:dio/dio.dart';
import '../models/heat_reading.dart';

class ApiService {
  // IMPORTANT: Change this for your test environment.
  // Android emulator -> 10.0.2.2; iOS simulator -> 127.0.0.1;
  // physical phone -> your computer's LAN IP; production -> HTTPS URL.
  static const String baseUrl = String.fromEnvironment(
    'HEAT_API_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 12),
      headers: {'Accept': 'application/json'},
    ),
  );

  Future<HeatReading> getCurrentHeat({
    required double latitude,
    required double longitude,
  }) async {
    final response = await _dio.get(
      '/api/heat/current',
      queryParameters: {'lat': latitude, 'lon': longitude},
    );
    return HeatReading.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }
}
