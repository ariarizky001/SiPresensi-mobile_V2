import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/jamkerja_model.dart';
import './api_service.dart';
import './storage_service.dart';

class JamKerjaService {
  static List<JamKerjaModel>? _cachedSchedules;
  static DateTime? _lastFetchTime;
  static const Duration _cacheExpiry = Duration(minutes: 10);

  static Future<List<JamKerjaModel>> getJamKerja() async {
    // Check cache first
    if (_cachedSchedules != null && 
        _lastFetchTime != null && 
        DateTime.now().difference(_lastFetchTime!) < _cacheExpiry) {
      print('Returning cached jam kerja schedules');
      return _cachedSchedules!;
    }
    try {
      final token = StorageService.getToken();
      if (token == null) {
        throw Exception('Token not found');
      }

      final response = await http.get(
        Uri.parse('${ApiService.baseUrl}/jamkerja'),
        headers: ApiService.getAuthHeaders(token),
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Request timeout - Server tidak merespons');
        },
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['status'] == 'success' &&
            responseData['data'] != null) {
          final List<dynamic> data = responseData['data'];
          _cachedSchedules = data.map((json) => JamKerjaModel.fromJson(json)).toList();
          _lastFetchTime = DateTime.now();
          return _cachedSchedules!;
        }
      }
      return [];
    } catch (e) {
      print('Error getting work hours: $e');
      return [];
    }
  }

  static String getCurrentDayName() {
    final now = DateTime.now();
    final days = [
      'Minggu',
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu'
    ];
    return days[now.weekday % 7];
  }

  static Future<JamKerjaModel?> getTodaySchedule(
      List<JamKerjaModel> schedules) async {
    final today = getCurrentDayName();
    try {
      return schedules.firstWhere((schedule) => schedule.hari == today);
    } catch (e) {
      print('No schedule found for today ($today)');
      return null;
    }
  }

  // Clear cached schedules (useful after logout)
  static void clearCache() {
    _cachedSchedules = null;
    _lastFetchTime = null;
  }
}
