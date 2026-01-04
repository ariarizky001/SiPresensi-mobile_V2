import 'dart:io';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'dart:convert';
import 'package:intl/intl.dart';
import 'api_service.dart';
import 'storage_service.dart';
import '../models/leave_request_model.dart';
import 'attendance_service.dart';

class LeaveRequestService extends GetxService {
  final ApiService _apiService = Get.find<ApiService>();
  final AttendanceService _attendanceService = Get.find<AttendanceService>();

  // Submit leave request
  Future<LeaveRequestResponse> submitLeaveRequest({
    required String jenisPengajuan,
    required String tanggalMulai,
    required String tanggalSelesai,
    required String keterangan,
    File? buktiFile,
  }) async {
    try {
      final token = StorageService.getToken();
      if (token == null) {
        throw Exception('Token tidak ditemukan');
      }

      final uri = Uri.parse('${ApiService.baseUrl}/cuti');
      final request = http.MultipartRequest('POST', uri);
      
      // Add headers
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'application/json';

      // Add form fields
      request.fields['jenis_pengajuan'] = jenisPengajuan;
      request.fields['tanggal_mulai'] = tanggalMulai;
      request.fields['tanggal_selesai'] = tanggalSelesai;
      request.fields['keterangan'] = keterangan;

      // Add file if provided
      if (buktiFile != null) {
        final fileStream = http.ByteStream(buktiFile.openRead());
        final fileLength = await buktiFile.length();
        final multipartFile = http.MultipartFile(
          'bukti_file',
          fileStream,
          fileLength,
          filename: buktiFile.path.split('/').last,
          contentType: MediaType('application', 'octet-stream'),
        );
        request.files.add(multipartFile);
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final leaveResponse = LeaveRequestResponse.fromJson(responseData);
        
        // Auto-submit absensi jika pengajuan disetujui langsung
        if (leaveResponse.success && leaveResponse.data != null) {
          await _autoSubmitAttendanceIfApproved(leaveResponse.data!);
        }
        
        return leaveResponse;
      } else {
        throw Exception(responseData['message'] ?? 'Gagal mengirim permohonan cuti');
      }
    } catch (e) {
      print('Error submitting leave request: $e');
      throw Exception('Gagal mengirim permohonan cuti: ${e.toString()}');
    }
  }

  // Get user's leave requests history
  Future<LeaveRequestListResponse> getUserLeaveRequests() async {
    try {
      print('🔍 Fetching leave request history from: ${ApiService.baseUrl}/cuti');
      // Use /cuti endpoint since /cuti/history doesn't exist
      final response = await _apiService.get('/cuti');
      print('📡 Leave request history response status: ${response.statusCode}');
      print('📡 Leave request history response body: ${response.body}');
      
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      print('Leave request history response: $responseData'); // Debug log
      print('Response data type: ${responseData['data'].runtimeType}'); // Debug log
      print('Response data content: ${responseData['data']}'); // Debug log
      
      if (response.statusCode == 200) {
        return LeaveRequestListResponse.fromJson(responseData);
      } else if (response.statusCode == 404) {
        // Return empty list for 404 (no data found)
        print('No leave request history found (404)');
        return LeaveRequestListResponse(
          success: false,
          message: responseData['message'] ?? 'Data cuti tidak ditemukan',
          data: [],
        );
      } else {
        throw Exception(responseData['message'] ?? 'Gagal mengambil data permohonan cuti');
      }
    } catch (e) {
      print('Error getting leave requests: $e');
      throw Exception('Gagal mengambil data permohonan cuti: ${e.toString()}');
    }
  }

  // Get leave request by ID
  Future<LeaveRequestResponse> getLeaveRequestById(int id) async {
    try {
      final response = await _apiService.get('/cuti/$id');
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (response.statusCode == 200) {
        return LeaveRequestResponse.fromJson(responseData);
      } else {
        throw Exception(responseData['message'] ?? 'Gagal mengambil data permohonan cuti');
      }
    } catch (e) {
      print('Error getting leave request: $e');
      throw Exception('Gagal mengambil data permohonan cuti: ${e.toString()}');
    }
  }

