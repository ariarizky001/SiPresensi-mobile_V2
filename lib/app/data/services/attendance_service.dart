import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../models/attendance_model.dart';
import './api_service.dart';
import './auth_service.dart';

class AttendanceService extends GetxService {
  final ApiService _apiService = Get.find<ApiService>();

  // Mengambil data absensi hari ini
  Future<AttendanceModel?> getTodayAttendance() async {
    try {
      print('Getting today attendance...'); // Debug log
      print('Current token: ${Get.find<AuthService>().token}'); // Debug log

      final response = await _apiService.get('/absensi/today');
      print('Response status code: ${response.statusCode}'); // Debug log
      print('Response body: ${response.body}'); // Debug log

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        print('Today attendance data: ${data['data']}'); // Debug log
        if (data['data'] != null) {
          final attendanceModel = AttendanceModel.fromJson(data['data']);
          print(
              'Parsed attendance model: ${attendanceModel.runtimeType}'); // Debug log
          return attendanceModel;
        }
      } else if (response.statusCode == 401) {
        print('Unauthorized - token might be invalid'); // Debug log
        // Redirect to login if unauthorized
        Get.offAllNamed('/login');
        return null;
      } else if (response.statusCode == 500) {
        print('Server error - backend method not found'); // Debug log
        // Return null for server errors, don't crash the app
        return null;
      }
      return null;
    } catch (e) {
      print('Error getting today attendance: $e');
      return null;
    }
  }

  // Melakukan absen masuk
  Future<Map<String, dynamic>> clockIn({
    required File photo,
    required double latitude,
    required double longitude,
    required String status,
  }) async {
    try {
      // Format lokasi sesuai kebutuhan backend
      final lokasi_masuk = "$latitude,$longitude";

      // Create multipart request
      final request = http.MultipartRequest(
          'POST', Uri.parse('${ApiService.baseUrl}/absensi/clock-in'));

      // Add authorization header
      request.headers.addAll(_apiService.getHeaders());

      // Add text fields
      request.fields['lokasi_masuk'] = lokasi_masuk;
      request.fields['latitude'] = latitude.toString();
      request.fields['longitude'] = longitude.toString();

      // Add photo file
      request.files.add(await http.MultipartFile.fromPath(
        'foto_masuk',
        photo.path,
      ));

      print('Sending request to backend...'); // Debug log
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('Response status code: ${response.statusCode}'); // Debug log
      print('Response body: ${response.body}'); // Debug log

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message': data['message'] ?? 'Berhasil melakukan absen masuk',
          'data': data['data'] != null && data['data']['absensi'] != null
              ? AttendanceModel.fromJson(data['data']['absensi'])
              : null,
        };
      }

      final data = jsonDecode(response.body);
      return {
        'success': false,
        'message': data['message'] ?? 'Gagal melakukan absen masuk',
      };
    } catch (e) {
      print('Error clock in: $e');
      return {
        'success': false,
        'message': 'Terjadi kesalahan saat absen masuk',
      };
    }
  }

  // Melakukan absen pulang
  Future<Map<String, dynamic>> clockOut({
    required File photo,
    required double latitude,
    required double longitude,
  }) async {
    try {
      // Format lokasi sesuai kebutuhan backend
      final lokasi_pulang = "$latitude,$longitude";

      // Create multipart request
      final request = http.MultipartRequest(
          'POST', Uri.parse('${ApiService.baseUrl}/absensi/clock-out'));

      // Add authorization header
      request.headers.addAll(_apiService.getHeaders());

      // Add text fields
      request.fields['lokasi_pulang'] = lokasi_pulang;
      request.fields['latitude'] = latitude.toString();
      request.fields['longitude'] = longitude.toString();

      // Add photo file
      request.files.add(await http.MultipartFile.fromPath(
        'foto_pulang',
        photo.path,
      ));

      print('Sending request to backend...'); // Debug log
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('Response status code: ${response.statusCode}'); // Debug log
      print('Response body: ${response.body}'); // Debug log

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message': data['message'] ?? 'Berhasil melakukan absen pulang',
          'data': data['data'] != null
              ? AttendanceModel.fromJson(data['data'])
              : null,
        };
      }

      final data = jsonDecode(response.body);
      return {
        'success': false,
        'message': data['message'] ?? 'Gagal melakukan absen pulang',
      };
    } catch (e) {
      print('Error clock out: $e');
      return {
        'success': false,
        'message': 'Terjadi kesalahan saat absen pulang',
      };
    }
  }

  // Mengambil riwayat absensi
  Future<List<AttendanceModel>> getAttendanceHistory() async {
    try {
      final response = await _apiService.get('/absensi/history');
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['data'] != null) {
          final List<dynamic> list = data['data'];
          return list.map((json) => AttendanceModel.fromJson(json)).toList();
        }
      }
      return [];
    } catch (e) {
      print('Error getting attendance history: $e');
      return [];
    }
  }

  // Mengambil ringkasan absensi bulanan
  Future<Map<String, dynamic>> getMonthlySummary() async {
    try {
      final response = await _apiService.get('/absensi/monthly-summary');
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return {};
    } catch (e) {
      print('Error getting monthly summary: $e');
      return {};
    }
  }

  // Auto-submit absensi untuk cuti/izin yang disetujui
  Future<Map<String, dynamic>> submitLeaveAttendance({
    required int leaveRequestId,
    required String leaveType,
    required String tanggal,
    required String status,
    String? keterangan,
  }) async {
    try {
      print(
          'Submitting leave attendance for request ID: $leaveRequestId'); // Debug log

      final requestBody = {
        'leave_request_id': leaveRequestId,
        'leave_type': leaveType,
        'tanggal': tanggal,
        'status': status,
        'keterangan': keterangan ?? 'Auto-submit dari pengajuan $leaveType',
      };

      print('Leave attendance request body: $requestBody'); // Debug log

      final response =
          await _apiService.post('/absensi/leave-attendance', requestBody);
      print(
          'Leave attendance response status: ${response.statusCode}'); // Debug log
      print('Leave attendance response body: ${response.body}'); // Debug log

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(
            errorData['message'] ?? 'Gagal submit absensi cuti/izin');
      }
    } catch (e) {
      print('Error submitting leave attendance: $e');
      throw Exception('Gagal submit absensi cuti/izin: ${e.toString()}');
    }
  }

  // Update status absensi berdasarkan pengajuan cuti/izin
  Future<Map<String, dynamic>> updateAttendanceFromLeaveRequest({
    required int attendanceId,
    required int leaveRequestId,
    required String leaveType,
    required String leaveStatus,
  }) async {
    try {
      print(
          'Updating attendance $attendanceId from leave request $leaveRequestId'); // Debug log

      final requestBody = {
        'leave_request_id': leaveRequestId,
        'leave_type': leaveType,
        'leave_status': leaveStatus,
      };

      print('Update attendance request body: $requestBody'); // Debug log

      final response = await _apiService.put(
          '/absensi/$attendanceId/leave-update', requestBody);
      print(
          'Update attendance response status: ${response.statusCode}'); // Debug log
      print('Update attendance response body: ${response.body}'); // Debug log

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ??
            'Gagal update absensi dari pengajuan cuti/izin');
      }
    } catch (e) {
      print('Error updating attendance from leave request: $e');
      throw Exception(
          'Gagal update absensi dari pengajuan cuti/izin: ${e.toString()}');
    }
  }
}
