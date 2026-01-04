import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../models/office_location_model.dart';
import 'api_service.dart';

class LocationService extends GetxService {
  final ApiService _apiService = Get.find<ApiService>();
  final _box = GetStorage();
  final String _key = 'office_locations';

  // Cached locations
  final locations = <OfficeLocationModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadFromStorage();
  }

  // Load locations from local storage
  void _loadFromStorage() {
    try {
      final storedData = _box.read(_key);
      if (storedData != null) {
        final List<dynamic> jsonList = json.decode(storedData);
        locations.assignAll(
          jsonList.map((json) => OfficeLocationModel.fromJson(json)).toList(),
        );
      }
    } catch (e) {
      print('Error loading locations from storage: $e');
    }
  }

  // Save locations to local storage
  Future<void> _saveToStorage() async {
    try {
      final jsonList = locations.map((location) => location.toJson()).toList();
      await _box.write(_key, json.encode(jsonList));
    } catch (e) {
      print('Error saving locations to storage: $e');
    }
  }

  // Fetch active locations from API
  Future<List<OfficeLocationModel>> fetchActiveLocations() async {
    try {
      final response = await _apiService.get('/lokasi');
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);
        final List<dynamic> data = jsonData['data'];
        final locationsList =
            data.map((json) => OfficeLocationModel.fromJson(json)).toList();

        // Update cache
        locations.assignAll(locationsList);
        await _saveToStorage();

        return locationsList;
      }
      return [];
    } catch (e) {
      print('Error fetching locations: $e');
      return [];
    }
  }

  // Check if coordinates are within allowed radius using backend validation
  Future<Map<String, dynamic>> validateLocation(double latitude, double longitude) async {
    try {
      print('🔍 Validating location: $latitude, $longitude');
      
      final response = await _apiService.post('/lokasi/validate', {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
      });
      
      print('📍 Location validation response: ${response.statusCode}');
      print('📍 Response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'within_radius': data['within_radius'] ?? false,
          'distance_meters': data['distance_meters'] ?? 0.0,
          'allowed_radius': data['allowed_radius'] ?? 100,
          'office_location': data['office_location'] ?? {},
          'message': data['message'] ?? 'Location validation completed',
        };
      } else {
        return {
          'success': false,
          'within_radius': false,
          'distance_meters': 0.0,
          'allowed_radius': 100,
          'office_location': {},
          'message': 'Failed to validate location',
        };
      }
    } catch (e) {
      print('❌ Error validating location: $e');
      return {
        'success': false,
        'within_radius': false,
        'distance_meters': 0.0,
        'allowed_radius': 100,
        'office_location': {},
        'message': 'Error occurred while validating location',
      };
    }
  }

  // Legacy method for backward compatibility
  Future<bool> checkLocation(double latitude, double longitude) async {
    final result = await validateLocation(latitude, longitude);
    return result['within_radius'] ?? false;
  }

  // Get cached locations
  List<OfficeLocationModel> getLocations() {
    return locations;
  }

  // Get active locations only
  List<OfficeLocationModel> getActiveLocations() {
    return locations.where((location) => location.digunakan).toList();
  }
}