  // Cancel leave request
  Future<LeaveRequestResponse> cancelLeaveRequest(int id) async {
    try {
      final response = await _apiService.delete('/cuti/$id');
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (response.statusCode == 200) {
        return LeaveRequestResponse.fromJson(responseData);
      } else {
        throw Exception(responseData['message'] ?? 'Gagal membatalkan permohonan cuti');
      }
    } catch (e) {
      print('Error canceling leave request: $e');
      throw Exception('Gagal membatalkan permohonan cuti: ${e.toString()}');
    }
  }

  // Get current leave request status
  Future<LeaveRequestResponse> getCurrentLeaveRequest() async {
    try {
      final response = await _apiService.get('/cuti');
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      print('Current leave request response: $responseData'); // Debug log
      print('Current response data type: ${responseData['data'].runtimeType}'); // Debug log
      print('Current response data content: ${responseData['data']}'); // Debug log
      
      if (response.statusCode == 200) {
        return LeaveRequestResponse.fromJson(responseData);
      } else if (response.statusCode == 404) {
        // Return empty response for 404 (no current leave request)
        print('No current leave request found (404)');
        return LeaveRequestResponse(
          success: false,
          message: responseData['message'] ?? 'Tidak ada pengajuan cuti aktif',
          data: null,
        );
      } else {
        throw Exception(responseData['message'] ?? 'Gagal mengambil status ajuan terkini');
      }
    } catch (e) {
      print('Error getting current leave request: $e');
      throw Exception('Gagal mengambil status ajuan terkini: ${e.toString()}');
    }
  }

  // Get leave statistics
  Future<Map<String, dynamic>> getLeaveStatistics() async {
    try {
      final response = await _apiService.get('/cuti/statistics');
      final Map<String, dynamic> responseData = json.decode(response.body);
      
      if (response.statusCode == 200) {
        return responseData;
      } else {
        throw Exception(responseData['message'] ?? 'Gagal mengambil statistik cuti');
      }
    } catch (e) {
      print('Error getting leave statistics: $e');
      throw Exception('Gagal mengambil statistik cuti: ${e.toString()}');
    }
  }

  // Get leave types
  List<String> getLeaveTypes() {
    return [
      'Izin',
      'Sakit',
      'Cuti Tahunan',
      'Cuti Melahirkan',
      'Cuti Khusus',
    ];
  }

  // Calculate number of days between dates
  int calculateDaysBetween(String startDate, String endDate) {
    try {
      final start = DateTime.parse(startDate);
      final end = DateTime.parse(endDate);
      return end.difference(start).inDays + 1;
    } catch (e) {
      return 0;
    }
  }

  // Check for overlapping leave requests
  Future<Map<String, String?>> checkOverlappingRequests({
    required String tanggalMulai,
    required String tanggalSelesai,
  }) async {
    final errors = <String, String?>{};
    
    try {
      print('Checking for overlapping leave requests...'); // Debug log
      
      // Get all user's leave requests
      final response = await getUserLeaveRequests();
      
      if (response.success) {
        final newStartDate = DateTime.parse(tanggalMulai);
        final newEndDate = DateTime.parse(tanggalSelesai);
        
        for (final existingRequest in response.data) {
          // Skip rejected requests
          if (existingRequest.status.toLowerCase() == 'rejected') {
            continue;
          }
          
          final existingStartDate = DateTime.parse(existingRequest.tanggalMulai);
          final existingEndDate = DateTime.parse(existingRequest.tanggalSelesai);
          
          // Check for overlap
          final hasOverlap = _hasDateOverlap(
            newStartDate, newEndDate,
            existingStartDate, existingEndDate,
          );
          
          if (hasOverlap) {
            final overlapMessage = _getOverlapMessage(
              existingRequest,
              newStartDate,
              newEndDate,
            );
            
            errors['tanggal_mulai'] = overlapMessage;
            errors['tanggal_selesai'] = overlapMessage;
            
            print('Overlap detected with request: ${existingRequest.id}'); // Debug log
            break; // Stop checking after first overlap
          }
        }
      }
    } catch (e) {
      print('Error checking overlapping requests: $e'); // Debug log
      // Don't block submission if check fails
    }
    
    return errors;
  }

