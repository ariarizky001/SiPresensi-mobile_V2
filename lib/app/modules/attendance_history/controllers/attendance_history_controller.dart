import '../../../data/services/api_service.dart';
import 'package:get/get.dart';
import 'dart:convert';
import '../../../data/models/attendance_history_model.dart';
import '../../../data/models/attendance_summary_model.dart';
import 'package:flutter/material.dart';
// import '../../../services/api_service.dart';

class AttendanceHistoryController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();
  
  final isLoading = false.obs;
  final todayAttendance = Rxn<AttendanceHistoryModel>();
  final monthlyAttendance = <AttendanceHistoryModel>[].obs;
  final selectedTab = 0.obs;
  final selectedMonth = DateTime.now().month.obs;
  final selectedYear = DateTime.now().year.obs;
  final filteredMonthlyAttendance = <AttendanceHistoryModel>[].obs;
  final monthlySummary = Rxn<AttendanceSummary>();

  List<int> get years => List.generate(6, (index) => DateTime.now().year - 2 + index);

  @override
  void onInit() {
    super.onInit();
    loadTodayAttendance();
    loadMonthlyAttendance();
  }

  void updateMonth(int month) {
    selectedMonth.value = month;
    loadMonthlyData();
  }

  void updateYear(int year) {
    selectedYear.value = year;
    loadMonthlyData();
  }

  Future<void> loadMonthlyData() async {
    try {
      isLoading.value = true;
      // Load both attendance history and summary
      await Future.wait([
        loadMonthlyAttendance(),
        loadMonthlySummary(),
      ]);
    } catch (e) {
      print('Error loading monthly data: $e');
      Get.snackbar(
        'Error',
        'Gagal memuat data bulanan. Silakan coba lagi.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void filterAttendanceByMonth() {
    final filtered = monthlyAttendance.where((attendance) {
      final attendanceDate = DateTime.parse(attendance.tanggal);
      return attendanceDate.year == selectedYear.value && 
             attendanceDate.month == selectedMonth.value;
    }).toList();
    filteredMonthlyAttendance.assignAll(filtered);
  }

  Future<void> loadMonthlySummary() async {
    try {
      print('Loading summary for month: ${selectedMonth.value}, year: ${selectedYear.value}');
      final response = await _apiService.get(
        '/absensi/monthly-summary?month=${selectedMonth.value}&year=${selectedYear.value}'
      );
      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['data'] != null) {
          try {
            final summaryResponse = AttendanceSummaryResponse.fromJson(responseData);
            monthlySummary.value = summaryResponse.data.summary;
          } catch (e) {
            print('Error parsing summary data: $e');
            print('Raw summary data: ${responseData['data']}');
            monthlySummary.value = null;
          }
        } else {
          monthlySummary.value = null;
        }
      } else {
        print('Error response: ${response.body}');
        monthlySummary.value = null;
      }
    } catch (e) {
      print('Error loading monthly summary: $e');
      monthlySummary.value = null;
    }
  }

  Future<void> loadTodayAttendance() async {
    try {
      isLoading.value = true;
      final response = await _apiService.get('/absensi/today');
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['data'] != null) {
          todayAttendance.value = AttendanceHistoryModel.fromJson(responseData['data']);
        } else {
          todayAttendance.value = null;
        }
      }
    } catch (e) {
      print('Error loading today attendance: $e');
      todayAttendance.value = null;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMonthlyAttendance() async {
    try {
      print('Loading attendance for month: ${selectedMonth.value}, year: ${selectedYear.value}');
      final response = await _apiService.get(
        '/absensi/history?month=${selectedMonth.value}&year=${selectedYear.value}'
      );
      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['data'] != null) {
          final historyResponse = AttendanceHistoryResponse.fromJson(responseData);
          monthlyAttendance.assignAll(historyResponse.data);
          filterAttendanceByMonth();
        } else {
          monthlyAttendance.clear();
          filteredMonthlyAttendance.clear();
        }
      } else {
        print('Error response: ${response.body}');
        monthlyAttendance.clear();
        filteredMonthlyAttendance.clear();
      }
    } catch (e) {
      print('Error loading monthly attendance: $e');
      monthlyAttendance.clear();
      filteredMonthlyAttendance.clear();
    }
  }

  void changeTab(int index) {
    selectedTab.value = index;
    if (index == 0) {
      loadTodayAttendance();
    } else {
      loadMonthlyAttendance();
    }
  }
}
