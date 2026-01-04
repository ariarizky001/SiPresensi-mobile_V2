import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/login_response_model.dart';
// import 'package:get/get.dart';
import './storage_service.dart';
import 'package:get/get.dart';
import './auth_service.dart';
import 'package:device_info_plus/device_info_plus.dart';

// Global HTTP client with connection pooling
final http.Client _httpClient = http.Client();

class ApiService extends GetxService {
  static const String baseUrl =
      'http://192.168.1.45:8000/api'; // URL for kos gilang
  // static const String baseUrl = 'https://api.example.com'; // Production URL

  // Get headers including authorization
  Map<String, String> getHeaders() {
    final token = StorageService.getToken();
    print('Using token for request: $token'); // Debug log

    if (token == null || token.isEmpty) {
      print('Token is empty, redirecting to login'); // Debug log
      Get.offAllNamed('/login');
      throw Exception('No token found');
    }

    return {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
  }

  // Get device IMEI/ID
  Future<String> getDeviceIMEI() async {
    try {
      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;

      // Use Android ID as device identifier
      String deviceId = androidInfo.id;

      // Validate device ID
      if (deviceId.isEmpty || deviceId.length < 10) {
        print('Android ID is empty or too short: $deviceId');
        // Generate fallback device ID
        deviceId = 'DEVICE_${DateTime.now().millisecondsSinceEpoch}';
      }

      print('Generated Device ID: $deviceId');
      return deviceId;
    } catch (e) {
      print('Error getting device ID: $e');
      // Generate fallback device ID
      String fallbackId = 'FALLBACK_${DateTime.now().millisecondsSinceEpoch}';
      print('Using fallback Device ID: $fallbackId');
      return fallbackId;
    }
  }

  Future<LoginResponseModel> login(String emailOrNik, String password) async {
    try {
      String deviceIMEI = await getDeviceIMEI();
      print('🌐 API LOGIN - Email/NIK: $emailOrNik | Device: $deviceIMEI');

      Map<String, dynamic> requestBody = {
        'email': emailOrNik,
        'password': password,
        'device_imei': deviceIMEI,
      };

      final stopwatch = Stopwatch()..start();
      final response = await _httpClient
          .post(
        Uri.parse('$baseUrl/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(requestBody),
      )
          .timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Request timeout - Server tidak merespons');
        },
      );

      stopwatch.stop();
      print(
          '📡 API RESPONSE - Status: ${response.statusCode} | Time: ${stopwatch.elapsedMilliseconds}ms');

      if (response.statusCode == 200 ||
          response.statusCode == 401 ||
          response.statusCode == 403) {
        final data = jsonDecode(response.body);
        final loginResponse = LoginResponseModel.fromJson(data);

        if (loginResponse.success) {
          print(
              '✅ API SUCCESS - Token: ${loginResponse.accessToken} | User: ${loginResponse.user?.name}');
        } else {
          print('❌ API FAILED - ${loginResponse.message}');
        }

        return loginResponse;
      } else if (response.statusCode == 422) {
        // Handle validation errors
        final data = jsonDecode(response.body);
        String errorMessage = 'Validation error occurred';

        if (data['message'] != null) {
          errorMessage = data['message'];
        } else if (data['errors'] != null) {
          // Extract first error message
          Map<String, dynamic> errors = data['errors'];
          if (errors.isNotEmpty) {
            String firstField = errors.keys.first;
            List<dynamic> fieldErrors = errors[firstField];
            if (fieldErrors.isNotEmpty) {
              errorMessage = fieldErrors.first.toString();
            }
          }
        }

        print('⚠️ VALIDATION ERROR - $errorMessage');
        return LoginResponseModel(
          success: false,
          message: errorMessage,
          accessToken: '',
          tokenType: 'Bearer',
        );
      } else {
        print('💥 SERVER ERROR - ${response.statusCode}');
        return LoginResponseModel(
          success: false,
          message: 'Server error occurred',
          accessToken: '',
          tokenType: 'Bearer',
        );
      }
    } catch (e) {
      print('💥 NETWORK ERROR - $e');
      return LoginResponseModel(
        success: false,
        message: 'Error occurred: ${e.toString()}',
        accessToken: '',
        tokenType: 'Bearer',
      );
    }
  }

  // Add token to headers for authenticated requests
  static Map<String, String> getAuthHeaders(String token) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Add post method for authenticated requests
  Future<http.Response> post(String endpoint, Map<String, dynamic> body) async {
    final token = StorageService.getToken();
    if (token == null) throw Exception('No token found');

    final response = await _httpClient
        .post(
      Uri.parse('$baseUrl$endpoint'),
      headers: getAuthHeaders(token),
      body: jsonEncode(body),
    )
        .timeout(
      const Duration(seconds: 30),
      onTimeout: () {
        throw Exception('Request timeout - Server tidak merespons');
      },
    );

    return response;
  }

  // Add get method for authenticated requests
  Future<http.Response> get(String endpoint) async {
    print('Making GET request to: $baseUrl$endpoint'); // Debug log
    final headers = getHeaders();
    print('Request headers: $headers'); // Debug log

    final stopwatch = Stopwatch()..start();
    final response = await _httpClient
        .get(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers,
    )
        .timeout(
      const Duration(seconds: 30),
      onTimeout: () {
        throw Exception('Request timeout - Server tidak merespons');
      },
    );

    print('Response status: ${response.statusCode}'); // Debug log
    if (response.statusCode == 401) {
      print('Unauthorized response - redirecting to login'); // Debug log
      Get.offAllNamed('/login');
    }

    return response;
  }

  // Add put method for authenticated requests
  Future<http.Response> put(String endpoint, Map<String, dynamic> body) async {
    print('Making PUT request to: $baseUrl$endpoint'); // Debug log
    final headers = getHeaders();
    print('Request headers: $headers'); // Debug log
    print('Request body: $body'); // Debug log

    final response = await _httpClient
        .put(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers,
      body: json.encode(body),
    )
        .timeout(
      const Duration(seconds: 30),
      onTimeout: () {
        throw Exception('Request timeout - Server tidak merespons');
      },
    );

    print('Response status: ${response.statusCode}'); // Debug log
    if (response.statusCode == 401) {
      print('Unauthorized response - redirecting to login'); // Debug log
      Get.offAllNamed('/login');
    }

    return response;
  }

  // Add delete method for authenticated requests
  Future<http.Response> delete(String endpoint) async {
    print('Making DELETE request to: $baseUrl$endpoint'); // Debug log
    final headers = getHeaders();
    print('Request headers: $headers'); // Debug log

    final response = await http.delete(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers,
    );

    print('Response status: ${response.statusCode}'); // Debug log
    if (response.statusCode == 401) {
      print('Unauthorized response - redirecting to login'); // Debug log
      Get.offAllNamed('/login');
    }

    return response;
  }

  @override
  void onClose() {
    _httpClient.close();
    super.onClose();
  }
}