  // Check if two date ranges overlap
  bool _hasDateOverlap(
    DateTime start1, DateTime end1,
    DateTime start2, DateTime end2,
  ) {
    // Normalize dates to start of day for comparison
    final s1 = DateTime(start1.year, start1.month, start1.day);
    final e1 = DateTime(end1.year, end1.month, end1.day);
    final s2 = DateTime(start2.year, start2.month, start2.day);
    final e2 = DateTime(end2.year, end2.month, end2.day);
    
    // Check if ranges overlap
    return s1.isBefore(e2.add(const Duration(days: 1))) && 
           e1.isAfter(s2.subtract(const Duration(days: 1)));
  }

  // Generate overlap message
  String _getOverlapMessage(
    LeaveRequestModel existingRequest,
    DateTime newStartDate,
    DateTime newEndDate,
  ) {
    final existingStart = DateTime.parse(existingRequest.tanggalMulai);
    final existingEnd = DateTime.parse(existingRequest.tanggalSelesai);
    
    String statusText = '';
    switch (existingRequest.status.toLowerCase()) {
      case 'pending':
        statusText = 'menunggu persetujuan';
        break;
      case 'approved':
        statusText = 'sudah disetujui';
        break;
      default:
        statusText = existingRequest.statusLabel.toLowerCase();
    }
    
    return 'Periode ini bertabrakan dengan pengajuan ${existingRequest.jenisPengajuan} '
           '(${DateFormat('dd/MM/yyyy').format(existingStart)} - '
           '${DateFormat('dd/MM/yyyy').format(existingEnd)}) '
           'yang $statusText. Silakan pilih periode lain.';
  }

  // Validate leave request data
  Future<Map<String, String?>> validateLeaveRequest({
    required String jenisPengajuan,
    required String tanggalMulai,
    required String tanggalSelesai,
    required String keterangan,
    File? buktiFile,
  }) async {
    final errors = <String, String?>{};

    // Validate jenis pengajuan
    if (jenisPengajuan.isEmpty) {
      errors['jenis_pengajuan'] = 'Jenis pengajuan wajib diisi';
    } else if (!getLeaveTypes().contains(jenisPengajuan)) {
      errors['jenis_pengajuan'] = 'Jenis pengajuan tidak valid';
    }

    // Validate tanggal mulai
    if (tanggalMulai.isEmpty) {
      errors['tanggal_mulai'] = 'Tanggal mulai wajib diisi';
    } else {
      try {
        final startDate = DateTime.parse(tanggalMulai);
        final today = DateTime.now();
        final todayOnly = DateTime(today.year, today.month, today.day);
        final startOnly = DateTime(startDate.year, startDate.month, startDate.day);
        
        if (startOnly.isBefore(todayOnly)) {
          errors['tanggal_mulai'] = 'Tanggal mulai tidak boleh sebelum hari ini';
        }
      } catch (e) {
        errors['tanggal_mulai'] = 'Format tanggal mulai tidak valid';
      }
    }

    // Validate tanggal selesai
    if (tanggalSelesai.isEmpty) {
      errors['tanggal_selesai'] = 'Tanggal selesai wajib diisi';
    } else {
      try {
        final endDate = DateTime.parse(tanggalSelesai);
        final startDate = DateTime.parse(tanggalMulai);
        
        if (endDate.isBefore(startDate)) {
          errors['tanggal_selesai'] = 'Tanggal selesai tidak boleh sebelum tanggal mulai';
        }
      } catch (e) {
        errors['tanggal_selesai'] = 'Format tanggal selesai tidak valid';
      }
    }

    // Validate keterangan
    if (keterangan.isEmpty) {
      errors['keterangan'] = 'Keterangan wajib diisi';
    } else if (keterangan.length > 500) {
      errors['keterangan'] = 'Keterangan maksimal 500 karakter';
    }

    // Validate file if provided
    if (buktiFile != null) {
      final fileSize = buktiFile.lengthSync();
      final maxSize = 2 * 1024 * 1024; // 2MB
      
      if (fileSize > maxSize) {
        errors['bukti_file'] = 'File bukti maksimal 2MB';
      }
      
      final extension = buktiFile.path.split('.').last.toLowerCase();
      final allowedExtensions = ['pdf', 'jpg', 'jpeg', 'png'];
      
      if (!allowedExtensions.contains(extension)) {
        errors['bukti_file'] = 'File bukti harus berupa PDF, JPG, JPEG, atau PNG';
      }
    }

    // Check for overlapping requests only if basic validation passes
    if (errors.isEmpty && tanggalMulai.isNotEmpty && tanggalSelesai.isNotEmpty) {
      try {
        final overlapErrors = await checkOverlappingRequests(
          tanggalMulai: tanggalMulai,
          tanggalSelesai: tanggalSelesai,
        );
        errors.addAll(overlapErrors);
      } catch (e) {
        print('Error checking overlaps: $e'); // Debug log
        // Don't block submission if overlap check fails
      }
    }

    return errors;
  }

