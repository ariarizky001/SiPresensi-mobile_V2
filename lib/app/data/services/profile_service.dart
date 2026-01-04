import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import '../models/profile_model.dart';
import 'dart:convert';
import './api_service.dart';
import './storage_service.dart';

class ProfileService extends GetxService {
  final _storage = GetStorage();
  ProfileModel? _cachedProfile;
  DateTime? _lastFetchTime;
  static const Duration _cacheExpiry = Duration(minutes: 5);

  Future<ProfileModel?> getProfile() async {
    try {
      // Check cache first
      if (_cachedProfile != null && 
          _lastFetchTime != null && 
          DateTime.now().difference(_lastFetchTime!) < _cacheExpiry) {
        print('Returning cached profile');
        return _cachedProfile;
      }

      final token = StorageService.getToken();
      print('Token from storage: $token'); // Debug print

      if (token == null || token.isEmpty) {
        print('No token found in storage');
        return null;
      }

      print('Making request to: ${ApiService.baseUrl}/me'); // Debug print
      final response = await http.get(
        Uri.parse('${ApiService.baseUrl}/me'),
        headers: ApiService.getAuthHeaders(token),
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Request timeout - Server tidak merespons');
        },
      );

      print('Profile Response Status: ${response.statusCode}'); // Debug print
      print('Profile Response Body: ${response.body}'); // Debug print

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        print('Profile Response Data: $responseData'); // Debug log
        
        if (responseData['data'] != null) {
          final profileData = responseData['data'];
          print('Profile Data: $profileData'); // Debug log
          
          // Debug pegawai_data
          if (profileData['pegawai_data'] != null) {
            print('Pegawai Data: ${profileData['pegawai_data']}');
            if (profileData['pegawai_data']['unit_kerja'] != null) {
              print('Unit Kerja: ${profileData['pegawai_data']['unit_kerja']}');
            }
          }
          
          _cachedProfile = ProfileModel.fromJson(profileData);
          _lastFetchTime = DateTime.now();
          print('Parsed Profile - Unit Kerja: ${_cachedProfile?.unitKerja}, Jabatan: ${_cachedProfile?.jabatan}');
          return _cachedProfile;
        } else {
          print('No data field in response');
          return null;
        }
      } else if (response.statusCode == 401) {
        print('Unauthorized access - token might be invalid');
        // Clear token and redirect to login
        await StorageService.clearAll();
        Get.offAllNamed('/login');
        return null;
      } else {
        print('Error response: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error getting profile: $e');
      return null;
    }
  }

  Future<bool> updateProfile({
    required String name,
    required String email,
    required String username,
  }) async {
    try {
      final token = StorageService.getToken();
      if (token == null) return false;

      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/profile/update'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'name': name,
          'email': email,
          'username': username,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating profile: $e');
      return false;
    }
  }

  Future<bool> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      final token = StorageService.getToken();
      if (token == null) return false;

      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/profile/password'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'current_password': currentPassword,
          'new_password': newPassword,
          'confirm_password': confirmPassword,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating password: $e');
      return false;
    }
  }

  Future<bool> logout() async {
    try {
      final token = StorageService.getToken();
      print('Logout - Token from storage: $token'); // Debug log
      
      if (token == null) {
        print('Logout - No token found, cannot logout');
        return false;
      }

      print('Logout - Making request to: ${ApiService.baseUrl}/logout'); // Debug log
      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/logout'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      print('Logout - Response status: ${response.statusCode}'); // Debug log
      print('Logout - Response body: ${response.body}'); // Debug log

      if (response.statusCode == 200) {
        // Clear stored data after successful logout
        await StorageService.clearAll();
        print('Logout - Successfully cleared storage'); // Debug log
        return true;
      } else {
        print('Logout failed with status: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Error during logout: $e');
      return false;
    }
  }

  // Clear cached profile (useful after logout or profile update)
  void clearCache() {
    _cachedProfile = null;
    _lastFetchTime = null;
  }
}
