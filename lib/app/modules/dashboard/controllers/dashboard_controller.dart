import 'package:get/get.dart';
import '../../../data/services/api_service.dart';
import '../../../data/models/attendance_summary_model.dart';
import '../../../data/models/attendance_recap_model.dart';
import 'dart:convert';

class DashboardController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  final monthlySummary = Rxn<AttendanceSummary>();
  final attendanceRecap = Rxn<AttendanceRecapModel>();
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    print('DashboardController - onInit called');
    loadMonthlySummary();
  }

  Future<void> loadMonthlySummary() async {
    try {
      print('DashboardController - Loading monthly summary...');
      isLoading.value = true;
      final response = await _apiService.get('/absensi/monthly-summary');
      print('DashboardController - API Response Status: ${response.statusCode}');
      print('DashboardController - API Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        print('DashboardController - Parsed Response Data: $responseData');
        
        final summaryResponse = AttendanceSummaryResponse.fromJson(responseData);
        print('DashboardController - Parsed Summary: ${summaryResponse.data.summary.present} present, ${summaryResponse.data.summary.leave} leave');
        
        monthlySummary.value = summaryResponse.data.summary;
        print('DashboardController - Summary updated in state');
        
        // Update attendance recap from the same data
        attendanceRecap.value = AttendanceRecapModel(
          attendDays: summaryResponse.data.summary.present,
          permitDays: summaryResponse.data.summary.leave,
          leaveBalance: summaryResponse.data.summary.leave,
        );
      } else {
        print('DashboardController - Error: Non-200 status code');
      }
    } catch (e, stackTrace) {
      print('DashboardController - Error loading monthly summary: $e');
      print('DashboardController - Stack trace: $stackTrace');
      monthlySummary.value = null;
      attendanceRecap.value = null;
    } finally {
      isLoading.value = false;
      print('DashboardController - Loading completed. Has data: ${monthlySummary.value != null}');
    }
  }
} 