import 'dart:convert';
import 'package:get/get.dart';
import 'api_service.dart';

class DeviceService extends GetxService {
  final ApiService _apiService = Get.find<ApiService>();

  // Reset device binding untuk admin
  Future<Map<String, dynamic>> resetDeviceBinding(int userId) async {
    try {
      print('Resetting device binding for user ID: $userId');
      
      final response = await _apiService.post('/reset-device', {
        'user_id': userId,
      });

      print('Reset device response status: ${response.statusCode}');
      print('Reset device response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message': data['message'] ?? 'Device binding berhasil direset',
          'data': data,
        };
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal mereset device binding',
          'data': data,
        };
      }
    } catch (e) {
      print('Reset device error: $e');
      return {
        'success': false,
        'message': 'Error occurred: ${e.toString()}',
        'data': null,
      };
    }
  }

  // Logout dan revoke token
  Future<Map<String, dynamic>> logout() async {
    try {
      print('Logging out user');
      
      final response = await _apiService.post('/logout', {});

      print('Logout response status: ${response.statusCode}');
      print('Logout response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message': data['message'] ?? 'Logout berhasil',
          'data': data,
        };
      } else {
        final data = jsonDecode(response.body);
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal logout',
          'data': data,
        };
      }
    } catch (e) {
      print('Logout error: $e');
      return {
        'success': false,
        'message': 'Error occurred: ${e.toString()}',
        'data': null,
      };
    }
  }
}