  // Auto-submit absensi jika pengajuan disetujui
  Future<void> _autoSubmitAttendanceIfApproved(LeaveRequestModel leaveRequest) async {
    try {
      if (leaveRequest.status.toLowerCase() == 'approved') {
        print('Leave request approved, auto-submitting attendance...'); // Debug log
        
        // Tentukan status absensi berdasarkan jenis pengajuan
        String attendanceStatus = _getAttendanceStatusFromLeaveType(leaveRequest.jenisPengajuan);
        
        // Submit absensi untuk setiap hari dalam periode cuti
        await _submitAttendanceForLeavePeriod(
          leaveRequest: leaveRequest,
          attendanceStatus: attendanceStatus,
        );
      }
    } catch (e) {
      print('Error auto-submitting attendance: $e'); // Debug log
      // Tidak throw exception agar tidak mengganggu flow pengajuan cuti
    }
  }

  // Tentukan status absensi berdasarkan jenis pengajuan
  String _getAttendanceStatusFromLeaveType(String jenisPengajuan) {
    switch (jenisPengajuan.toLowerCase()) {
      case 'izin':
        return 'izin';
      case 'sakit':
        return 'sakit';
      case 'cuti tahunan':
        return 'cuti_tahunan';
      case 'cuti melahirkan':
        return 'cuti_melahirkan';
      case 'cuti khusus':
        return 'cuti_khusus';
      default:
        return 'izin';
    }
  }

  // Submit absensi untuk periode cuti
  Future<void> _submitAttendanceForLeavePeriod({
    required LeaveRequestModel leaveRequest,
    required String attendanceStatus,
  }) async {
    try {
      final startDate = DateTime.parse(leaveRequest.tanggalMulai);
      final endDate = DateTime.parse(leaveRequest.tanggalSelesai);
      
      // Loop untuk setiap hari dalam periode cuti
      for (DateTime date = startDate; 
           date.isBefore(endDate.add(const Duration(days: 1))); 
           date = date.add(const Duration(days: 1))) {
        
        final tanggal = date.toIso8601String().split('T')[0]; // Format YYYY-MM-DD
        
        await _attendanceService.submitLeaveAttendance(
          leaveRequestId: leaveRequest.id,
          leaveType: leaveRequest.jenisPengajuan,
          tanggal: tanggal,
          status: attendanceStatus,
          keterangan: 'Auto-submit dari pengajuan ${leaveRequest.jenisPengajuan}',
        );
        
        print('Submitted attendance for $tanggal with status $attendanceStatus'); // Debug log
      }
    } catch (e) {
      print('Error submitting attendance for leave period: $e'); // Debug log
      throw e;
    }
  }

  // Method untuk mengecek dan update status pengajuan secara berkala
  Future<void> checkAndUpdateLeaveRequestStatus() async {
    try {
      print('Checking leave request status updates...'); // Debug log
      
      // Ambil semua pengajuan yang masih pending
      final response = await getUserLeaveRequests();
      
      if (response.success) {
        for (final leaveRequest in response.data) {
          if (leaveRequest.status.toLowerCase() == 'pending') {
            // Cek status terbaru dari server
            final latestResponse = await getLeaveRequestById(leaveRequest.id);
            
            if (latestResponse.success && latestResponse.data != null) {
              final latestRequest = latestResponse.data!;
              
              // Jika status berubah menjadi approved, auto-submit absensi
              if (latestRequest.status.toLowerCase() == 'approved' && 
                  leaveRequest.status.toLowerCase() == 'pending') {
                
                print('Leave request ${leaveRequest.id} approved, auto-submitting attendance...'); // Debug log
                
                await _autoSubmitAttendanceIfApproved(latestRequest);
              }
            }
          }
        }
      }
    } catch (e) {
      print('Error checking leave request status: $e'); // Debug log
    }
  }
}
